package models

import (
	"gorm.io/gorm"
)

// TransactionStatus represents the status of a transaction
type TransactionStatus string

const (
	TransactionStatusPending   TransactionStatus = "pending"
	TransactionStatusCompleted TransactionStatus = "completed"
	TransactionStatusCancelled TransactionStatus = "cancelled"
	TransactionStatusRefunded  TransactionStatus = "refunded"
)

// TransactionType represents the type of transaction
type TransactionType string

const (
	TransactionTypeSale    TransactionType = "sale"
	TransactionTypeReturn  TransactionType = "return"
	TransactionTypeRefund  TransactionType = "refund"
	TransactionTypeExchange TransactionType = "exchange"
)

// Transaction represents a sales transaction
type Transaction struct {
	BaseModel
	BranchID        uint              `gorm:"index;not null" json:"branch_id"`
	CashierID       uint              `gorm:"index;not null" json:"cashier_id"`
	CustomerName    string            `gorm:"size:200" json:"customer_name,omitempty"`
	CustomerEmail   string            `gorm:"size:100" json:"customer_email,omitempty"`
	CustomerPhone   string            `gorm:"size:50" json:"customer_phone,omitempty"`
	Type            TransactionType   `gorm:"size:20;default:sale" json:"type"`
	Status          TransactionStatus `gorm:"size:20;default:pending" json:"status"`
	Subtotal        float64           `gorm:"type:decimal(10,2);default:0.00" json:"subtotal"`
	TaxAmount       float64           `gorm:"type:decimal(10,2);default:0.00" json:"tax_amount"`
	DiscountAmount  float64           `gorm:"type:decimal(10,2);default:0.00" json:"discount_amount"`
	TotalAmount     float64           `gorm:"type:decimal(10,2);default:0.00" json:"total_amount"`
	PaidAmount      float64           `gorm:"type:decimal(10,2);default:0.00" json:"paid_amount"`
	ChangeAmount    float64           `gorm:"type:decimal(10,2);default:0.00" json:"change_amount"`
	Notes           string            `gorm:"type:text" json:"notes,omitempty"`

	// Relationships
	Branch      Branch          `gorm:"foreignKey:BranchID" json:"branch,omitempty"`
	Cashier     User            `gorm:"foreignKey:CashierID" json:"cashier,omitempty"`
	Items       []TransactionItem `gorm:"foreignKey:TransactionID" json:"items,omitempty"`
	Payments    []Payment       `gorm:"foreignKey:TransactionID" json:"payments,omitempty"`
}

// TableName returns the table name for the Transaction model
func (Transaction) TableName() string {
	return "transactions"
}

// BeforeCreate is a GORM hook that runs before creating a transaction
func (t *Transaction) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := t.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	// Set default status if not provided
	if t.Status == "" {
		t.Status = TransactionStatusPending
	}

	// Set default type if not provided
	if t.Type == "" {
		t.Type = TransactionTypeSale
	}

	return nil
}

// CalculateTotals calculates subtotal, tax, and total amounts
func (t *Transaction) CalculateTotals() {
	// Calculate subtotal from items
	t.Subtotal = 0
	for _, item := range t.Items {
		t.Subtotal += item.TotalPrice
	}

	// Calculate tax (assuming tax rate from branch)
	t.TaxAmount = t.Subtotal * 0.08 // 8% tax rate

	// Calculate total
	t.TotalAmount = t.Subtotal + t.TaxAmount - t.DiscountAmount
}

// IsCompleted checks if the transaction is completed
func (t *Transaction) IsCompleted() bool {
	return t.Status == TransactionStatusCompleted
}

// CanBeCancelled checks if the transaction can be cancelled
func (t *Transaction) CanBeCancelled() bool {
	return t.Status == TransactionStatusPending
}

// Complete marks the transaction as completed
func (t *Transaction) Complete() {
	t.Status = TransactionStatusCompleted
}

// Cancel marks the transaction as cancelled
func (t *Transaction) Cancel() {
	t.Status = TransactionStatusCancelled
}