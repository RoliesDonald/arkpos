package handlers

import (
	"fmt"
	"net/http"
	"strings"

	"arkpos-backend/internal/models"
	"arkpos-backend/internal/services"

	"github.com/gin-gonic/gin"
)

// AuthHandler handles HTTP requests for authentication operations
type AuthHandler struct {
	userService *services.UserService
}

// NewAuthHandler creates a new AuthHandler
func NewAuthHandler(userService *services.UserService) *AuthHandler {
	return &AuthHandler{
		userService: userService,
	}
}

// Login handles user authentication
// @Summary User login
// @Description Authenticates a user with email and password and returns JWT tokens
// @Tags authentication
// @Accept json
// @Produce json
// @Param login body models.LoginRequest true "Login credentials"
// @Success 200 {object} models.LoginResponse
// @Failure 400 {object} map[string]interface{}
// @Failure 401 {object} map[string]interface{}
// @Failure 429 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/auth/login [post]
func (h *AuthHandler) Login(c *gin.Context) {
	var req models.LoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Validation failed",
			"message": err.Error(),
		})
		return
	}

	// Attempt to authenticate user
	loginResp, err := h.userService.Login(req)
	if err != nil {
		status := http.StatusUnauthorized
		message := "Invalid credentials"

		// Handle specific error cases
		if strings.Contains(err.Error(), "account locked") {
			status = http.StatusTooManyRequests
			message = "Account temporarily locked due to too many failed attempts"
		} else if strings.Contains(err.Error(), "not found") {
			message = "Invalid email or password"
		} else if strings.Contains(err.Error(), "inactive") {
			message = "Account is inactive"
		}

		c.JSON(status, gin.H{
			"error":   "Authentication failed",
			"message": message,
		})
		return
	}

	// Set HTTP-only secure cookie for refresh token
	if req.Remember {
		c.SetCookie("refresh_token", loginResp.RefreshToken, 30*24*60*60, "/", "", true, true) // 30 days
	} else {
		c.SetCookie("refresh_token", loginResp.RefreshToken, 24*60*60, "/", "", true, true) // 24 hours
	}

	// Return successful login response with success wrapper
	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    loginResp,
		"message": "Login successful",
	})
}

// RefreshToken handles JWT token refresh
// @Summary Refresh access token
// @Description Refreshes an access token using a refresh token
// @Tags authentication
// @Accept json
// @Produce json
// @Param refresh body models.RefreshTokenRequest true "Refresh token"
// @Success 200 {object} models.RefreshTokenResponse
// @Failure 400 {object} map[string]interface{}
// @Failure 401 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/auth/refresh [post]
func (h *AuthHandler) RefreshToken(c *gin.Context) {
	var req models.RefreshTokenRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Validation failed",
			"message": err.Error(),
		})
		return
	}

	// Try to get refresh token from cookie as fallback
	if req.RefreshToken == "" {
		refreshToken, err := c.Cookie("refresh_token")
		if err != nil {
			c.JSON(http.StatusBadRequest, gin.H{
				"error":   "Refresh token required",
				"message": "No refresh token provided",
			})
			return
		}
		req.RefreshToken = refreshToken
	}

	// Refresh the tokens
	refreshResp, err := h.userService.RefreshToken(req.RefreshToken)
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error":   "Token refresh failed",
			"message": "Invalid or expired refresh token",
		})
		return
	}

	// Update refresh token cookie
	c.SetCookie("refresh_token", refreshResp.RefreshToken, 24*60*60, "/", "", true, true)

	c.JSON(http.StatusOK, refreshResp)
}

// Logout handles user logout
// @Summary User logout
// @Description Logs out a user and invalidates their tokens
// @Tags authentication
// @Produce json
// @Success 200 {object} map[string]interface{}
// @Failure 401 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/auth/logout [post]
func (h *AuthHandler) Logout(c *gin.Context) {
	// Get user from context (should be set by auth middleware)
	userIDValue, exists := c.Get("user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error":   "Authentication required",
			"message": "User not authenticated",
		})
		return
	}

	userID, ok := userIDValue.(uint)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Internal server error",
			"message": "Invalid user ID format",
		})
		return
	}

	// Get refresh token from cookie or request body
	refreshToken, _ := c.Cookie("refresh_token")
	if refreshToken == "" {
		// Try to get from request body
		var req struct {
			RefreshToken string `json:"refresh_token"`
		}
		c.ShouldBindJSON(&req)
		refreshToken = req.RefreshToken
	}

	// Logout user
	err := h.userService.Logout(userID, refreshToken)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Logout failed",
			"message": err.Error(),
		})
		return
	}

	// Clear refresh token cookie
	c.SetCookie("refresh_token", "", -1, "/", "", true, true)

	c.JSON(http.StatusOK, gin.H{
		"message": "Successfully logged out",
	})
}

