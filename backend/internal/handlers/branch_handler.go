package handlers

import (
	"fmt"
	"net/http"
	"strconv"

	"arkpos-backend/internal/models"
	"arkpos-backend/internal/services"

	"github.com/gin-gonic/gin"
)

// BranchHandler handles HTTP requests for branch operations
type BranchHandler struct {
	branchService services.BranchService
}

// NewBranchHandler creates a new BranchHandler
func NewBranchHandler(branchService services.BranchService) *BranchHandler {
	return &BranchHandler{
		branchService: branchService,
	}
}

// CreateBranch handles the creation of a new branch
// @Summary Create a new branch
// @Description Creates a new branch with the provided details. Requires Super Admin permissions.
// @Tags branches
// @Accept json
// @Produce json
// @Param branch body models.BranchCreateRequest true "Branch creation request"
// @Success 201 {object} models.BranchResponse
// @Failure 400 {object} map[string]interface{}
// @Failure 401 {object} map[string]interface{}
// @Failure 403 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/branches [post]
func (h *BranchHandler) CreateBranch(c *gin.Context) {
	// Get user ID from context (set by auth middleware)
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

	// Get permissions from context
	permissionsValue, exists := c.Get("permissions")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error":   "Authentication required",
			"message": "User permissions not found",
		})
		return
	}

	permissions, ok := permissionsValue.([]string)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Internal server error",
			"message": "Invalid permissions format",
		})
		return
	}

	// Check if user has branch creation permission
	if !h.hasPermission(permissions, "branch:create") && !h.hasPermission(permissions, "*") {
		c.JSON(http.StatusForbidden, gin.H{
			"error":   "Access denied",
			"message": "You don't have permission to create branches",
		})
		return
	}

	// Parse request body
	var req models.BranchCreateRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Validation failed",
			"message": err.Error(),
		})
		return
	}

	// Validate request
	if err := h.validateCreateRequest(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Validation failed",
			"message": err.Error(),
		})
		return
	}

	// Create branch
	branch, err := h.branchService.CreateBranch(&req, userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Failed to create branch",
			"message": err.Error(),
		})
		return
	}

	// Return created branch
	c.JSON(http.StatusCreated, branch.ToResponse())
}

// GetBranch handles retrieving a branch by ID
// @Summary Get a branch by ID
// @Description Retrieves a branch by its ID. Requires branch read permission.
// @Tags branches
// @Produce json
// @Param id path int true "Branch ID"
// @Success 200 {object} models.BranchResponse
// @Failure 400 {object} map[string]interface{}
// @Failure 401 {object} map[string]interface{}
// @Failure 403 {object} map[string]interface{}
// @Failure 404 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/branches/{id} [get]
func (h *BranchHandler) GetBranch(c *gin.Context) {
	// Get user ID from context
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

	// Get permissions from context
	permissionsValue, exists := c.Get("permissions")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error":   "Authentication required",
			"message": "User permissions not found",
		})
		return
	}

	permissions, ok := permissionsValue.([]string)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Internal server error",
			"message": "Invalid permissions format",
		})
		return
	}

	// Check if user has branch read permission
	if !h.hasPermission(permissions, "branch:read") && !h.hasPermission(permissions, "*") {
		c.JSON(http.StatusForbidden, gin.H{
			"error":   "Access denied",
			"message": "You don't have permission to view branches",
		})
		return
	}

	// Parse branch ID from URL
	branchIDStr := c.Param("id")
	branchID, err := strconv.ParseUint(branchIDStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Invalid branch ID",
			"message": "Branch ID must be a valid integer",
		})
		return
	}

	// Get branch
	branch, err := h.branchService.GetBranch(uint(branchID), userID)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{
			"error":   "Branch not found",
			"message": err.Error(),
		})
		return
	}

	// Return branch
	c.JSON(http.StatusOK, branch.ToResponse())
}

// ListBranches handles retrieving a list of branches
// @Summary List branches
// @Description Retrieves a paginated list of branches. Requires branch read permission.
// @Tags branches
// @Produce json
// @Param page query int false "Page number (default: 1)"
// @Param limit query int false "Items per page (default: 10, max: 100)"
// @Success 200 {object} map[string]interface{}
// @Failure 401 {object} map[string]interface{}
// @Failure 403 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/branches [get]
func (h *BranchHandler) ListBranches(c *gin.Context) {
	// Get user ID from context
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

	// Get permissions from context
	permissionsValue, exists := c.Get("permissions")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error":   "Authentication required",
			"message": "User permissions not found",
		})
		return
	}

	permissions, ok := permissionsValue.([]string)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Internal server error",
			"message": "Invalid permissions format",
		})
		return
	}

	// Check if user has branch read permission
	if !h.hasPermission(permissions, "branch:read") && !h.hasPermission(permissions, "*") {
		c.JSON(http.StatusForbidden, gin.H{
			"error":   "Access denied",
			"message": "You don't have permission to view branches",
		})
		return
	}

	// Parse pagination parameters
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "10"))

	// Validate pagination
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}
	if limit > 100 {
		limit = 100
	}

	// Get branches
	branches, total, err := h.branchService.ListBranches(userID, page, limit)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Failed to retrieve branches",
			"message": err.Error(),
		})
		return
	}

	// Convert to response format
	branchResponses := make([]models.BranchResponse, len(branches))
	for i, branch := range branches {
		branchResponses[i] = branch.ToResponse()
	}

	// Return paginated response
	c.JSON(http.StatusOK, gin.H{
		"data":  branchResponses,
		"total": total,
		"page":  page,
		"limit": limit,
	})
}

