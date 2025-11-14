package models

import (
	"fmt"

	"gorm.io/gorm"
)

// BranchStatus represents the operational status of a branch
type BranchStatus string

const (
	BranchStatusActive    BranchStatus = "active"
	BranchStatusInactive  BranchStatus = "inactive"
	BranchStatusSuspended BranchStatus = "suspended"
	BranchStatusDeleted   BranchStatus = "deleted"
)

// Branch represents a physical retail store location
type Branch struct {
	BaseModel
	Code          string      `gorm:"uniqueIndex;size:50;not null" json:"code"`
	Name          string      `gorm:"size:200;not null" json:"name"`
	Address       string      `gorm:"type:text" json:"address,omitempty"`
	Phone         string      `gorm:"size:50" json:"phone,omitempty"`
	Email         string      `gorm:"size:100" json:"email,omitempty"`
	BusinessHours string      `gorm:"type:text" json:"business_hours,omitempty"`
	TaxRate       float64     `gorm:"type:decimal(5,4);default:0.0000" json:"tax_rate"`
	Status        BranchStatus `gorm:"size:20;default:active" json:"status"`

	// Relationships - simplified for minimal backend
	// Users         []User         `gorm:"foreignKey:BranchID" json:"users,omitempty"`
	// Warehouses    []Warehouse    `gorm:"foreignKey:BranchID" json:"warehouses,omitempty"`
	// InventoryItems []InventoryItem `gorm:"foreignKey:BranchID" json:"inventory_items,omitempty"`
	// StockMovements []StockMovement `gorm:"foreignKey:BranchID" json:"stock_movements,omitempty"`
	// CreatedByUser *User        `gorm:"foreignKey:CreatedByUserID" json:"created_by_user,omitempty"`
}

// TableName returns the table name for the Branch model
func (Branch) TableName() string {
	return "branches"
}

// BeforeCreate is a GORM hook that runs before creating a branch
func (b *Branch) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := b.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	// Set default status if not provided
	if b.Status == "" {
		b.Status = BranchStatusActive
	}

	// Validate business rules
	if err := b.Validate(); err != nil {
		return err
	}

	return nil
}

// BeforeUpdate is a GORM hook that runs before updating a branch
func (b *Branch) BeforeUpdate(tx *gorm.DB) error {
	// Call base model hook
	if err := b.BaseModel.BeforeUpdate(tx); err != nil {
		return err
	}

	// Validate business rules on update
	if err := b.Validate(); err != nil {
		return err
	}

	return nil
}

// Validate validates the branch data
func (b *Branch) Validate() error {
	if b.Name == "" {
		return fmt.Errorf("branch name is required")
	}

	if len(b.Name) < 3 {
		return fmt.Errorf("branch name must be at least 3 characters")
	}

	if b.Code == "" {
		return fmt.Errorf("branch code is required")
	}

	if b.TaxRate < 0 || b.TaxRate > 1.0000 {
		return fmt.Errorf("tax rate must be between 0 and 1.0000")
	}

	// Validate status
	validStatuses := map[BranchStatus]bool{
		BranchStatusActive:    true,
		BranchStatusInactive:  true,
		BranchStatusSuspended: true,
		BranchStatusDeleted:   true,
	}

	if !validStatuses[b.Status] {
		return fmt.Errorf("invalid branch status: %s", b.Status)
	}

	return nil
}

// IsActive checks if the branch is active
func (b *Branch) IsActive() bool {
	return b.Status == BranchStatusActive
}

// CanBeDeleted checks if the branch can be safely deleted
func (b *Branch) CanBeDeleted() bool {
	return b.Status == BranchStatusDeleted
}

// GetBusinessHours returns parsed business hours (placeholder implementation)
func (b *Branch) GetBusinessHours() map[string]interface{} {
	// TODO: Implement JSON parsing for business hours
	return make(map[string]interface{})
}

// SetBusinessHours sets business hours as JSON string
func (b *Branch) SetBusinessHours(hours map[string]interface{}) error {
	// TODO: Implement JSON marshaling for business hours
	b.BusinessHours = "{}" // Placeholder
	return nil
}

// SoftDelete performs a soft delete by setting status to deleted
func (b *Branch) SoftDelete(tx *gorm.DB) error {
	b.Status = BranchStatusDeleted
	return tx.Save(b).Error
}

// Activate activates the branch
func (b *Branch) Activate(tx *gorm.DB) error {
	b.Status = BranchStatusActive
	return tx.Save(b).Error
}

// Deactivate deactivates the branch
func (b *Branch) Deactivate(tx *gorm.DB) error {
	b.Status = BranchStatusInactive
	return tx.Save(b).Error
}

// Suspend suspends the branch
func (b *Branch) Suspend(tx *gorm.DB) error {
	b.Status = BranchStatusSuspended
	return tx.Save(b).Error
}

// BranchCreateRequest represents the request payload for creating a branch
type BranchCreateRequest struct {
	Code          string      `json:"code" binding:"required"`
	Name          string      `json:"name" binding:"required,min=3"`
	Address       string      `json:"address,omitempty"`
	Phone         string      `json:"phone,omitempty"`
	Email         string      `json:"email,omitempty"`
	BusinessHours string      `json:"business_hours,omitempty"`
	TaxRate       float64     `json:"tax_rate" binding:"min=0,max=1"`
	Status        BranchStatus `json:"status,omitempty"`
}

// BranchUpdateRequest represents the request payload for updating a branch
type BranchUpdateRequest struct {
	Name          *string      `json:"name,omitempty" binding:"omitempty,min=3"`
	Address       *string      `json:"address,omitempty"`
	Phone         *string      `json:"phone,omitempty"`
	Email         *string      `json:"email,omitempty"`
	BusinessHours *string      `json:"business_hours,omitempty"`
	TaxRate       *float64     `json:"tax_rate,omitempty" binding:"omitempty,min=0,max=1"`
	Status        *BranchStatus `json:"status,omitempty"`
}

// BranchResponse represents the response payload for a branch
type BranchResponse struct {
	ID            uint      `json:"id"`
	Code          string    `json:"code"`
	Name          string    `json:"name"`
	Address       string    `json:"address,omitempty"`
	Phone         string    `json:"phone,omitempty"`
	Email         string    `json:"email,omitempty"`
	BusinessHours string    `json:"business_hours,omitempty"`
	TaxRate       float64   `json:"tax_rate"`
	Status        string    `json:"status"`
	CreatedAt     string    `json:"created_at"`
	UpdatedAt     string    `json:"updated_at"`
}

// ToResponse converts a Branch model to BranchResponse
func (b *Branch) ToResponse() BranchResponse {
	return BranchResponse{
		ID:            b.ID,
		Code:          b.Code,
		Name:          b.Name,
		Address:       b.Address,
		Phone:         b.Phone,
		Email:         b.Email,
		BusinessHours: b.BusinessHours,
		TaxRate:       b.TaxRate,
		Status:        string(b.Status),
		CreatedAt:     b.CreatedAt.Format("2006-01-02T15:04:05Z07:00"),
		UpdatedAt:     b.UpdatedAt.Format("2006-01-02T15:04:05Z07:00"),
	}
}