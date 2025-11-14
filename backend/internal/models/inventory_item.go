package models

import (
	"fmt"

	"gorm.io/gorm"
)

// StockMovementType represents the type of stock movement
type StockMovementType string

const (
	StockMovementIn       StockMovementType = "IN"
	StockMovementOut      StockMovementType = "OUT"
	StockMovementTransfer StockMovementType = "TRANSFER"
)

// InventoryItem represents a product/SKU with branch-specific stock and pricing
type InventoryItem struct {
	BaseModel
	SKU            string  `gorm:"uniqueIndex:idx_branch_sku;size:100;not null" json:"sku"`
	Name           string  `gorm:"size:200;not null" json:"name"`
	Description    string  `gorm:"type:text" json:"description,omitempty"`
	StockQuantity  int     `gorm:"default:0" json:"stock_quantity"`
	MinStockLevel  int     `gorm:"default:0" json:"min_stock_level"`
	MaxStockLevel  int     `gorm:"default:0" json:"max_stock_level"`
	UnitPrice      float64 `gorm:"type:decimal(10,2);default:0.00" json:"unit_price"`
	Cost           float64 `gorm:"type:decimal(10,2);default:0.00" json:"cost"`
	Barcode        string  `gorm:"size:100" json:"barcode,omitempty"`
	IsActive       bool    `gorm:"default:true" json:"is_active"`

	// Foreign Keys
	BranchID    uint `gorm:"not null" json:"branch_id"`
	WarehouseID uint `gorm:"not null" json:"warehouse_id"`
	CategoryID  *uint `json:"category_id,omitempty"`
	SupplierID  *uint `json:"supplier_id,omitempty"`

	// Relationships
	Branch         Branch         `gorm:"foreignKey:BranchID" json:"branch,omitempty"`
	Warehouse      Warehouse      `gorm:"foreignKey:WarehouseID" json:"warehouse,omitempty"`
	Category       *Category      `gorm:"foreignKey:CategoryID" json:"category,omitempty"`
	Supplier       *Supplier      `gorm:"foreignKey:SupplierID" json:"supplier,omitempty"`
	StockMovements []StockMovement `gorm:"foreignKey:ItemID" json:"stock_movements,omitempty"`
}

// TableName returns the table name for the InventoryItem model
func (InventoryItem) TableName() string {
	return "inventory_items"
}

// BeforeCreate is a GORM hook that runs before creating an inventory item
func (i *InventoryItem) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := i.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	// Validate business rules
	if err := i.Validate(); err != nil {
		return err
	}

	return nil
}

// BeforeUpdate is a GORM hook that runs before updating an inventory item
func (i *InventoryItem) BeforeUpdate(tx *gorm.DB) error {
	// Call base model hook
	if err := i.BaseModel.BeforeUpdate(tx); err != nil {
		return err
	}

	// Validate business rules on update
	if err := i.Validate(); err != nil {
		return err
	}

	return nil
}

// Validate validates the inventory item data
func (i *InventoryItem) Validate() error {
	if i.SKU == "" {
		return fmt.Errorf("SKU is required")
	}

	if i.Name == "" {
		return fmt.Errorf("item name is required")
	}

	if i.StockQuantity < 0 {
		return fmt.Errorf("stock quantity cannot be negative")
	}

	if i.MinStockLevel < 0 {
		return fmt.Errorf("minimum stock level cannot be negative")
	}

	if i.MaxStockLevel < 0 {
		return fmt.Errorf("maximum stock level cannot be negative")
	}

	if i.MinStockLevel > i.MaxStockLevel && i.MaxStockLevel > 0 {
		return fmt.Errorf("minimum stock level cannot exceed maximum stock level")
	}

	if i.UnitPrice < 0 {
		return fmt.Errorf("unit price cannot be negative")
	}

	if i.Cost < 0 {
		return fmt.Errorf("cost cannot be negative")
	}

	if i.BranchID == 0 {
		return fmt.Errorf("branch assignment is required")
	}

	if i.WarehouseID == 0 {
		return fmt.Errorf("warehouse assignment is required")
	}

	return nil
}

// IsLowStock checks if the item is at or below minimum stock level
func (i *InventoryItem) IsLowStock() bool {
	return i.StockQuantity <= i.MinStockLevel
}

// IsOverStock checks if the item exceeds maximum stock level
func (i *InventoryItem) IsOverStock() bool {
	return i.MaxStockLevel > 0 && i.StockQuantity >= i.MaxStockLevel
}

// CanFulfill checks if the item can fulfill a requested quantity
func (i *InventoryItem) CanFulfill(quantity int) bool {
	return i.IsActive && i.StockQuantity >= quantity
}

// UpdateStock updates the stock quantity
func (i *InventoryItem) UpdateStock(tx *gorm.DB, quantity int, movementType StockMovementType) error {
	switch movementType {
	case StockMovementIn:
		i.StockQuantity += quantity
	case StockMovementOut:
		if i.StockQuantity < quantity {
			return fmt.Errorf("insufficient stock: have %d, need %d", i.StockQuantity, quantity)
		}
		i.StockQuantity -= quantity
	case StockMovementTransfer:
		// Stock transfers are handled by updating two warehouses
		return fmt.Errorf("stock transfer should be handled by StockMovement service")
	default:
		return fmt.Errorf("invalid movement type: %s", movementType)
	}

	return tx.Save(i).Error
}

