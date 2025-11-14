package models

import (
	"gorm.io/gorm"
)

// TransactionItem represents an item in a transaction
type TransactionItem struct {
	BaseModel
	TransactionID uint    `gorm:"index;not null" json:"transaction_id"`
	ProductID     uint    `gorm:"index;not null" json:"product_id"`
	Quantity      int     `gorm:"not null" json:"quantity"`
	UnitPrice     float64 `gorm:"type:decimal(10,2);not null" json:"unit_price"`
	TotalPrice    float64 `gorm:"type:decimal(10,2);not null" json:"total_price"`
	Discount      float64 `gorm:"type:decimal(10,2);default:0.00" json:"discount"`
	Notes         string  `gorm:"type:text" json:"notes,omitempty"`

	// Relationships
	Transaction Transaction `gorm:"foreignKey:TransactionID" json:"transaction,omitempty"`
	Product     Product     `gorm:"foreignKey:ProductID" json:"product,omitempty"`
}

// TableName returns the table name for the TransactionItem model
func (TransactionItem) TableName() string {
	return "transaction_items"
}

// BeforeCreate is a GORM hook that runs before creating a transaction item
func (ti *TransactionItem) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := ti.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	// Calculate total price if not set
	if ti.TotalPrice == 0 && ti.UnitPrice > 0 {
		ti.TotalPrice = float64(ti.Quantity) * ti.UnitPrice
	}

	return nil
}

// CalculateTotal calculates the total price
func (ti *TransactionItem) CalculateTotal() {
	ti.TotalPrice = float64(ti.Quantity) * ti.UnitPrice - ti.Discount
}