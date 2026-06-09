package database

import (
    "mydigitranslator/internal/domain"
    "github.com/google/uuid"
    "gorm.io/gorm"
)

type voiceTranslationRepository struct {
    db *gorm.DB
}

func NewVoiceTranslationRepository(db *gorm.DB) domain.VoiceTranslationRepository {
    return &voiceTranslationRepository{db: db}
}

func (r *voiceTranslationRepository) Save(voice *domain.VoiceTranslation) error {
    if voice.ID == uuid.Nil {
        voice.ID = uuid.New()
    }
    return r.db.Create(voice).Error
}

func (r *voiceTranslationRepository) FindByUserID(userID uuid.UUID) ([]domain.VoiceTranslation, error) {
    var voices []domain.VoiceTranslation
    err := r.db.Where("user_id = ?", userID).Order("created_at DESC").Find(&voices).Error
    return voices, err
}

func (r *voiceTranslationRepository) FindByID(id uuid.UUID) (*domain.VoiceTranslation, error) {
    var voice domain.VoiceTranslation
    err := r.db.Where("id = ?", id).First(&voice).Error
    return &voice, err
}
