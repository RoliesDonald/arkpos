package models

import (
	"gorm.io/gorm"
)

// ProductStatus represents the status of a product
type ProductStatus string

const (
	ProductStatusActive    ProductStatus = "active"
	ProductStatusInactive  ProductStatus = "inactive"
	ProductStatusDiscontinued ProductStatus = "discontinued"
)

// Product represents a product in the inventory
type Product struct {
	BaseModel
	Name         string       `gorm:"size:200;not null" json:"name"`
	Description  string       `gorm:"type:text" json:"description,omitempty"`
	SKU          string       `gorm:"uniqueIndex;size:100;not null" json:"sku"`
	Barcode      string       `gorm:"size:100" json:"barcode,omitempty"`
	Price        float64      `gorm:"type:decimal(10,2);not null" json:"price"`
	Cost         float64      `gorm:"type:decimal(10,2);default:0.00" json:"cost"`
	Status       ProductStatus `gorm:"size:20;default:active" json:"status"`
	CategoryID   *uint        `gorm:"index" json:"category_id,omitempty"`
	BrandID      *uint        `gorm:"index" json:"brand_id,omitempty"`
	TaxRate      float64      `gorm:"type:decimal(5,4);default:0.0000" json:"tax_rate"`
	MinStock     int          `gorm:"default:0" json:"min_stock"`
	MaxStock     int          `gorm:"default:0" json:"max_stock"`
	Weight       float64      `gorm:"type:decimal(8,3);default:0.000" json:"weight"`
	Dimensions   string       `gorm:"size:100" json:"dimensions,omitempty"`
	Notes        string       `gorm:"type:text" json:"notes,omitempty"`
	ImageURL     string       `gorm:"size:500" json:"image_url,omitempty"`

	// Relationships - simplified for minimal backend
	Category     *ProductCategory  `gorm:"foreignKey:CategoryID" json:"category,omitempty"`
	Brand        *Brand           `gorm:"foreignKey:BrandID" json:"brand,omitempty"`

	// REMOVED: Complex relationships for minimal backend
	// These were causing foreign key issues with GORM migration
	// TransactionItems []TransactionItem `gorm:"foreignKey:ProductID" json:"transaction_items,omitempty"`
	// InventoryItems []InventoryItem `gorm:"foreignKey:ProductID" json:"inventory_items,omitempty"`
}

// TableName returns the table name for the Product model
func (Product) TableName() string {
	return "products"
}

// BeforeCreate is a GORM hook that runs before creating a product
func (p *Product) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := p.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	// Set default status if not provided
	if p.Status == "" {
		p.Status = ProductStatusActive
	}

	return nil
}

// IsActive checks if the product is active
func (p *Product) IsActive() bool {
	return p.Status == ProductStatusActive
}

// ProductCategory represents a product category
type ProductCategory struct {
	BaseModel
	Name        string         `gorm:"size:100;not null" json:"name"`
	Description string         `gorm:"type:text" json:"description,omitempty"`
	ParentID    *uint          `gorm:"index" json:"parent_id,omitempty"`
	Products    []Product      `gorm:"foreignKey:CategoryID" json:"products,omitempty"`
	Children    []ProductCategory `gorm:"foreignKey:ParentID" json:"children,omitempty"`
}

// TableName returns the table name for the ProductCategory model
func (ProductCategory) TableName() string {
	return "product_categories"
}

// Brand represents a product brand
type Brand struct {
	BaseModel
	Name        string    `gorm:"size:100;not null" json:"name"`
	Description string    `gorm:"type:text" json:"description,omitempty"`
	Website     string    `gorm:"size:200" json:"website,omitempty"`
	LogoURL     string    `gorm:"size:500" json:"logo_url,omitempty"`
	Products    []Product `gorm:"foreignKey:BrandID" json:"products,omitempty"`
}

// TableName returns the table name for the Brand model
func (Brand) TableName() string {
	return "brands"
}