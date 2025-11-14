package models

import (
	"fmt"

	"gorm.io/gorm"
)

// Warehouse represents a physical storage location within a branch
type Warehouse struct {
	BaseModel
	Name      string `gorm:"size:200;not null" json:"name"`
	Code      string `gorm:"uniqueIndex:idx_branch_warehouse_code;size:50;not null" json:"code"`
	Address   string `gorm:"type:text" json:"address,omitempty"`
	IsActive  bool   `gorm:"default:true" json:"is_active"`

	// Foreign Keys
	BranchID uint `gorm:"not null" json:"branch_id"`

	// Relationships
	Branch        Branch          `gorm:"foreignKey:BranchID" json:"branch,omitempty"`
	InventoryItems []InventoryItem `gorm:"foreignKey:WarehouseID" json:"inventory_items,omitempty"`
	StockMovements []StockMovement `gorm:"foreignKey:WarehouseID" json:"stock_movements,omitempty"`
}

// TableName returns the table name for the Warehouse model
func (Warehouse) TableName() string {
	return "warehouses"
}

// BeforeCreate is a GORM hook that runs before creating a warehouse
func (w *Warehouse) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := w.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	// Validate business rules
	if err := w.Validate(); err != nil {
		return err
	}

	return nil
}

// BeforeUpdate is a GORM hook that runs before updating a warehouse
func (w *Warehouse) BeforeUpdate(tx *gorm.DB) error {
	// Call base model hook
	if err := w.BaseModel.BeforeUpdate(tx); err != nil {
		return err
	}

	// Validate business rules on update
	if err := w.Validate(); err != nil {
		return err
	}

	return nil
}

// Validate validates the warehouse data
func (w *Warehouse) Validate() error {
	if w.Name == "" {
		return fmt.Errorf("warehouse name is required")
	}

	if w.Code == "" {
		return fmt.Errorf("warehouse code is required")
	}

	if w.BranchID == 0 {
		return fmt.Errorf("branch assignment is required")
	}

	return nil
}

// IsActiveWarehouse checks if the warehouse is active
func (w *Warehouse) IsActiveWarehouse() bool {
	return w.IsActive
}

// Activate activates the warehouse
func (w *Warehouse) Activate(tx *gorm.DB) error {
	w.IsActive = true
	return tx.Save(w).Error
}

// Deactivate deactivates the warehouse
func (w *Warehouse) Deactivate(tx *gorm.DB) error {
	w.IsActive = false
	return tx.Save(w).Error
}