package services

import (
	"errors"
	"fmt"

	"arkpos-backend/internal/models"
	"gorm.io/gorm"
)

// MockBranchService implements the BranchService interface for testing
// This is a temporary implementation for the TDD approach
type MockBranchService struct{}

func NewMockBranchService() BranchService {
	return &MockBranchService{}
}

func (s *MockBranchService) CreateBranch(req *models.BranchCreateRequest, userID uint) (*models.Branch, error) {
	// Basic validation
	if req.Name == "" {
		return nil, errors.New("branch name is required")
	}
	if req.Code == "" {
		return nil, errors.New("branch code is required")
	}

	// Create a mock branch for testing
	branch := &models.Branch{
		BaseModel: models.BaseModel{ID: 1},
		Code:      req.Code,
		Name:      req.Name,
		Address:   req.Address,
		Phone:     req.Phone,
		Email:     req.Email,
		TaxRate:   req.TaxRate,
		Status:    models.BranchStatusActive,
	}

	return branch, nil
}

func (s *MockBranchService) GetBranch(id uint, userID uint) (*models.Branch, error) {
	if id == 0 {
		return nil, errors.New("branch not found")
	}

	branch := &models.Branch{
		BaseModel: models.BaseModel{ID: id},
		Code:      fmt.Sprintf("BR%03d", id),
		Name:      fmt.Sprintf("Test Branch %d", id),
		Status:    models.BranchStatusActive,
	}

	return branch, nil
}

func (s *MockBranchService) ListBranches(userID uint, page, limit int) ([]models.Branch, int64, error) {
	branches := []models.Branch{
		{
			BaseModel: models.BaseModel{ID: 1},
			Code:      "BR001",
			Name:      "Test Branch 1",
			Status:    models.BranchStatusActive,
		},
		{
			BaseModel: models.BaseModel{ID: 2},
			Code:      "BR002",
			Name:      "Test Branch 2",
			Status:    models.BranchStatusActive,
		},
	}

	return branches, int64(len(branches)), nil
}

func (s *MockBranchService) UpdateBranch(id uint, req *models.BranchUpdateRequest, userID uint) (*models.Branch, error) {
	if id == 0 {
		return nil, errors.New("branch not found")
	}

	branch := &models.Branch{
		BaseModel: models.BaseModel{ID: id},
		Code:      fmt.Sprintf("BR%03d", id),
		Name:      "Updated Branch",
		Status:    models.BranchStatusActive,
	}

	// Apply updates if provided
	if req.Name != nil {
		branch.Name = *req.Name
	}

	return branch, nil
}

func (s *MockBranchService) DeleteBranch(id uint, userID uint) error {
	if id == 0 {
		return errors.New("branch not found")
	}
	return nil
}

// BranchService interface defines the contract for branch operations
type BranchService interface {
	CreateBranch(req *models.BranchCreateRequest, userID uint) (*models.Branch, error)
	GetBranch(id uint, userID uint) (*models.Branch, error)
	ListBranches(userID uint, page, limit int) ([]models.Branch, int64, error)
	UpdateBranch(id uint, req *models.BranchUpdateRequest, userID uint) (*models.Branch, error)
	DeleteBranch(id uint, userID uint) error
}

// DatabaseBranchService implements BranchService using database operations
type DatabaseBranchService struct {
	db *gorm.DB
}

// NewBranchService creates a new database-backed branch service
func NewBranchService(db *gorm.DB) BranchService {
	return &DatabaseBranchService{
		db: db,
	}
}

// CreateBranch creates a new branch in the database
func (s *DatabaseBranchService) CreateBranch(req *models.BranchCreateRequest, userID uint) (*models.Branch, error) {
	// Basic validation
	if req.Name == "" {
		return nil, errors.New("branch name is required")
	}
	if req.Code == "" {
		return nil, errors.New("branch code is required")
	}
	if req.TaxRate < 0 || req.TaxRate > 1 {
		return nil, errors.New("tax rate must be between 0 and 1")
	}

	// Check if branch code already exists
	var existingBranch models.Branch
	err := s.db.Where("code = ?", req.Code).First(&existingBranch).Error
	if err == nil {
		return nil, errors.New("branch code already exists")
	}
	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, fmt.Errorf("failed to check for existing branch: %w", err)
	}

	// Create branch
	branch := &models.Branch{
		Code:          req.Code,
		Name:          req.Name,
		Address:       req.Address,
		Phone:         req.Phone,
		Email:         req.Email,
		BusinessHours: req.BusinessHours,
		TaxRate:       req.TaxRate,
		Status:        models.BranchStatusActive,
	}

	if err := s.db.Create(branch).Error; err != nil {
		return nil, fmt.Errorf("failed to create branch: %w", err)
	}

	return branch, nil
}

// GetBranch retrieves a branch by ID
func (s *DatabaseBranchService) GetBranch(id uint, userID uint) (*models.Branch, error) {
	var branch models.Branch
	err := s.db.First(&branch, id).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, errors.New("branch not found")
		}
		return nil, fmt.Errorf("failed to get branch: %w", err)
	}

	return &branch, nil
}

// ListBranches retrieves a paginated list of branches
func (s *DatabaseBranchService) ListBranches(userID uint, page, limit int) ([]models.Branch, int64, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 || limit > 100 {
		limit = 10
	}

	var branches []models.Branch
	var total int64

	// Get total count
	if err := s.db.Model(&models.Branch{}).Count(&total).Error; err != nil {
		return nil, 0, fmt.Errorf("failed to count branches: %w", err)
	}

	// Get paginated results
	offset := (page - 1) * limit
	err := s.db.Offset(offset).Limit(limit).Find(&branches).Error
	if err != nil {
		return nil, 0, fmt.Errorf("failed to list branches: %w", err)
	}

	return branches, total, nil
}

// UpdateBranch updates an existing branch
func (s *DatabaseBranchService) UpdateBranch(id uint, req *models.BranchUpdateRequest, userID uint) (*models.Branch, error) {
	var branch models.Branch
	err := s.db.First(&branch, id).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, errors.New("branch not found")
		}
		return nil, fmt.Errorf("failed to get branch: %w", err)
	}

	// Update fields if provided
	if req.Name != nil {
		branch.Name = *req.Name
	}
	if req.Address != nil {
		branch.Address = *req.Address
	}
	if req.Phone != nil {
		branch.Phone = *req.Phone
	}
	if req.Email != nil {
		branch.Email = *req.Email
	}
	if req.BusinessHours != nil {
		branch.BusinessHours = *req.BusinessHours
	}
	if req.TaxRate != nil {
		if *req.TaxRate < 0 || *req.TaxRate > 1 {
			return nil, errors.New("tax rate must be between 0 and 1")
		}
		branch.TaxRate = *req.TaxRate
	}
	if req.Status != nil {
		branch.Status = *req.Status
	}

	if err := s.db.Save(&branch).Error; err != nil {
		return nil, fmt.Errorf("failed to update branch: %w", err)
	}

	return &branch, nil
}

// DeleteBranch soft deletes a branch by changing its status
func (s *DatabaseBranchService) DeleteBranch(id uint, userID uint) error {
	var branch models.Branch
	err := s.db.First(&branch, id).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return errors.New("branch not found")
		}
		return fmt.Errorf("failed to get branch: %w", err)
	}

	// Soft delete by changing status to deleted
	branch.Status = models.BranchStatusDeleted
	if err := s.db.Save(&branch).Error; err != nil {
		return fmt.Errorf("failed to delete branch: %w", err)
	}

	return nil
}