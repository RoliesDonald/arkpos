package unit

import (
	"testing"
	"time"

	"arkpos-backend/internal/utils"

	"github.com/golang-jwt/jwt/v5"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestJWTGenerator_ShouldGenerateValidJWTTokenWithUserClaims(t *testing.T) {
	// Arrange
	userID := uint(1)
	username := "admin"
	email := "admin@arkpos.com"
	role := "super_admin"
	branchAssignments := []uint{1, 2}
	permissions := []string{"branch:*", "user:*", "inventory:*"}

	// Act
	token, err := utils.GenerateJWTToken(userID, username, email, role, branchAssignments, permissions)

	// Assert
	require.NoError(t, err)
	assert.NotEmpty(t, token)
}

func TestJWTGenerator_ShouldRejectTokenGenerationWithoutUserID(t *testing.T) {
	// Arrange
	userID := uint(0)
	username := "admin"
	email := "admin@arkpos.com"
	role := "super_admin"

	// Act
	token, err := utils.GenerateJWTToken(userID, username, email, role, []uint{}, []string{})

	// Assert
	require.Error(t, err)
	assert.Empty(t, token)
	assert.Contains(t, err.Error(), "user ID is required")
}

func TestJWTGenerator_ShouldIncludeBranchAssignmentsInTokenClaims(t *testing.T) {
	// Arrange
	userID := uint(1)
	branchAssignments := []uint{1, 2, 3}

	// Act
	token, err := utils.GenerateJWTToken(userID, "admin", "admin@arkpos.com", "admin", branchAssignments, []string{})

	// Assert
	require.NoError(t, err)

	// Verify token contains branch assignments
	claims, err := utils.ValidateJWTToken(token)
	require.NoError(t, err)
	assert.Equal(t, branchAssignments, claims.BranchAssignments)
}

func TestJWTGenerator_ShouldIncludeUserPermissionsInTokenClaims(t *testing.T) {
	// Arrange
	userID := uint(1)
	permissions := []string{"branch:create", "branch:read", "inventory:*"}

	// Act
	token, err := utils.GenerateJWTToken(userID, "admin", "admin@arkpos.com", "admin", []uint{}, permissions)

	// Assert
	require.NoError(t, err)

	// Verify token contains permissions
	claims, err := utils.ValidateJWTToken(token)
	require.NoError(t, err)
	assert.Equal(t, permissions, claims.Permissions)
}

func TestJWTGenerator_ShouldSetAppropriateExpirationTime(t *testing.T) {
	// Arrange
	userID := uint(1)

	// Act
	token, err := utils.GenerateJWTToken(userID, "admin", "admin@arkpos.com", "admin", []uint{}, []string{})

	// Assert
	require.NoError(t, err)

	// Verify token expiration is within expected time (15 minutes)
	claims, err := utils.ValidateJWTToken(token)
	require.NoError(t, err)

	expectedExpiry := time.Now().Add(15 * time.Minute)
	actualExpiry := claims.ExpiresAt.Time

	// Allow 1 minute tolerance
	assert.WithinDuration(t, expectedExpiry, actualExpiry, time.Minute)
}

func TestJWTGenerator_ShouldUseSecureSigningMethod(t *testing.T) {
	// Arrange
	userID := uint(1)

	// Act
	token, err := utils.GenerateJWTToken(userID, "admin", "admin@arkpos.com", "admin", []uint{}, []string{})

	// Assert
	require.NoError(t, err)

	// Verify token uses HS256 signing method
	parsedToken, err := utils.ParseJWTToken(token)
	require.NoError(t, err)

	method, ok := parsedToken.Method.(*jwt.SigningMethodHMAC)
	assert.True(t, ok)
	assert.Equal(t, "HS256", method.Alg())
}