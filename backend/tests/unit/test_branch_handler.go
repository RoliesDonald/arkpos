package unit

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	"arkpos-backend/internal/handlers"
	"arkpos-backend/internal/models"
	"arkpos-backend/internal/utils"

	"github.com/gin-gonic/gin"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/mock"
	"github.com/stretchr/testify/require"
)

// MockBranchService is a mock implementation of the branch service interface
type MockBranchService struct {
	mock.Mock
}

func (m *MockBranchService) CreateBranch(req *models.BranchCreateRequest, userID uint) (*models.Branch, error) {
	args := m.Called(req, userID)
	if args.Get(0) == nil {
		return nil, args.Error(1)
	}
	return args.Get(0).(*models.Branch), args.Error(1)
}

func (m *MockBranchService) GetBranch(id uint, userID uint) (*models.Branch, error) {
	args := m.Called(id, userID)
	if args.Get(0) == nil {
		return nil, args.Error(1)
	}
	return args.Get(0).(*models.Branch), args.Error(1)
}

func (m *MockBranchService) ListBranches(userID uint, page, limit int) ([]models.Branch, int64, error) {
	args := m.Called(userID, page, limit)
	return args.Get(0).([]models.Branch), args.Get(1).(int64), args.Error(2)
}

func (m *MockBranchService) UpdateBranch(id uint, req *models.BranchUpdateRequest, userID uint) (*models.Branch, error) {
	args := m.Called(id, req, userID)
	if args.Get(0) == nil {
		return nil, args.Error(1)
	}
	return args.Get(0).(*models.Branch), args.Error(1)
}

func (m *MockBranchService) DeleteBranch(id uint, userID uint) error {
	args := m.Called(id, userID)
	return args.Error(0)
}

func TestBranchHandler_ShouldCreateBranchWithSuperAdminPermission(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	mockService := new(MockBranchService)
	handler := handlers.NewBranchHandler(mockService)

	// Create request payload
	createReq := models.BranchCreateRequest{
		Code:    "BR001",
		Name:    "Test Branch",
		Address: "123 Test St",
		Phone:   "123-456-7890",
		Email:   "test@branch.com",
		TaxRate: 0.0825,
	}

	expectedBranch := &models.Branch{
		BaseModel: models.BaseModel{ID: 1},
		Code:      createReq.Code,
		Name:      createReq.Name,
		Address:   createReq.Address,
		Phone:     createReq.Phone,
		Email:     createReq.Email,
		TaxRate:   createReq.TaxRate,
		Status:    models.BranchStatusActive,
	}

	mockService.On("CreateBranch", &createReq, uint(1)).Return(expectedBranch, nil)

	// Create router with auth middleware and handler
	router := gin.New()

	// Mock authentication middleware
	router.Use(func(c *gin.Context) {
		// Set user context as if authenticated as Super Admin
		claims := &utils.JWTClaims{
			UserID:      1,
			Username:    "admin",
			Email:       "admin@arkpos.com",
			Role:        "super_admin",
			Permissions: []string{"*"},
		}
		c.Set("user_claims", claims)
		c.Set("user_id", claims.UserID)
		c.Set("permissions", claims.Permissions)
		c.Next()
	})

	router.POST("/api/v1/branches", handler.CreateBranch)

	// Create request body
	reqBody, _ := json.Marshal(createReq)
	req, _ := http.NewRequest("POST", "/api/v1/branches", bytes.NewBuffer(reqBody))
	req.Header.Set("Content-Type", "application/json")

	// Act
	w := httptest.NewRecorder()
	router.ServeHTTP(w, req)

	// Assert
	assert.Equal(t, http.StatusCreated, w.Code)

	var response map[string]interface{}
	err := json.Unmarshal(w.Body.Bytes(), &response)
	require.NoError(t, err)

	assert.Equal(t, float64(expectedBranch.ID), response["id"])
	assert.Equal(t, expectedBranch.Code, response["code"])
	assert.Equal(t, expectedBranch.Name, response["name"])
	assert.Equal(t, expectedBranch.Status, response["status"])

	mockService.AssertExpectations(t)
}

func TestBranchHandler_ShouldRejectCreateBranchWithoutSuperAdminPermission(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	mockService := new(MockBranchService)
	handler := handlers.NewBranchHandler(mockService)

	// Create request payload
	createReq := models.BranchCreateRequest{
		Code:    "BR001",
		Name:    "Test Branch",
		TaxRate: 0.0825,
	}

	// Create router with auth middleware for regular user
	router := gin.New()

	// Mock authentication middleware for regular user (non-super admin)
	router.Use(func(c *gin.Context) {
		claims := &utils.JWTClaims{
			UserID:      2,
			Username:    "manager",
			Email:       "manager@arkpos.com",
			Role:        "branch_manager",
			Permissions: []string{"branch:read", "inventory:read"}, // No create permission
		}
		c.Set("user_claims", claims)
		c.Set("user_id", claims.UserID)
		c.Set("permissions", claims.Permissions)
		c.Next()
	})

	router.POST("/api/v1/branches", handler.CreateBranch)

	// Create request body
	reqBody, _ := json.Marshal(createReq)
	req, _ := http.NewRequest("POST", "/api/v1/branches", bytes.NewBuffer(reqBody))
	req.Header.Set("Content-Type", "application/json")

	// Act
	w := httptest.NewRecorder()
	router.ServeHTTP(w, req)

	// Assert
	assert.Equal(t, http.StatusForbidden, w.Code)

	var response map[string]interface{}
	err := json.Unmarshal(w.Body.Bytes(), &response)
	require.NoError(t, err)

	assert.Equal(t, "Access denied", response["error"])
	assert.Contains(t, response["message"], "permission")

	// Ensure service was not called
	mockService.AssertNotCalled(t, "CreateBranch")
}

