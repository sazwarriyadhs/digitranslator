package usecase

import (
    "errors"
    "mydigitranslator/internal/domain"
    "mydigitranslator/internal/infrastructure/ai"
    "github.com/google/uuid"
)

type TranslationUsecase struct {
    translationRepo domain.TranslationRepository
    voiceRepo       domain.VoiceTranslationRepository
    aiClient        ai.Translator
    aiService       ai.AIService  // New AI service
}

func NewTranslationUsecase(
    translationRepo domain.TranslationRepository,
    voiceRepo domain.VoiceTranslationRepository,
    aiClient ai.Translator,
    aiService ai.AIService,
) *TranslationUsecase {
    return &TranslationUsecase{
        translationRepo: translationRepo,
        voiceRepo:       voiceRepo,
        aiClient:        aiClient,
        aiService:       aiService,
    }
}

func (u *TranslationUsecase) TranslateTextWithContext(
    text, context, toneMode, sourceLang, targetLang string, 
    userID uuid.UUID,
) (*domain.Translation, error) {
    if text == "" {
        return nil, errors.New("text cannot be empty")
    }

    // Auto detect language if sourceLang is "auto"
    detectedLang := sourceLang
    if sourceLang == "auto" {
        var err error
        detectedLang, err = u.aiService.DetectLanguage(text)
        if err != nil {
            detectedLang = "en" // fallback
        }
    }

    // Use AI service with context and tone
    translated, err := u.aiService.TranslateWithContext(text, context, toneMode)
    if err != nil {
        // Fallback to basic translation
        translated, err = u.aiClient.Translate(text, detectedLang, targetLang)
        if err != nil {
            return nil, err
        }
    }

    translation := &domain.Translation{
        UserID:     userID,
        SourceText: text,
        TargetText: translated,
        SourceLang: detectedLang,
        TargetLang: targetLang,
    }

    if err := u.translationRepo.Save(translation); err != nil {
        return nil, err
    }
    return translation, nil
}

// Original method for backward compatibility
func (u *TranslationUsecase) TranslateText(text, sourceLang, targetLang string, userID uuid.UUID) (*domain.Translation, error) {
    return u.TranslateTextWithContext(text, "", "casual", sourceLang, targetLang, userID)
}

func (u *TranslationUsecase) DetectEmotion(audioData []byte) (string, error) {
    return u.aiService.DetectEmotion(audioData)
}

func (u *TranslationUsecase) GetUserHistory(userID uuid.UUID) ([]domain.Translation, error) {
    return u.translationRepo.FindByUserID(userID)
}

func (u *TranslationUsecase) DeleteTranslation(id uuid.UUID, userID uuid.UUID) error {
    translation, err := u.translationRepo.FindByID(id)
    if err != nil {
        return err
    }
    if translation.UserID != userID {
        return errors.New("unauthorized")
    }
    return u.translationRepo.Delete(id)
}
