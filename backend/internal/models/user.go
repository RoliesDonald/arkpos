package models

import (
	"encoding/json"
	"fmt"
	"strings"
	"time"

	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"
)

// UserStatus represents the status of a user account
type UserStatus string

const (
	UserStatusActive   UserStatus = "active"
	UserStatusInactive UserStatus = "inactive"
	UserStatusSuspended UserStatus = "suspended"
	UserStatusDeleted  UserStatus = "deleted"
)

// User represents a system user with RBAC permissions and branch assignments
type User struct {
	BaseModel
	Username     string     `gorm:"uniqueIndex;size:50;not null" json:"username"`
	Email        string     `gorm:"uniqueIndex;size:100;not null" json:"email"`
	PasswordHash string     `gorm:"size:255;not null" json:"-"`
	FirstName    string     `gorm:"size:100" json:"first_name,omitempty"`
	LastName     string     `gorm:"size:100" json:"last_name,omitempty"`
	Phone        string     `gorm:"size:50" json:"phone,omitempty"`
	IsActive     bool       `gorm:"default:true" json:"is_active"`
	LastLogin    *time.Time `json:"last_login,omitempty"`

	// Authentication tracking
	LoginAttempts int       `gorm:"default:0" json:"login_attempts"`
	LockedUntil   *time.Time `json:"locked_until,omitempty"`
	PasswordResetToken *string `gorm:"size:255" json:"-"`
	PasswordResetExpiresAt *time.Time `json:"-"`

	// JWT tokens (stored as JSON)
	RefreshTokens string `gorm:"type:text" json:"-"`

	// User preferences
	Preferences string `gorm:"type:text" json:"preferences,omitempty"`
	IsFirstLogin bool `gorm:"default:true" json:"is_first_login"`

	// Foreign Keys
	BranchID uint `gorm:"not null" json:"branch_id"`
	RoleID   uint `gorm:"not null" json:"role_id"`

	// Relationships - simplified for minimal backend
	Branch         Branch            `gorm:"foreignKey:BranchID" json:"branch,omitempty"`
	Role           *Role              `gorm:"foreignKey:RoleID" json:"role,omitempty"`
	// Removed complex relationships for minimal implementation:
	// - Branches []Branch (many-to-many user_branch_access)
	// - Roles []Role (many-to-many user_roles)
	// - StockMovements []StockMovement
	// - CreatedBranches []Branch
	// - Transactions []Transaction
}

// TableName returns the table name for the User model
func (User) TableName() string {
	return "users"
}

// BeforeCreate is a GORM hook that runs before creating a user
func (u *User) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := u.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	// Validate business rules
	if err := u.Validate(); err != nil {
		return err
	}

	return nil
}

// BeforeUpdate is a GORM hook that runs before updating a user
func (u *User) BeforeUpdate(tx *gorm.DB) error {
	// Call base model hook
	if err := u.BaseModel.BeforeUpdate(tx); err != nil {
		return err
	}

	// Validate business rules on update
	if err := u.Validate(); err != nil {
		return err
	}

	return nil
}

// Validate validates the user data
func (u *User) Validate() error {
	if u.Username == "" {
		return fmt.Errorf("username is required")
	}

	if len(u.Username) < 3 {
		return fmt.Errorf("username must be at least 3 characters")
	}

	if u.Email == "" {
		return fmt.Errorf("email is required")
	}

	if u.PasswordHash == "" {
		return fmt.Errorf("password is required")
	}

	if u.BranchID == 0 {
		return fmt.Errorf("branch assignment is required")
	}

	if u.RoleID == 0 {
		return fmt.Errorf("role assignment is required")
	}

	return nil
}

// IsActiveAccount checks if the user account is active
func (u *User) IsActiveAccount() bool {
	return u.IsActive && u.Status() == UserStatusActive
}

// Status returns the user status based on fields
func (u *User) Status() UserStatus {
	if u.DeletedAt.Valid {
		return UserStatusDeleted
	}
	if !u.IsActive {
		return UserStatusSuspended
	}
	return UserStatusActive
}

// UpdateLastLogin updates the last login time
func (u *User) UpdateLastLogin(tx *gorm.DB) error {
	now := time.Now().UTC()
	u.LastLogin = &now
	return tx.Save(u).Error
}

// GetFullName returns the user's full name
func (u *User) GetFullName() string {
	if u.FirstName != "" && u.LastName != "" {
		return fmt.Sprintf("%s %s", u.FirstName, u.LastName)
	}
	if u.FirstName != "" {
		return u.FirstName
	}
	if u.LastName != "" {
		return u.LastName
	}
	return u.Username
}

// HasBranchAccess checks if user has access to a specific branch
func (u *User) HasBranchAccess(branchID uint) bool {
	// Simplified for minimal backend - user only has access to their primary branch
	return u.BranchID == branchID
}

