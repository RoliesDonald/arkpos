package services

import (
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"time"

	"arkpos-backend/internal/models"
	"arkpos-backend/internal/utils"
	"gorm.io/gorm"
)

// UserService handles user-related business logic
type UserService struct {
	db *gorm.DB
}

// NewUserService creates a new UserService
func NewUserService(db *gorm.DB) *UserService {
	return &UserService{
		db: db,
	}
}

// Login authenticates a user and returns JWT tokens
func (s *UserService) Login(req models.LoginRequest) (*models.LoginResponse, error) {
	// Find user by email
	var user models.User
	err := s.db.Where("email = ?", req.Email).
		Preload("Role").
		First(&user).Error

	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, fmt.Errorf("user not found")
		}
		return nil, fmt.Errorf("database error: %w", err)
	}

	// Check if user can login
	if !user.CanLogin() {
		if user.IsLocked() {
			return nil, fmt.Errorf("account locked due to too many failed login attempts")
		}
		return nil, fmt.Errorf("account is inactive")
	}

	// Verify password
	if err := user.CheckPassword(req.Password); err != nil {
		// Increment login attempts
		if locked := user.IncrementLoginAttempts(5); locked {
			s.db.Save(&user)
			return nil, fmt.Errorf("account locked due to too many failed login attempts")
		}
		s.db.Save(&user)
		return nil, fmt.Errorf("invalid credentials")
	}

	// Reset login attempts and update last login
	user.ResetLoginAttempts()
	user.UpdateLastLogin(s.db)
	user.IsFirstLogin = false
	s.db.Save(&user)

	// Generate JWT tokens
	accessToken, err := utils.GenerateJWTToken(
		user.ID,
		user.Username,
		user.Email,
		user.Role.Name,
		user.GetAccessibleBranches(),
		getRolePermissions(&user),
	)
	if err != nil {
		return nil, fmt.Errorf("failed to generate access token: %w", err)
	}

	// Generate refresh token (same as access token for now, but could have longer expiry)
	refreshToken, err := utils.GenerateJWTToken(
		user.ID,
		user.Username,
		user.Email,
		user.Role.Name,
		user.GetAccessibleBranches(),
		getRolePermissions(&user),
	)
	if err != nil {
		return nil, fmt.Errorf("failed to generate refresh token: %w", err)
	}

	return &models.LoginResponse{
		User:         user.ToUserInfo(),
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
		ExpiresAt:    time.Now().Add(15 * time.Minute).Unix(), // Access token expires in 15 minutes
		TokenType:    "Bearer",
	}, nil
}

// RefreshToken generates new access and refresh tokens using a refresh token
func (s *UserService) RefreshToken(refreshToken string) (*models.RefreshTokenResponse, error) {
	// Validate refresh token
	claims, err := utils.ValidateJWTToken(refreshToken)
	if err != nil {
		return nil, fmt.Errorf("invalid refresh token: %w", err)
	}

	// Get user
	var user models.User
	err = s.db.Where("id = ?", claims.UserID).
		Preload("Role").
		First(&user).Error

	if err != nil {
		return nil, fmt.Errorf("user not found: %w", err)
	}

	// Check if user is still active
	if !user.CanLogin() {
		return nil, fmt.Errorf("account is inactive")
	}

	// Generate new tokens
	newAccessToken, err := utils.GenerateJWTToken(
		user.ID,
		user.Username,
		user.Email,
		user.Role.Name,
		user.GetAccessibleBranches(),
		getRolePermissions(&user),
	)
	if err != nil {
		return nil, fmt.Errorf("failed to generate access token: %w", err)
	}

	newRefreshToken, err := utils.GenerateJWTToken(
		user.ID,
		user.Username,
		user.Email,
		user.Role.Name,
		user.GetAccessibleBranches(),
		getRolePermissions(&user),
	)
	if err != nil {
		return nil, fmt.Errorf("failed to generate refresh token: %w", err)
	}

	return &models.RefreshTokenResponse{
		AccessToken:  newAccessToken,
		RefreshToken: newRefreshToken,
		ExpiresAt:    time.Now().Add(15 * time.Minute).Unix(),
	}, nil
}

// Logout handles user logout by invalidating tokens
func (s *UserService) Logout(userID uint, refreshToken string) error {
	// TODO: Implement token blacklist or revocation
	// For now, we just log the logout event
	fmt.Printf("User %d logged out. Refresh token: %s\n", userID, refreshToken[:10]+"...")
	return nil
}

