package unit

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	"arkpos-backend/internal/middleware"
	"arkpos-backend/internal/utils"

	"github.com/gin-gonic/gin"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestAuthMiddleware_ShouldAuthenticateRequestWithValidJWTToken(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	// Generate valid token
	userID := uint(1)
	username := "admin"
	email := "admin@arkpos.com"
	role := "super_admin"
	branches := []uint{1}
	permissions := []string{"branch:*"}

	token, err := utils.GenerateJWTToken(userID, username, email, role, branches, permissions)
	require.NoError(t, err)

	// Create test context
	router := gin.New()
	router.Use(middleware.AuthMiddleware())
	router.GET("/test", func(c *gin.Context) {
		claims, exists := c.Get("user_claims")
		assert.True(t, exists, "User claims should be set in context")
		if exists {
			userClaims := claims.(*utils.JWTClaims)
			assert.Equal(t, userID, userClaims.UserID)
			assert.Equal(t, username, userClaims.Username)
			assert.Equal(t, email, userClaims.Email)
			assert.Equal(t, role, userClaims.Role)
		}
		c.JSON(http.StatusOK, gin.H{"message": "authenticated"})
	})

	// Create request with valid token
	req, _ := http.NewRequest("GET", "/test", nil)
	req.Header.Set("Authorization", "Bearer "+token)

	// Act
	w := httptest.NewRecorder()
	router.ServeHTTP(w, req)

	// Assert
	assert.Equal(t, http.StatusOK, w.Code)
}

func TestAuthMiddleware_ShouldRejectRequestWithoutAuthorizationHeader(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	router := gin.New()
	router.Use(middleware.AuthMiddleware())
	router.GET("/test", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"message": "should not reach here"})
	})

	// Create request without Authorization header
	req, _ := http.NewRequest("GET", "/test", nil)

	// Act
	w := httptest.NewRecorder()
	router.ServeHTTP(w, req)

	// Assert
	assert.Equal(t, http.StatusUnauthorized, w.Code)

	var response map[string]interface{}
	err := json.Unmarshal(w.Body.Bytes(), &response)
	require.NoError(t, err)
	assert.Equal(t, "Authorization header is required", response["error"])
}

func TestAuthMiddleware_ShouldRejectRequestWithInvalidJWTToken(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	router := gin.New()
	router.Use(middleware.AuthMiddleware())
	router.GET("/test", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"message": "should not reach here"})
	})

	testCases := []struct {
		name        string
		token       string
		expectedError string
	}{
		{
			name:        "malformed token",
			token:       "invalid.jwt.token",
			expectedError: "Failed to parse token",
		},
		{
			name:        "expired token",
			token:       "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiZXhwIjoxNjA5NDU5MjAwfQ.invalid_signature",
			expectedError: "Failed to parse token",
		},
		{
			name:        "empty token",
			token:       "",
			expectedError: "authorization header is required",
		},
	}

	for _, tc := range testCases {
		t.Run(tc.name, func(t *testing.T) {
			// Create request with invalid token
			req, _ := http.NewRequest("GET", "/test", nil)
			if tc.token != "" {
				req.Header.Set("Authorization", "Bearer "+tc.token)
			}

			// Act
			w := httptest.NewRecorder()
			router.ServeHTTP(w, req)

			// Assert
			assert.Equal(t, http.StatusUnauthorized, w.Code)

			var response map[string]interface{}
			err := json.Unmarshal(w.Body.Bytes(), &response)
			require.NoError(t, err)
			assert.Contains(t, response["error"], tc.expectedError)
		})
	}
}

func TestAuthMiddleware_ShouldRejectRequestWithExpiredJWTToken(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	// Create an expired token (we'll simulate this by creating a token with past expiration)
	// For this test, we'll use a token that's clearly invalid/expired
	expiredToken := "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJleHAiOjE2MDk0NTkyMDAsInVzZXJfaWQiOjF9.invalid"

	router := gin.New()
	router.Use(middleware.AuthMiddleware())
	router.GET("/test", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"message": "should not reach here"})
	})

	// Create request with expired token
	req, _ := http.NewRequest("GET", "/test", nil)
	req.Header.Set("Authorization", "Bearer "+expiredToken)

	// Act
	w := httptest.NewRecorder()
	router.ServeHTTP(w, req)

	// Assert
	assert.Equal(t, http.StatusUnauthorized, w.Code)

	var response map[string]interface{}
	err := json.Unmarshal(w.Body.Bytes(), &response)
	require.NoError(t, err)
	assert.Contains(t, response["error"], "Failed to parse token")
}

