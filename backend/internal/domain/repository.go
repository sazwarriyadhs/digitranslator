package domain

import "github.com/google/uuid"

type TranslationRepository interface {
    Save(translation *Translation) error
    FindByUserID(userID uuid.UUID) ([]Translation, error)
    FindByID(id uuid.UUID) (*Translation, error)
    Delete(id uuid.UUID) error
}

type VoiceTranslationRepository interface {
    Save(voice *VoiceTranslation) error
    FindByUserID(userID uuid.UUID) ([]VoiceTranslation, error)
    FindByID(id uuid.UUID) (*VoiceTranslation, error)
}

type UserRepository interface {
    Create(user *User) error
    FindByEmail(email string) (*User, error)
    FindByID(id uuid.UUID) (*User, error)
    Update(user *User) error
}