// GetUserByID retrieves a user by ID
func (s *UserService) GetUserByID(userID uint) (*models.User, error) {
	var user models.User
	err := s.db.Where("id = ?", userID).
		Preload("Role").
		First(&user).Error

	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, fmt.Errorf("user not found")
		}
		return nil, fmt.Errorf("database error: %w", err)
	}

	return &user, nil
}

// GetUserByEmail retrieves a user by email
func (s *UserService) GetUserByEmail(email string) (*models.User, error) {
	var user models.User
	err := s.db.Where("email = ?", email).
		Preload("Role").
		Preload("Branches").
		First(&user).Error

	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, fmt.Errorf("user not found")
		}
		return nil, fmt.Errorf("database error: %w", err)
	}

	return &user, nil
}

// CreateUser creates a new user
func (s *UserService) CreateUser(req *models.UserCreateRequest) (*models.User, error) {
	// Check if user already exists
	var existingUser models.User
	err := s.db.Where("email = ? OR username = ?", req.Email, req.Username).First(&existingUser).Error
	if err == nil {
		return nil, fmt.Errorf("user with this email or username already exists")
	}
	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, fmt.Errorf("database error: %w", err)
	}

	// Hash the password
	user := &models.User{
		Username:  req.Username,
		Email:     req.Email,
		FirstName: req.FirstName,
		LastName:  req.LastName,
		Phone:     req.Phone,
		BranchID:  req.BranchID,
		RoleID:    req.RoleID,
		IsActive:  true,
	}

	// Set password (this will hash it)
	if err := user.SetPassword(req.Password); err != nil {
		return nil, fmt.Errorf("failed to set password: %w", err)
	}

	// Save user
	err = s.db.Create(user).Error
	if err != nil {
		return nil, fmt.Errorf("failed to create user: %w", err)
	}

	// Load relationships for response
	err = s.db.Preload("Role").First(user, user.ID).Error
	if err != nil {
		return nil, fmt.Errorf("failed to load user relationships: %w", err)
	}

	return user, nil
}

// UpdateUser updates an existing user
func (s *UserService) UpdateUser(userID uint, req *models.UserUpdateRequest) (*models.User, error) {
	var user models.User
	err := s.db.Where("id = ?", userID).First(&user).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, fmt.Errorf("user not found")
		}
		return nil, fmt.Errorf("database error: %w", err)
	}

	// Update fields if provided
	if req.Username != nil {
		// Check if username is already taken by another user
		var existingUser models.User
		err := s.db.Where("username = ? AND id != ?", *req.Username, userID).First(&existingUser).Error
		if err == nil {
			return nil, fmt.Errorf("username already taken")
		}
		if !errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, fmt.Errorf("database error: %w", err)
		}
		user.Username = *req.Username
	}

	if req.Email != nil {
		// Check if email is already taken by another user
		var existingUser models.User
		err := s.db.Where("email = ? AND id != ?", *req.Email, userID).First(&existingUser).Error
		if err == nil {
			return nil, fmt.Errorf("email already taken")
		}
		if !errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, fmt.Errorf("database error: %w", err)
		}
		user.Email = *req.Email
	}

	if req.FirstName != nil {
		user.FirstName = *req.FirstName
	}

	if req.LastName != nil {
		user.LastName = *req.LastName
	}

	if req.Phone != nil {
		user.Phone = *req.Phone
	}

	if req.IsActive != nil {
		user.IsActive = *req.IsActive
	}

	if req.BranchID != nil {
		user.BranchID = *req.BranchID
	}

	if req.RoleID != nil {
		user.RoleID = *req.RoleID
	}

	// Save user
	err = s.db.Save(&user).Error
	if err != nil {
		return nil, fmt.Errorf("failed to update user: %w", err)
	}

	// Load relationships for response
	err = s.db.Preload("Role").First(&user, user.ID).Error
	if err != nil {
		return nil, fmt.Errorf("failed to load user relationships: %w", err)
	}

	return &user, nil
}

// ChangePassword changes a user's password
func (s *UserService) ChangePassword(userID uint, currentPassword, newPassword string) error {
	var user models.User
	err := s.db.Where("id = ?", userID).First(&user).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return fmt.Errorf("user not found")
		}
		return fmt.Errorf("database error: %w", err)
	}

	// Verify current password
	if err := user.CheckPassword(currentPassword); err != nil {
		return fmt.Errorf("current password is incorrect")
	}

	// Set new password
	if err := user.SetPassword(newPassword); err != nil {
		return fmt.Errorf("failed to set new password: %w", err)
	}

	// Save user
	err = s.db.Save(&user).Error
	if err != nil {
		return fmt.Errorf("failed to update password: %w", err)
	}

	return nil
}