// GetAccessibleBranches returns all branches the user can access
func (u *User) GetAccessibleBranches() []uint {
	// Simplified for minimal backend - user only has access to their primary branch
	return []uint{u.BranchID}
}

// Authentication methods

// SetPassword sets and hashes the user's password
func (u *User) SetPassword(password string) error {
	if len(password) < 8 {
		return fmt.Errorf("password must be at least 8 characters")
	}

	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	if err != nil {
		return fmt.Errorf("failed to hash password: %w", err)
	}

	u.PasswordHash = string(hashedPassword)
	return nil
}

// CheckPassword verifies the provided password against the stored hash
func (u *User) CheckPassword(password string) error {
	return bcrypt.CompareHashAndPassword([]byte(u.PasswordHash), []byte(password))
}

// IsLocked checks if the user account is currently locked
func (u *User) IsLocked() bool {
	return u.LockedUntil != nil && u.LockedUntil.After(time.Now())
}

// LockAccount locks the user account for the specified duration
func (u *User) LockAccount(duration time.Duration) {
	lockUntil := time.Now().Add(duration)
	u.LockedUntil = &lockUntil
}

// UnlockAccount unlocks the user account
func (u *User) UnlockAccount() {
	u.LockedUntil = nil
	u.LoginAttempts = 0
}

// IncrementLoginAttempts increments the failed login attempts counter
func (u *User) IncrementLoginAttempts(maxAttempts int) bool {
	u.LoginAttempts++

	// Lock account if max attempts reached
	if u.LoginAttempts >= maxAttempts {
		u.LockAccount(30 * time.Minute) // Lock for 30 minutes
		return true
	}

	return false
}

// ResetLoginAttempts resets the failed login attempts counter
func (u *User) ResetLoginAttempts() {
	u.LoginAttempts = 0
}


// HasPermission checks if the user has a specific permission through their role
func (u *User) HasPermission(permission string) bool {
	if u.Role != nil {
		return u.Role.HasPermission(permission)
	}
	return false
}

// IsSuperAdmin checks if the user has super admin role
func (u *User) IsSuperAdmin() bool {
	return u.Role != nil && u.Role.Name == RoleSuperAdmin
}

// CanLogin checks if the user can login (active and not locked)
func (u *User) CanLogin() bool {
	return u.IsActive && !u.IsLocked()
}

// GetInitials returns the user's initials for avatars
func (u *User) GetInitials() string {
	if u.FirstName != "" && u.LastName != "" {
		return strings.ToUpper(u.FirstName[:1] + u.LastName[:1])
	}
	if u.FirstName != "" {
		return strings.ToUpper(u.FirstName[:2])
	}
	if len(u.Username) >= 2 {
		return strings.ToUpper(u.Username[:2])
	}
	return strings.ToUpper(u.Username)
}

// GetPreferences returns user preferences as a map
func (u *User) GetPreferences() map[string]interface{} {
	if u.Preferences == "" {
		return make(map[string]interface{})
	}

	var prefs map[string]interface{}
	if err := json.Unmarshal([]byte(u.Preferences), &prefs); err != nil {
		return make(map[string]interface{})
	}

	return prefs
}

// SetPreference sets a specific user preference
func (u *User) SetPreference(key string, value interface{}) {
	prefs := u.GetPreferences()
	prefs[key] = value

	if data, err := json.Marshal(prefs); err == nil {
		u.Preferences = string(data)
	}
}

// GetPreference gets a specific user preference
func (u *User) GetPreference(key string, defaultValue interface{}) interface{} {
	prefs := u.GetPreferences()
	if value, exists := prefs[key]; exists {
		return value
	}
	return defaultValue
}

// Authentication DTOs

// LoginRequest represents the login request payload
type LoginRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required,min=8"`
	Remember bool   `json:"remember,omitempty"`
}

// LoginResponse represents the login response payload
type LoginResponse struct {
	User         UserInfo `json:"user"`
	AccessToken  string   `json:"access_token"`
	RefreshToken string   `json:"refresh_token"`
	ExpiresAt    int64    `json:"expires_at"`
	TokenType    string   `json:"token_type"`
}

// RefreshTokenRequest represents the refresh token request payload
type RefreshTokenRequest struct {
	RefreshToken string `json:"refresh_token" binding:"required"`
}

// RefreshTokenResponse represents the refresh token response payload
type RefreshTokenResponse struct {
	AccessToken  string `json:"access_token"`
	RefreshToken string `json:"refresh_token"`
	ExpiresAt    int64  `json:"expires_at"`
}

// PasswordChangeRequest represents the password change request payload
type PasswordChangeRequest struct {
	CurrentPassword string `json:"current_password" binding:"required"`
	NewPassword     string `json:"new_password" binding:"required,min=8"`
}