// Category represents product categorization for inventory organization
type Category struct {
	BaseModel
	Name        string `gorm:"size:100;not null" json:"name"`
	Description string `gorm:"type:text" json:"description,omitempty"`

	// Foreign Keys
	ParentID *uint `json:"parent_id,omitempty"`

	// Relationships
	Parent   *Category       `gorm:"foreignKey:ParentID" json:"parent,omitempty"`
	Children []Category      `gorm:"foreignKey:ParentID" json:"children,omitempty"`
	Items    []InventoryItem `gorm:"foreignKey:CategoryID" json:"items,omitempty"`
}

// TableName returns the table name for the Category model
func (Category) TableName() string {
	return "categories"
}

// Supplier represents supplier information for inventory procurement
type Supplier struct {
	BaseModel
	Name          string `gorm:"size:200;not null" json:"name"`
	ContactPerson string `gorm:"size:100" json:"contact_person,omitempty"`
	Phone         string `gorm:"size:50" json:"phone,omitempty"`
	Email         string `gorm:"size:100" json:"email,omitempty"`
	Address       string `gorm:"type:text" json:"address,omitempty"`
	IsActive      bool   `gorm:"default:true" json:"is_active"`

	// Relationships
	Items []InventoryItem `gorm:"foreignKey:SupplierID" json:"items,omitempty"`
}

// TableName returns the table name for the Supplier model
func (Supplier) TableName() string {
	return "suppliers"
}

// StockMovement represents all inventory movements (IN, OUT, TRANSFER) with branch isolation
type StockMovement struct {
	BaseModel
	Type          StockMovementType `gorm:"size:20;not null" json:"type"`
	Quantity      int               `gorm:"not null" json:"quantity"`
	ReferenceType string            `gorm:"size:50" json:"reference_type,omitempty"`
	ReferenceID   *uint             `json:"reference_id,omitempty"`
	UnitPrice     float64           `gorm:"type:decimal(10,2)" json:"unit_price"`
	TotalPrice    float64           `gorm:"type:decimal(12,2)" json:"total_price"`
	Notes         string            `gorm:"type:text" json:"notes,omitempty"`

	// Foreign Keys
	BranchID     uint `gorm:"not null" json:"branch_id"`
	ItemID       uint `gorm:"not null" json:"item_id"`
	WarehouseID  uint `gorm:"not null" json:"warehouse_id"`
	CreatedBy    uint `gorm:"not null" json:"created_by"`
	FromBranchID *uint `json:"from_branch_id,omitempty"` // For transfers
	ToBranchID   *uint `json:"to_branch_id,omitempty"`   // For transfers

	// Relationships
	Branch      Branch        `gorm:"foreignKey:BranchID" json:"branch,omitempty"`
	Item        InventoryItem `gorm:"foreignKey:ItemID" json:"item,omitempty"`
	Warehouse   Warehouse     `gorm:"foreignKey:WarehouseID" json:"warehouse,omitempty"`
	Creator     User          `gorm:"foreignKey:CreatedBy" json:"creator,omitempty"`
	FromBranch  *Branch       `gorm:"foreignKey:FromBranchID" json:"from_branch,omitempty"`
	ToBranch    *Branch       `gorm:"foreignKey:ToBranchID" json:"to_branch,omitempty"`
}

// TableName returns the table name for the StockMovement model
func (StockMovement) TableName() string {
	return "stock_movements"
}

// BeforeCreate is a GORM hook that runs before creating a stock movement
func (s *StockMovement) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := s.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	// Validate business rules
	if err := s.Validate(); err != nil {
		return err
	}

	// Calculate total price if not set
	if s.TotalPrice == 0 && s.UnitPrice > 0 {
		s.TotalPrice = float64(s.Quantity) * s.UnitPrice
	}

	return nil
}

// Validate validates the stock movement data
func (s *StockMovement) Validate() error {
	if s.Quantity == 0 {
		return fmt.Errorf("quantity cannot be zero")
	}

	if s.BranchID == 0 {
		return fmt.Errorf("branch assignment is required")
	}

	if s.ItemID == 0 {
		return fmt.Errorf("item assignment is required")
	}

	if s.WarehouseID == 0 {
		return fmt.Errorf("warehouse assignment is required")
	}

	if s.CreatedBy == 0 {
		return fmt.Errorf("creator assignment is required")
	}

	// Validate movement type
	validTypes := map[StockMovementType]bool{
		StockMovementIn:       true,
		StockMovementOut:      true,
		StockMovementTransfer: true,
	}

	if !validTypes[s.Type] {
		return fmt.Errorf("invalid movement type: %s", s.Type)
	}

	// For transfer movements, both source and destination branches are required
	if s.Type == StockMovementTransfer {
		if s.FromBranchID == nil || s.ToBranchID == nil {
			return fmt.Errorf("transfer movements require both source and destination branches")
		}
		if *s.FromBranchID == *s.ToBranchID {
			return fmt.Errorf("source and destination branches cannot be the same")
		}
	}

	return nil
}