// GeneratePasswordResetToken generates a password reset token for a user
func (s *UserService) GeneratePasswordResetToken(email string) (string, error) {
	var user models.User
	err := s.db.Where("email = ?", email).First(&user).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return "", fmt.Errorf("user not found")
		}
		return "", fmt.Errorf("database error: %w", err)
	}

	// Generate random token
	tokenBytes := make([]byte, 32)
	_, err = rand.Read(tokenBytes)
	if err != nil {
		return "", fmt.Errorf("failed to generate token: %w", err)
	}
	token := hex.EncodeToString(tokenBytes)

	// Set reset token and expiry
	user.PasswordResetToken = &token
	expiresAt := time.Now().Add(1 * time.Hour) // Token expires in 1 hour
	user.PasswordResetExpiresAt = &expiresAt

	err = s.db.Save(&user).Error
	if err != nil {
		return "", fmt.Errorf("failed to save reset token: %w", err)
	}

	return token, nil
}

// ResetPassword resets a user's password using a reset token
func (s *UserService) ResetPassword(token, newPassword string) error {
	var user models.User
	err := s.db.Where("password_reset_token = ?", token).First(&user).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return fmt.Errorf("invalid or expired reset token")
		}
		return fmt.Errorf("database error: %w", err)
	}

	// Check if token has expired
	if user.PasswordResetExpiresAt == nil || time.Now().After(*user.PasswordResetExpiresAt) {
		return fmt.Errorf("reset token has expired")
	}

	// Set new password
	if err := user.SetPassword(newPassword); err != nil {
		return fmt.Errorf("failed to set new password: %w", err)
	}

	// Clear reset token
	user.PasswordResetToken = nil
	user.PasswordResetExpiresAt = nil
	user.LoginAttempts = 0 // Reset login attempts

	// Save user
	err = s.db.Save(&user).Error
	if err != nil {
		return fmt.Errorf("failed to reset password: %w", err)
	}

	return nil
}

// CreateInitialSuperAdmin creates the initial super admin user if it doesn't exist
func (s *UserService) CreateInitialSuperAdmin() error {
	// Check if super admin already exists
	var count int64
	err := s.db.Model(&models.User{}).
		Joins("JOIN roles ON users.role_id = roles.id").
		Where("roles.name = ?", models.RoleSuperAdmin).
		Count(&count).Error

	if err != nil {
		return fmt.Errorf("failed to check for existing super admin: %w", err)
	}

	if count > 0 {
		return nil // Super admin already exists
	}

	// Get super admin role
	var role models.Role
	err = s.db.Where("name = ?", models.RoleSuperAdmin).First(&role).Error
	if err != nil {
		return fmt.Errorf("failed to find super admin role: %w", err)
	}

	// Get first branch (or create a default one)
	var branch models.Branch
	err = s.db.First(&branch).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			// Create default branch
			branch = models.Branch{
				Code:    "HQ",
				Name:    "Headquarters",
				Status:  models.BranchStatusActive,
				TaxRate: 0.08,
			}
			if err := s.db.Create(&branch).Error; err != nil {
				return fmt.Errorf("failed to create default branch: %w", err)
			}
		} else {
			return fmt.Errorf("failed to find or create default branch: %w", err)
		}
	}

	// Create super admin user
	superAdmin := &models.User{
		Username:  "admin",
		Email:     "admin@arkpos.com",
		FirstName: "Super",
		LastName:  "Admin",
		BranchID:  branch.ID,
		RoleID:    role.ID,
		IsActive:  true,
	}

	// Set password
	if err := superAdmin.SetPassword("admin123"); err != nil {
		return fmt.Errorf("failed to set super admin password: %w", err)
	}

	// Save super admin
	err = s.db.Create(superAdmin).Error
	if err != nil {
		return fmt.Errorf("failed to create super admin: %w", err)
	}

	fmt.Printf("Created initial super admin user: %s / %s\n", superAdmin.Email, "admin123")
	return nil
}

// getRolePermissions returns the permissions for a user's role
func getRolePermissions(user *models.User) []string {
	if user.Role != nil {
		permissions, err := user.Role.GetPermissions()
		if err == nil {
			return permissions
		}
	}
	return []string{}
}