// UserInfo represents safe user information for responses
type UserInfo struct {
	ID            uint       `json:"id"`
	Username      string     `json:"username"`
	Email         string     `json:"email"`
	FirstName     string     `json:"first_name,omitempty"`
	LastName      string     `json:"last_name,omitempty"`
	Phone         string     `json:"phone,omitempty"`
	FullName      string     `json:"full_name"`
	Initials      string     `json:"initials"`
	IsActive      bool       `json:"is_active"`
	Status        string     `json:"status"`
	IsFirstLogin  bool       `json:"is_first_login"`
	LastLogin     *string    `json:"last_login,omitempty"`
	BranchID      uint       `json:"branch_id"`
	RoleID        uint       `json:"role_id"`
	Role          *Role      `json:"role,omitempty"`
	Branches       []Branch   `json:"branches,omitempty"`
	Preferences   map[string]interface{} `json:"preferences,omitempty"`
	CreatedAt     string     `json:"created_at"`
	UpdatedAt     string     `json:"updated_at"`
}

// UserCreateRequest represents the request payload for creating a user
type UserCreateRequest struct {
	Username  string `json:"username" binding:"required,min=3"`
	Email     string `json:"email" binding:"required,email"`
	Password  string `json:"password" binding:"required,min=8"`
	FirstName string `json:"first_name,omitempty"`
	LastName  string `json:"last_name,omitempty"`
	Phone     string `json:"phone,omitempty"`
	BranchID  uint   `json:"branch_id" binding:"required"`
	RoleID    uint   `json:"role_id" binding:"required"`
}

// UserUpdateRequest represents the request payload for updating a user
type UserUpdateRequest struct {
	Username  *string `json:"username,omitempty" binding:"omitempty,min=3"`
	Email     *string `json:"email,omitempty" binding:"omitempty,email"`
	FirstName *string `json:"first_name,omitempty"`
	LastName  *string `json:"last_name,omitempty"`
	Phone     *string `json:"phone,omitempty"`
	IsActive  *bool   `json:"is_active,omitempty"`
	BranchID  *uint   `json:"branch_id,omitempty"`
	RoleID    *uint   `json:"role_id,omitempty"`
}

// UserResponse represents the response payload for a user
type UserResponse struct {
	ID           uint       `json:"id"`
	Username     string     `json:"username"`
	Email        string     `json:"email"`
	FirstName    string     `json:"first_name,omitempty"`
	LastName     string     `json:"last_name,omitempty"`
	Phone        string     `json:"phone,omitempty"`
	FullName     string     `json:"full_name"`
	IsActive     bool       `json:"is_active"`
	Status       string     `json:"status"`
	LastLogin    *string    `json:"last_login,omitempty"`
	BranchID     uint       `json:"branch_id"`
	RoleID       uint       `json:"role_id"`
	CreatedAt    string     `json:"created_at"`
	UpdatedAt    string     `json:"updated_at"`
}

// ToUserInfo converts a User model to UserInfo (safe for API responses)
func (u *User) ToUserInfo() UserInfo {
	var lastLogin *string
	if u.LastLogin != nil {
		formatted := u.LastLogin.Format("2006-01-02T15:04:05Z07:00")
		lastLogin = &formatted
	}

	return UserInfo{
		ID:           u.ID,
		Username:     u.Username,
		Email:        u.Email,
		FirstName:    u.FirstName,
		LastName:     u.LastName,
		Phone:        u.Phone,
		FullName:     u.GetFullName(),
		Initials:     u.GetInitials(),
		IsActive:     u.IsActive,
		Status:       string(u.Status()),
		IsFirstLogin: u.IsFirstLogin,
		LastLogin:    lastLogin,
		BranchID:     u.BranchID,
		RoleID:       u.RoleID,
		Role:         u.Role,
		// Branches field removed for minimal backend
		Preferences:  u.GetPreferences(),
		CreatedAt:    u.CreatedAt.Format("2006-01-02T15:04:05Z07:00"),
		UpdatedAt:    u.UpdatedAt.Format("2006-01-02T15:04:05Z07:00"),
	}
}

// ToResponse converts a User model to UserResponse (without sensitive data)
func (u *User) ToResponse() UserResponse {
	var lastLogin *string
	if u.LastLogin != nil {
		formatted := u.LastLogin.Format("2006-01-02T15:04:05Z07:00")
		lastLogin = &formatted
	}

	return UserResponse{
		ID:        u.ID,
		Username:  u.Username,
		Email:     u.Email,
		FirstName: u.FirstName,
		LastName:  u.LastName,
		Phone:     u.Phone,
		FullName:  u.GetFullName(),
		IsActive:  u.IsActive,
		Status:    string(u.Status()),
		LastLogin: lastLogin,
		BranchID:  u.BranchID,
		RoleID:    u.RoleID,
		CreatedAt: u.CreatedAt.Format("2006-01-02T15:04:05Z07:00"),
		UpdatedAt: u.UpdatedAt.Format("2006-01-02T15:04:05Z07:00"),
	}
}