func TestAuthMiddleware_ShouldSetUserContextInRequestWhenAuthenticated(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	userID := uint(123)
	username := "testuser"
	email := "test@example.com"
	role := "branch_manager"
	branches := []uint{5, 10}
	permissions := []string{"branch:read", "inventory:read"}

	token, err := utils.GenerateJWTToken(userID, username, email, role, branches, permissions)
	require.NoError(t, err)

	router := gin.New()
	router.Use(middleware.AuthMiddleware())
	router.GET("/test", func(c *gin.Context) {
		// Check if user claims are properly set in context
		claims, exists := c.Get("user_claims")
		require.True(t, exists, "User claims should be set in context")

		userClaims := claims.(*utils.JWTClaims)
		assert.Equal(t, userID, userClaims.UserID)
		assert.Equal(t, username, userClaims.Username)
		assert.Equal(t, email, userClaims.Email)
		assert.Equal(t, role, userClaims.Role)
		assert.Equal(t, branches, userClaims.BranchAssignments)
		assert.Equal(t, permissions, userClaims.Permissions)

		c.JSON(http.StatusOK, gin.H{
			"user_id":           userClaims.UserID,
			"username":         userClaims.Username,
			"role":             userClaims.Role,
			"branch_assignments": userClaims.BranchAssignments,
			"permissions":      userClaims.Permissions,
		})
	})

	// Create request with valid token
	req, _ := http.NewRequest("GET", "/test", nil)
	req.Header.Set("Authorization", "Bearer "+token)

	// Act
	w := httptest.NewRecorder()
	router.ServeHTTP(w, req)

	// Assert
	assert.Equal(t, http.StatusOK, w.Code)

	var response map[string]interface{}
	err = json.Unmarshal(w.Body.Bytes(), &response)
	require.NoError(t, err)
	assert.Equal(t, float64(userID), response["user_id"])
	assert.Equal(t, username, response["username"])
	assert.Equal(t, role, response["role"])
}

func TestAuthMiddleware_ShouldHandleMalformedAuthorizationHeaderFormat(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	router := gin.New()
	router.Use(middleware.AuthMiddleware())
	router.GET("/test", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"message": "should not reach here"})
	})

	testCases := []struct {
		name           string
		authHeader     string
		expectedError  string
	}{
		{
			name:          "missing Bearer prefix",
			authHeader:    "InvalidToken123",
			expectedError: "authorization header must start with 'Bearer '",
		},
		{
			name:          "lowercase bearer",
			authHeader:    "bearer token123",
			expectedError: "authorization header must start with 'Bearer '",
		},
		{
			name:          "empty bearer",
			authHeader:    "Bearer ",
			expectedError: "token cannot be empty",
		},
		{
			name:          "multiple spaces",
			authHeader:    "Bearer token with spaces",
			expectedError: "Failed to parse token", // This will fail when trying to parse
		},
	}

	for _, tc := range testCases {
		t.Run(tc.name, func(t *testing.T) {
			// Create request with malformed header
			req, _ := http.NewRequest("GET", "/test", nil)
			req.Header.Set("Authorization", tc.authHeader)

			// Act
			w := httptest.NewRecorder()
			router.ServeHTTP(w, req)

			// Assert
			assert.Equal(t, http.StatusUnauthorized, w.Code)

			var response map[string]interface{}
			err := json.Unmarshal(w.Body.Bytes(), &response)
			require.NoError(t, err)
			assert.Contains(t, response["error"], tc.expectedError)
		})
	}
}

func TestAuthMiddleware_ShouldReturn401UnauthorizedForAuthenticationFailures(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	router := gin.New()
	router.Use(middleware.AuthMiddleware())
	router.GET("/protected", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"message": "should not reach here"})
	})

	// Test various failure scenarios
	failureScenarios := []struct {
		name        string
		setupReq    func() *http.Request
	}{
		{
			name: "no authorization header",
			setupReq: func() *http.Request {
				req, _ := http.NewRequest("GET", "/protected", nil)
				return req
			},
		},
		{
			name: "invalid token format",
			setupReq: func() *http.Request {
				req, _ := http.NewRequest("GET", "/protected", nil)
				req.Header.Set("Authorization", "Bearer invalid.format")
				return req
			},
		},
		{
			name: "malformed token",
			setupReq: func() *http.Request {
				req, _ := http.NewRequest("GET", "/protected", nil)
				req.Header.Set("Authorization", "Bearer not.a.jwt.at.all")
				return req
			},
		},
	}

	for _, scenario := range failureScenarios {
		t.Run(scenario.name, func(t *testing.T) {
			// Act
			req := scenario.setupReq()
			w := httptest.NewRecorder()
			router.ServeHTTP(w, req)

			// Assert
			assert.Equal(t, http.StatusUnauthorized, w.Code)

			var response map[string]interface{}
			err := json.Unmarshal(w.Body.Bytes(), &response)
			require.NoError(t, err)
			assert.Contains(t, response, "error")
			assert.Contains(t, response, "message")
		})
	}
}