func TestBranchHandler_ShouldRejectCreateBranchWithInvalidData(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	mockService := new(MockBranchService)
	handler := handlers.NewBranchHandler(mockService)

	testCases := []struct {
		name        string
		requestBody interface{}
		expectedError string
	}{
		{
			name:        "missing required fields",
			requestBody: map[string]interface{}{}, // Empty request
			expectedError: "required",
		},
		{
			name: "invalid tax rate",
			requestBody: map[string]interface{}{
				"code":    "BR001",
				"name":    "Test Branch",
				"tax_rate": 1.5, // Invalid - should be <= 1.0
			},
			expectedError: "tax_rate",
		},
		{
			name: "name too short",
			requestBody: map[string]interface{}{
				"code":    "BR001",
				"name":    "Br", // Too short
				"tax_rate": 0.0825,
			},
			expectedError: "name",
		},
	}

	for _, tc := range testCases {
		t.Run(tc.name, func(t *testing.T) {
			// Create router with Super Admin auth
			router := gin.New()
			router.Use(func(c *gin.Context) {
				claims := &utils.JWTClaims{
					UserID:      1,
					Role:        "super_admin",
					Permissions: []string{"*"},
				}
				c.Set("user_claims", claims)
				c.Set("user_id", claims.UserID)
				c.Set("permissions", claims.Permissions)
				c.Next()
			})

			router.POST("/api/v1/branches", handler.CreateBranch)

			// Create request body
			reqBody, _ := json.Marshal(tc.requestBody)
			req, _ := http.NewRequest("POST", "/api/v1/branches", bytes.NewBuffer(reqBody))
			req.Header.Set("Content-Type", "application/json")

			// Act
			w := httptest.NewRecorder()
			router.ServeHTTP(w, req)

			// Assert
			assert.Equal(t, http.StatusBadRequest, w.Code)

			var response map[string]interface{}
			err := json.Unmarshal(w.Body.Bytes(), &response)
			require.NoError(t, err)

			assert.Contains(t, response["error"], tc.expectedError)
		})
	}
}

func TestBranchHandler_ShouldGetBranchWithValidPermissions(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	mockService := new(MockBranchService)
	handler := handlers.NewBranchHandler(mockService)

	expectedBranch := &models.Branch{
		BaseModel: models.BaseModel{ID: 1},
		Code:      "BR001",
		Name:      "Test Branch",
		Status:    models.BranchStatusActive,
	}

	mockService.On("GetBranch", uint(1), uint(1)).Return(expectedBranch, nil)

	// Create router with Super Admin auth
	router := gin.New()
	router.Use(func(c *gin.Context) {
		claims := &utils.JWTClaims{
			UserID:      1,
			Role:        "super_admin",
			Permissions: []string{"*"},
		}
		c.Set("user_claims", claims)
		c.Set("user_id", claims.UserID)
		c.Set("permissions", claims.Permissions)
		c.Next()
	})

	router.GET("/api/v1/branches/:id", handler.GetBranch)

	// Create request
	req, _ := http.NewRequest("GET", "/api/v1/branches/1", nil)

	// Act
	w := httptest.NewRecorder()
	router.ServeHTTP(w, req)

	// Assert
	assert.Equal(t, http.StatusOK, w.Code)

	var response map[string]interface{}
	err := json.Unmarshal(w.Body.Bytes(), &response)
	require.NoError(t, err)

	assert.Equal(t, float64(expectedBranch.ID), response["id"])
	assert.Equal(t, expectedBranch.Code, response["code"])
	assert.Equal(t, expectedBranch.Name, response["name"])

	mockService.AssertExpectations(t)
}

func TestBranchHandler_ShouldListBranchesWithPermissions(t *testing.T) {
	// Arrange
	gin.SetMode(gin.TestMode)

	mockService := new(MockBranchService)
	handler := handlers.NewBranchHandler(mockService)

	expectedBranches := []models.Branch{
		{BaseModel: models.BaseModel{ID: 1}, Code: "BR001", Name: "Branch 1"},
		{BaseModel: models.BaseModel{ID: 2}, Code: "BR002", Name: "Branch 2"},
	}
	expectedTotal := int64(len(expectedBranches))

	mockService.On("ListBranches", uint(1), 1, 10).Return(expectedBranches, expectedTotal, nil)

	// Create router with Super Admin auth
	router := gin.New()
	router.Use(func(c *gin.Context) {
		claims := &utils.JWTClaims{
			UserID:      1,
			Role:        "super_admin",
			Permissions: []string{"*"},
		}
		c.Set("user_claims", claims)
		c.Set("user_id", claims.UserID)
		c.Set("permissions", claims.Permissions)
		c.Next()
	})

	router.GET("/api/v1/branches", handler.ListBranches)

	// Create request
	req, _ := http.NewRequest("GET", "/api/v1/branches?page=1&limit=10", nil)

	// Act
	w := httptest.NewRecorder()
	router.ServeHTTP(w, req)

	// Assert
	assert.Equal(t, http.StatusOK, w.Code)

	var response map[string]interface{}
	err := json.Unmarshal(w.Body.Bytes(), &response)
	require.NoError(t, err)

	assert.Equal(t, float64(expectedTotal), response["total"])

	data := response["data"].([]interface{})
	assert.Len(t, data, len(expectedBranches))

	mockService.AssertExpectations(t)
}