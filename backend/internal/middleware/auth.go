package middleware

import (
	"net/http"
	"strings"

	"arkpos-backend/internal/utils"

	"github.com/gin-gonic/gin"
)

// AuthMiddleware creates a JWT authentication middleware
func AuthMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		// Get Authorization header
		authHeader := c.GetHeader("Authorization")

		// Extract token from header
		token, err := utils.ExtractTokenFromHeader(authHeader)
		if err != nil {
			c.JSON(http.StatusUnauthorized, gin.H{
				"error":   "Authentication failed",
				"message": err.Error(),
			})
			c.Abort()
			return
		}

		// Validate token
		claims, err := utils.ValidateJWTToken(token)
		if err != nil {
			c.JSON(http.StatusUnauthorized, gin.H{
				"error":   "Authentication failed",
				"message": "Invalid token: " + err.Error(),
			})
			c.Abort()
			return
		}

		// Set user claims in context for downstream handlers
		c.Set("user_claims", claims)
		c.Set("user_id", claims.UserID)
		c.Set("username", claims.Username)
		c.Set("role", claims.Role)
		c.Set("branch_assignments", claims.BranchAssignments)
		c.Set("permissions", claims.Permissions)

		// Continue to next handler
		c.Next()
	}
}

// RequireAuth is a helper middleware that ensures authentication
// It's an alias for AuthMiddleware() but provides semantic clarity
func RequireAuth() gin.HandlerFunc {
	return AuthMiddleware()
}

// OptionalAuth is a middleware that sets user context if token is present
// but doesn't abort if token is missing/invalid (useful for optional auth endpoints)
func OptionalAuth() gin.HandlerFunc {
	return func(c *gin.Context) {
		// Get Authorization header
		authHeader := c.GetHeader("Authorization")
		if authHeader == "" {
			// No token provided, continue without setting user context
			c.Next()
			return
		}

		// Extract token from header
		token, err := utils.ExtractTokenFromHeader(authHeader)
		if err != nil {
			// Invalid header format, continue without setting user context
			c.Next()
			return
		}

		// Validate token
		claims, err := utils.ValidateJWTToken(token)
		if err != nil {
			// Invalid token, continue without setting user context
			c.Next()
			return
		}

		// Set user claims in context for downstream handlers
		c.Set("user_claims", claims)
		c.Set("user_id", claims.UserID)
		c.Set("username", claims.Username)
		c.Set("role", claims.Role)
		c.Set("branch_assignments", claims.BranchAssignments)
		c.Set("permissions", claims.Permissions)

		// Continue to next handler
		c.Next()
	}
}

// CORSMiddleware creates a CORS middleware for cross-origin requests
func CORSMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		origin := c.Request.Header.Get("Origin")

		// Allow specific origins or all for development
		allowedOrigins := []string{
			"http://localhost:3000", // Next.js frontend
			"http://localhost:3001", // Alternative frontend port
			"http://127.0.0.1:3000",
			"http://127.0.0.1:3001",
		}

		// Check if the origin is allowed
		isAllowed := false
		for _, allowedOrigin := range allowedOrigins {
			if origin == allowedOrigin {
				isAllowed = true
				break
			}
		}

		// For development, allow all origins
		if origin == "" || !isAllowed {
			c.Header("Access-Control-Allow-Origin", "*")
		} else {
			c.Header("Access-Control-Allow-Origin", origin)
		}

		c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Origin, Content-Type, Accept, Authorization, X-Requested-With")
		c.Header("Access-Control-Expose-Headers", "Content-Length")
		c.Header("Access-Control-Allow-Credentials", "true")

		// Handle preflight requests
		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}

		c.Next()
	}
}

// RequirePermission creates a middleware that checks if the user has the required permission
func RequirePermission(permission string) gin.HandlerFunc {
	return func(c *gin.Context) {
		// Get user permissions from context (set by AuthMiddleware)
		permissionsValue, exists := c.Get("permissions")
		if !exists {
			c.JSON(http.StatusForbidden, gin.H{
				"error":   "Access denied",
				"message": "No permissions found in context",
			})
			c.Abort()
			return
		}

		permissions, ok := permissionsValue.([]string)
		if !ok {
			c.JSON(http.StatusForbidden, gin.H{
				"error":   "Access denied",
				"message": "Invalid permissions format in context",
			})
			c.Abort()
			return
		}

		// Check if user has the required permission
		hasPermission := false
		for _, p := range permissions {
			if strings.EqualFold(p, permission) {
				hasPermission = true
				break
			}
			// Check for wildcard permissions
			if strings.HasSuffix(p, ":*") {
				prefix := strings.TrimSuffix(p, ":*")
				if strings.HasPrefix(permission, prefix+":") {
					hasPermission = true
					break
				}
			}
			// Super admin permission
			if p == "*" {
				hasPermission = true
				break
			}
		}

		if !hasPermission {
			c.JSON(http.StatusForbidden, gin.H{
				"error":   "Access denied",
				"message": "Insufficient permissions",
				"required": permission,
			})
			c.Abort()
			return
		}

		c.Next()
	}
}