// UpdateBranch handles updating an existing branch
// @Summary Update a branch
// @Description Updates an existing branch with the provided details. Requires branch update permission.
// @Tags branches
// @Accept json
// @Produce json
// @Param id path int true "Branch ID"
// @Param branch body models.BranchUpdateRequest true "Branch update request"
// @Success 200 {object} models.BranchResponse
// @Failure 400 {object} map[string]interface{}
// @Failure 401 {object} map[string]interface{}
// @Failure 403 {object} map[string]interface{}
// @Failure 404 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/branches/{id} [put]
func (h *BranchHandler) UpdateBranch(c *gin.Context) {
	// Get user ID from context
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

	// Get permissions from context
	permissionsValue, exists := c.Get("permissions")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error":   "Authentication required",
			"message": "User permissions not found",
		})
		return
	}

	permissions, ok := permissionsValue.([]string)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Internal server error",
			"message": "Invalid permissions format",
		})
		return
	}

	// Check if user has branch update permission
	if !h.hasPermission(permissions, "branch:update") && !h.hasPermission(permissions, "*") {
		c.JSON(http.StatusForbidden, gin.H{
			"error":   "Access denied",
			"message": "You don't have permission to update branches",
		})
		return
	}

	// Parse branch ID from URL
	branchIDStr := c.Param("id")
	branchID, err := strconv.ParseUint(branchIDStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Invalid branch ID",
			"message": "Branch ID must be a valid integer",
		})
		return
	}

	// Parse request body
	var req models.BranchUpdateRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Validation failed",
			"message": err.Error(),
		})
		return
	}

	// Update branch
	branch, err := h.branchService.UpdateBranch(uint(branchID), &req, userID)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{
			"error":   "Failed to update branch",
			"message": err.Error(),
		})
		return
	}

	// Return updated branch
	c.JSON(http.StatusOK, branch.ToResponse())
}

// DeleteBranch handles deleting a branch
// @Summary Delete a branch
// @Description Deletes a branch (soft delete). Requires branch delete permission.
// @Tags branches
// @Param id path int true "Branch ID"
// @Success 204
// @Failure 400 {object} map[string]interface{}
// @Failure 401 {object} map[string]interface{}
// @Failure 403 {object} map[string]interface{}
// @Failure 404 {object} map[string]interface{}
// @Failure 500 {object} map[string]interface{}
// @Router /api/v1/branches/{id} [delete]
func (h *BranchHandler) DeleteBranch(c *gin.Context) {
	// Get user ID from context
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

	// Get permissions from context
	permissionsValue, exists := c.Get("permissions")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{
			"error":   "Authentication required",
			"message": "User permissions not found",
		})
		return
	}

	permissions, ok := permissionsValue.([]string)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Internal server error",
			"message": "Invalid permissions format",
		})
		return
	}

	// Check if user has branch delete permission
	if !h.hasPermission(permissions, "branch:delete") && !h.hasPermission(permissions, "*") {
		c.JSON(http.StatusForbidden, gin.H{
			"error":   "Access denied",
			"message": "You don't have permission to delete branches",
		})
		return
	}

	// Parse branch ID from URL
	branchIDStr := c.Param("id")
	branchID, err := strconv.ParseUint(branchIDStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Invalid branch ID",
			"message": "Branch ID must be a valid integer",
		})
		return
	}

	// Delete branch
	err = h.branchService.DeleteBranch(uint(branchID), userID)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{
			"error":   "Failed to delete branch",
			"message": err.Error(),
		})
		return
	}

	// Return no content
	c.Status(http.StatusNoContent)
}

// Helper methods

func (h *BranchHandler) hasPermission(permissions []string, requiredPermission string) bool {
	for _, permission := range permissions {
		if permission == "*" || permission == requiredPermission {
			return true
		}
		// Handle wildcard permissions like "branch:*"
		if len(permission) > 2 && permission[len(permission)-2:] == ":*" {
			prefix := permission[:len(permission)-1]
			if len(requiredPermission) >= len(prefix) && requiredPermission[:len(prefix)] == prefix {
				return true
			}
		}
	}
	return false
}

func (h *BranchHandler) validateCreateRequest(req *models.BranchCreateRequest) error {
	if req.Name == "" {
		return fmt.Errorf("branch name is required")
	}
	if len(req.Name) < 3 {
		return fmt.Errorf("branch name must be at least 3 characters")
	}
	if req.Code == "" {
		return fmt.Errorf("branch code is required")
	}
	if req.TaxRate < 0 || req.TaxRate > 1.0 {
		return fmt.Errorf("tax rate must be between 0 and 1.0")
	}
	return nil
}