package translation

import (
	"encoding/base64"
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"mydigitranslator/internal/usecase"
)

type Handler struct {
	usecase *usecase.TranslationUsecase
}

func NewHandler(usecase *usecase.TranslationUsecase) *Handler {
	return &Handler{usecase: usecase}
}

// Struct Request
type TranslateWithContextRequest struct {
	Text       string `json:"text" binding:"required"`
	Context    string `json:"context"`
	ToneMode   string `json:"tone_mode"` // formal, casual, business
	SourceLang string `json:"source_lang"`
	TargetLang string `json:"target_lang" binding:"required"`
}

type DetectEmotionRequest struct {
	AudioBase64 string `json:"audio_base64" binding:"required"`
}

// 1. TranslateWithContext (Mendukung ID -> ID atau Bahasa Lain)
func (h *Handler) TranslateWithContext(c *gin.Context) {
	var req TranslateWithContextRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	userIDStr, _ := c.Get("user_id")
	userID, _ := uuid.Parse(userIDStr.(string))

	// Logika Cerdas: Jika bahasa sama, kita perlakukan sebagai proses Paraphrasing/Style adjustment
	if req.SourceLang == req.TargetLang {
		req.ToneMode = "paraphrase" // Paksa ke mode paraphrase jika bahasa sama
	}

	if req.ToneMode == "" { req.ToneMode = "casual" }
	if req.SourceLang == "" { req.SourceLang = "auto" }

	translation, err := h.usecase.TranslateTextWithContext(
		req.Text, req.Context, req.ToneMode,
		req.SourceLang, req.TargetLang, userID,
	)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, translation)
}

// 2. Translate Standar
func (h *Handler) Translate(c *gin.Context) {
	var req struct {
		Text       string `json:"text" binding:"required"`
		SourceLang string `json:"source_lang" binding:"required"`
		TargetLang string `json:"target_lang" binding:"required"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	userIDStr, _ := c.Get("user_id")
	userID, _ := uuid.Parse(userIDStr.(string))

	// Jika source == target, panggil TranslateWithContext agar bisa diproses AI
	if req.SourceLang == req.TargetLang {
		translation, err := h.usecase.TranslateTextWithContext(
			req.Text, "general", "paraphrase", req.SourceLang, req.TargetLang, userID,
		)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusOK, translation)
		return
	}

	translation, err := h.usecase.TranslateText(req.Text, req.SourceLang, req.TargetLang, userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, translation)
}

// 3. Deteksi Emosi
func (h *Handler) DetectEmotion(c *gin.Context) {
	var req DetectEmotionRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	audioData, err := base64.StdEncoding.DecodeString(req.AudioBase64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid audio data"})
		return
	}

	emotion, err := h.usecase.DetectEmotion(audioData)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"emotion": emotion})
}

// 4. History & Delete (Tetap sama)
func (h *Handler) GetHistory(c *gin.Context) {
	userIDStr, _ := c.Get("user_id")
	userID, _ := uuid.Parse(userIDStr.(string))
	history, err := h.usecase.GetUserHistory(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"history": history, "total": len(history)})
}

func (h *Handler) DeleteTranslation(c *gin.Context) {
	id, err := uuid.Parse(c.Param("id"))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id"})
		return
	}
	userIDStr, _ := c.Get("user_id")
	userID, _ := uuid.Parse(userIDStr.(string))
	if err := h.usecase.DeleteTranslation(id, userID); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"message": "deleted"})
}