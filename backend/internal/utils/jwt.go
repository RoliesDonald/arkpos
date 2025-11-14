package utils

import (
	"errors"
	"fmt"
	"os"
	"strings"
	"time"

	"github.com/golang-jwt/jwt/v5"
)

// JWTClaims represents the custom claims structure for our JWT tokens
type JWTClaims struct {
	UserID           uint     `json:"user_id"`
	Username         string   `json:"username"`
	Email            string   `json:"email"`
	Role             string   `json:"role"`
	BranchAssignments []uint  `json:"branch_assignments"`
	Permissions      []string `json:"permissions"`
	jwt.RegisteredClaims
}

// GenerateJWTToken creates a new JWT token with user claims
func GenerateJWTToken(userID uint, username, email, role string, branchAssignments []uint, permissions []string) (string, error) {
	// Validate required fields
	if userID == 0 {
		return "", errors.New("user ID is required")
	}
	if username == "" {
		return "", errors.New("username is required")
	}
	if role == "" {
		return "", errors.New("role is required")
	}

	// Get JWT secret from environment
	secret := os.Getenv("JWT_SECRET")
	if secret == "" {
		// Use a default secret for development (NOT recommended for production)
		secret = "your_super_secret_jwt_key_change_in_production"
	}

	// Create token with claims
	now := time.Now()
	claims := JWTClaims{
		UserID:           userID,
		Username:         username,
		Email:            email,
		Role:             role,
		BranchAssignments: branchAssignments,
		Permissions:      permissions,
		RegisteredClaims: jwt.RegisteredClaims{
			IssuedAt:  jwt.NewNumericDate(now),
			ExpiresAt: jwt.NewNumericDate(now.Add(15 * time.Minute)), // 15 minutes expiration
			Issuer:    "arkpos-backend",
			Subject:   fmt.Sprintf("%d", userID),
		},
	}

	// Create token with claims
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)

	// Sign token with secret
	tokenString, err := token.SignedString([]byte(secret))
	if err != nil {
		return "", fmt.Errorf("failed to sign token: %w", err)
	}

	return tokenString, nil
}

// ValidateJWTToken validates a JWT token and returns the claims
func ValidateJWTToken(tokenString string) (*JWTClaims, error) {
	// Get JWT secret from environment
	secret := os.Getenv("JWT_SECRET")
	if secret == "" {
		secret = "your_super_secret_jwt_key_change_in_production"
	}

	// Parse and validate token
	token, err := jwt.ParseWithClaims(tokenString, &JWTClaims{}, func(token *jwt.Token) (interface{}, error) {
		// Validate signing method
		if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, fmt.Errorf("unexpected signing method: %v", token.Header["alg"])
		}
		return []byte(secret), nil
	})

	if err != nil {
		return nil, fmt.Errorf("failed to parse token: %w", err)
	}

	// Extract and validate claims
	claims, ok := token.Claims.(*JWTClaims)
	if !ok || !token.Valid {
		return nil, errors.New("invalid token claims")
	}

	// Validate required claims
	if claims.UserID == 0 {
		return nil, errors.New("user ID claim is required")
	}
	if claims.Username == "" {
		return nil, errors.New("username claim is required")
	}
	if claims.Role == "" {
		return nil, errors.New("role claim is required")
	}

	return claims, nil
}

// ParseJWTToken parses a JWT token without validating claims (for testing)
func ParseJWTToken(tokenString string) (*jwt.Token, error) {
	// Get JWT secret from environment
	secret := os.Getenv("JWT_SECRET")
	if secret == "" {
		secret = "your_super_secret_jwt_key_change_in_production"
	}

	// Parse token without claims validation
	parser := jwt.NewParser(jwt.WithoutClaimsValidation())
	return parser.Parse(tokenString, func(token *jwt.Token) (interface{}, error) {
		return []byte(secret), nil
	})
}

// RefreshToken generates a new access token from a valid refresh token
func RefreshToken(refreshToken string) (string, error) {
	// Validate refresh token (should have longer expiration)
	claims, err := ValidateJWTToken(refreshToken)
	if err != nil {
		return "", fmt.Errorf("invalid refresh token: %w", err)
	}

	// Generate new access token with same user claims but shorter expiration
	return GenerateJWTToken(claims.UserID, claims.Username, claims.Email, claims.Role, claims.BranchAssignments, claims.Permissions)
}

// ExtractTokenFromHeader extracts JWT token from Authorization header
func ExtractTokenFromHeader(authHeader string) (string, error) {
	if authHeader == "" {
		return "", errors.New("authorization header is required")
	}

	const bearerPrefix = "Bearer "
	if !strings.HasPrefix(authHeader, bearerPrefix) {
		return "", errors.New("authorization header must start with 'Bearer '")
	}

	token := authHeader[len(bearerPrefix):]
	if token == "" {
		return "", errors.New("token cannot be empty")
	}

	return token, nil
}