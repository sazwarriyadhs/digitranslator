package main

import (
	"log"
	"os"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"

	// Pastikan prefix ini sesuai dengan nama di go.mod
	"mydigitranslator/internal/infrastructure/ai"
	"mydigitranslator/internal/infrastructure/database"
	httpAuth "mydigitranslator/internal/interface/http/auth"
	httpMiddleware "mydigitranslator/internal/interface/http/middleware"
	httpTranslation "mydigitranslator/internal/interface/http/translation"
	"mydigitranslator/internal/usecase"
)

func main() {
	// 1. Load .env file
	if err := godotenv.Load(); err != nil {
		log.Println("⚠️  No .env file found, using system environment variables")
	}

	// 2. Setup Database
	dsn := "host=" + os.Getenv("DB_HOST") +
		" user=" + os.Getenv("DB_USER") +
		" password=" + os.Getenv("DB_PASSWORD") +
		" dbname=" + os.Getenv("DB_NAME") +
		" port=" + os.Getenv("DB_PORT") + " sslmode=disable"

	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatal("❌ Failed to connect to database:", err)
	}
	log.Println("✅ Database connected")

	// 3. Setup AI Services
	libreURL := os.Getenv("LIBRETRANSLATE_URL")
	var translatorAI ai.Translator
	var aiService ai.AIService

	if libreURL != "" {
		translatorAI = ai.NewLibreTranslateClient(libreURL)
		aiService = ai.NewAdvancedAIService(libreURL)
		log.Printf("✅ Using LibreTranslate at %s", libreURL)
	} else {
		translatorAI = ai.NewMockTranslator()
		aiService = ai.NewAdvancedAIService("")
		log.Println("⚠️  Using mock translator (LIBRETRANSLATE_URL not set)")
	}

	// 4. Setup Usecases & Handlers
	jwtSecret := os.Getenv("JWT_SECRET")
	if jwtSecret == "" {
		jwtSecret = "default_secret_key_change_me"
	}

	translationRepo := database.NewTranslationRepository(db)
	voiceRepo := database.NewVoiceTranslationRepository(db)
	userRepo := database.NewUserRepository(db)

	translationUsecase := usecase.NewTranslationUsecase(translationRepo, voiceRepo, translatorAI, aiService)
	authUsecase := usecase.NewAuthUsecase(userRepo, jwtSecret)

	translationHandler := httpTranslation.NewHandler(translationUsecase)
	authHandler := httpAuth.NewHandler(authUsecase, jwtSecret)

	// 5. Setup Router
	r := gin.Default()
	r.Use(httpMiddleware.CORSMiddleware())

	r.GET("/api/v2/ping", func(c *gin.Context) {
		c.JSON(200, gin.H{"message": "pong", "version": "v2"})
	})

	api := r.Group("/api/v2")
	{
		auth := api.Group("/auth")
		{
			auth.POST("/register", authHandler.Register)
			auth.POST("/login", authHandler.Login)
		}

		protected := api.Group("/")
		protected.Use(httpMiddleware.AuthMiddleware(jwtSecret))
		{
			protected.GET("/auth/me", authHandler.GetMe)
			translation := protected.Group("/translate")
			{
				translation.POST("/text", translationHandler.Translate)
				translation.POST("/text/context", translationHandler.TranslateWithContext)
				translation.POST("/detect/emotion", translationHandler.DetectEmotion)
				translation.GET("/history", translationHandler.GetHistory)
				translation.DELETE("/:id", translationHandler.DeleteTranslation)
			}
		}
	}

	log.Println("🚀 V2 Server running on :8988")
	r.Run(":8988")
}