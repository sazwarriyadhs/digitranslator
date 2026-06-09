package usecase

import (
    "errors"
    "mydigitranslator/internal/domain"
    "github.com/google/uuid"
    "golang.org/x/crypto/bcrypt"
)

type AuthUsecase struct {
    userRepo  domain.UserRepository
    jwtSecret string
}

func NewAuthUsecase(userRepo domain.UserRepository, jwtSecret string) *AuthUsecase {
    return &AuthUsecase{userRepo: userRepo, jwtSecret: jwtSecret}
}

func (u *AuthUsecase) Register(email, password, fullName string) (*domain.User, error) {
    existing, _ := u.userRepo.FindByEmail(email)
    if existing != nil {
        return nil, errors.New("user already exists")
    }

    hashedPassword, _ := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
    user := &domain.User{
        FullName: fullName,
        Email:    email,
        Password: string(hashedPassword),
        Role:     "user",
        Status:   "active",
    }
    return user, u.userRepo.Create(user)
}

func (u *AuthUsecase) Login(email, password string) (*domain.User, error) {
    user, err := u.userRepo.FindByEmail(email)
    if err != nil {
        return nil, errors.New("invalid credentials")
    }
    if err := bcrypt.CompareHashAndPassword([]byte(user.Password), []byte(password)); err != nil {
        return nil, errors.New("invalid credentials")
    }
    return user, nil
}

func (u *AuthUsecase) GetUserByID(id uuid.UUID) (*domain.User, error) {
    return u.userRepo.FindByID(id)
}
