package domain

import (
    "time"
    "github.com/google/uuid"
)

type Translation struct {
    ID             uuid.UUID  `json:"id" gorm:"type:uuid;primaryKey;default:gen_random_uuid()"`
    UserID         uuid.UUID  `json:"user_id" gorm:"type:uuid;index;not null;column:user_id"`
    SourceLanguage string     `json:"source_language" gorm:"size:10;column:source_language"`
    TargetLanguage string     `json:"target_language" gorm:"size:10;column:target_language"`
    SourceText     string     `json:"source_text" gorm:"type:text;column:source_text"`
    TranslatedText string     `json:"translated_text" gorm:"type:text;column:translated_text"`
    TargetText     string     `json:"target_text" gorm:"type:text;not null;column:target_text"`
    SourceLang     string     `json:"source_lang" gorm:"size:10;column:source_lang"`
    TargetLang     string     `json:"target_lang" gorm:"size:10;not null;column:target_lang"`
    CreatedAt      *time.Time `json:"created_at" gorm:"column:created_at"`
}

type VoiceTranslation struct {
    ID         uuid.UUID  `json:"id" gorm:"type:uuid;primaryKey;default:gen_random_uuid()"`
    UserID     uuid.UUID  `json:"user_id" gorm:"type:uuid;index;not null;column:user_id"`
    AudioURL   string     `json:"audio_url" gorm:"size:500;column:audio_url"`
    Text       string     `json:"text" gorm:"type:text;not null;column:text"`
    Translated string     `json:"translated" gorm:"type:text;not null;column:translated"`
    SourceLang string     `json:"source_lang" gorm:"size:10;not null;column:source_lang"`
    TargetLang string     `json:"target_lang" gorm:"size:10;not null;column:target_lang"`
    CreatedAt  *time.Time `json:"created_at" gorm:"column:created_at"`
}

type User struct {
    ID          uuid.UUID  `json:"id" gorm:"type:uuid;primaryKey;default:gen_random_uuid()"`
    FullName    string     `json:"full_name" gorm:"column:full_name;size:255"`
    Email       string     `json:"email" gorm:"uniqueIndex;size:255;not null"`
    Password    string     `json:"-" gorm:"column:password_hash;not null"`
    Avatar      string     `json:"avatar" gorm:"size:500"`
    Role        string     `json:"role" gorm:"size:50;default:'user'"`
    Status      string     `json:"status" gorm:"size:50;default:'active'"`
    LastLoginAt *time.Time `json:"last_login_at" gorm:"column:last_login_at"`
    CreatedAt   time.Time  `json:"created_at" gorm:"autoCreateTime"`
    UpdatedAt   time.Time  `json:"updated_at" gorm:"autoUpdateTime"`
    DeletedAt   *time.Time `json:"-" gorm:"index"`
}

func (Translation) TableName() string { return "translations" }
func (VoiceTranslation) TableName() string { return "voice_translations" }
func (User) TableName() string { return "users" }