// GetCurrentUser returns the currently authenticated user
// @Summary Get current user
// @Description Returns information about the currently authenticated user
// @Tags authentication
// @Produce json
// @Success 200 {object} models.UserInfo
// @Failure 401 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/auth/me [get]
func (h *AuthHandler) GetCurrentUser(c *gin.Context) {
	// Get user from context (should be set by auth middleware)
	userIDValue, exists := c.Get("user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error":   "Authentication required",
			"message": "User not authenticated",
		})
		return
	}

	userID, ok := userIDValue.(uint)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Internal server error",
			"message": "Invalid user ID format",
		})
		return
	}

	// Get user details
	user, err := h.userService.GetUserByID(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Failed to get user",
			"message": err.Error(),
		})
		return
	}

	c.JSON(http.StatusOK, user.ToUserInfo())
}

// ChangePassword handles password change
// @Summary Change password
// @Description Changes the authenticated user's password
// @Tags authentication
// @Accept json
// @Produce json
// @Param password body models.PasswordChangeRequest true "Password change request"
// @Success 200 {object} map[string]interface{}
// @Failure 400 {object} map[string]interface{}
// @Failure 401 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/auth/change-password [post]
func (h *AuthHandler) ChangePassword(c *gin.Context) {
	// Get user from context
	userIDValue, exists := c.Get("user_id")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error":   "Authentication required",
			"message": "User not authenticated",
		})
		return
	}

	userID, ok := userIDValue.(uint)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Internal server error",
			"message": "Invalid user ID format",
		})
		return
	}

	var req models.PasswordChangeRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Validation failed",
			"message": err.Error(),
		})
		return
	}

	// Change password
	err := h.userService.ChangePassword(userID, req.CurrentPassword, req.NewPassword)
	if err != nil {
		status := http.StatusBadRequest
		message := "Password change failed"

		if strings.Contains(err.Error(), "current password") {
			message = "Current password is incorrect"
		} else if strings.Contains(err.Error(), "too short") {
			message = "New password must be at least 8 characters"
		}

		c.JSON(status, gin.H{
			"error":   "Password change failed",
			"message": message,
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Password changed successfully",
	})
}

// RequestPasswordReset handles password reset requests
// @Summary Request password reset
// @Description Sends a password reset link to the user's email
// @Tags authentication
// @Accept json
// @Produce json
// @Param request body map[string]string true "Email address"
// @Success 200 {object} map[string]interface{}
// @Failure 400 {object} map[string]interface{}
// @Failure 404 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/auth/forgot-password [post]
func (h *AuthHandler) RequestPasswordReset(c *gin.Context) {
	var req struct {
		Email string `json:"email" binding:"required,email"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Validation failed",
			"message": err.Error(),
		})
		return
	}

	// Generate password reset token
	resetToken, err := h.userService.GeneratePasswordResetToken(req.Email)
	if err != nil {
		// Don't reveal if email exists or not for security
		c.JSON(http.StatusOK, gin.H{
			"message": "If an account with that email exists, a password reset link has been sent",
		})
		return
	}

	// TODO: Send email with reset token
	// For now, just return success
	fmt.Printf("Password reset token for %s: %s\n", req.Email, resetToken)

	c.JSON(http.StatusOK, gin.H{
		"message": "If an account with that email exists, a password reset link has been sent",
	})
}

// ResetPassword handles password reset
// @Summary Reset password
// @Description Resets a user's password using a reset token
// @Tags authentication
// @Accept json
// @Produce json
// @Param request body map[string]string true "Reset token and new password"
// @Success 200 {object} map[string]interface{}
// @Failure 400 {object} map[string]interface{}
// @Failure 404 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/auth/reset-password [post]
func (h *AuthHandler) ResetPassword(c *gin.Context) {
	var req struct {
		Token       string `json:"token" binding:"required"`
		NewPassword string `json:"new_password" binding:"required,min=8"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Validation failed",
			"message": err.Error(),
		})
		return
	}

	// Reset password
	err := h.userService.ResetPassword(req.Token, req.NewPassword)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Password reset failed",
			"message": err.Error(),
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Password reset successfully",
	})
}

// Helper methods

// validateBearerToken extracts and validates bearer token from Authorization header
func (h *AuthHandler) validateBearerToken(c *gin.Context) (string, error) {
	authHeader := c.GetHeader("Authorization")
	if authHeader == "" {
		return "", fmt.Errorf("authorization header required")
	}

	const bearerPrefix = "Bearer "
	if !strings.HasPrefix(authHeader, bearerPrefix) {
		return "", fmt.Errorf("authorization header must be in format 'Bearer <token>'")
	}

	token := authHeader[len(bearerPrefix):]
	if token == "" {
		return "", fmt.Errorf("token cannot be empty")
	}

	return token, nil
}

// getTokenFromRequest extracts JWT token from request (header or cookie)
func (h *AuthHandler) getTokenFromRequest(c *gin.Context) (string, error) {
	// Try Authorization header first
	token, err := h.validateBearerToken(c)
	if err == nil {
		return token, nil
	}

	// Fallback to cookie (useful for refresh token endpoint)
	cookieToken, cookieErr := c.Cookie("access_token")
	if cookieErr == nil && cookieToken != "" {
		return cookieToken, nil
	}

	return "", fmt.Errorf("no valid token found")
}