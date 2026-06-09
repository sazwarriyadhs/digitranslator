package database

import (
    "mydigitranslator/internal/domain"
    "github.com/google/uuid"
    "gorm.io/gorm"
)

type translationRepository struct {
    db *gorm.DB
}

func NewTranslationRepository(db *gorm.DB) domain.TranslationRepository {
    return &translationRepository{db: db}
}

func (r *translationRepository) Save(translation *domain.Translation) error {
    if translation.ID == uuid.Nil {
        translation.ID = uuid.New()
    }
    return r.db.Create(translation).Error
}

func (r *translationRepository) FindByUserID(userID uuid.UUID) ([]domain.Translation, error) {
    var translations []domain.Translation
    err := r.db.Where("user_id = ?", userID).Order("created_at DESC").Find(&translations).Error
    return translations, err
}

func (r *translationRepository) FindByID(id uuid.UUID) (*domain.Translation, error) {
    var translation domain.Translation
    err := r.db.Where("id = ?", id).First(&translation).Error
    return &translation, err
}

func (r *translationRepository) Delete(id uuid.UUID) error {
    return r.db.Delete(&domain.Translation{}, id).Error
}
