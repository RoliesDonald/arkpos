package models

import (
	"gorm.io/gorm"
)

// PaymentStatus represents the status of a payment
type PaymentStatus string

const (
	PaymentStatusPending   PaymentStatus = "pending"
	PaymentStatusCompleted PaymentStatus = "completed"
	PaymentStatusFailed    PaymentStatus = "failed"
	PaymentStatusRefunded  PaymentStatus = "refunded"
)

// PaymentMethod represents the payment method
type PaymentMethod string

const (
	PaymentMethodCash         PaymentMethod = "cash"
	PaymentMethodCard         PaymentMethod = "card"
	PaymentMethodMobileMoney  PaymentMethod = "mobile_money"
	PaymentMethodBankTransfer PaymentMethod = "bank_transfer"
	PaymentMethodCheck        PaymentMethod = "check"
)

// Payment represents a payment for a transaction
type Payment struct {
	BaseModel
	TransactionID uint          `gorm:"index;not null" json:"transaction_id"`
	Amount        float64       `gorm:"type:decimal(10,2);not null" json:"amount"`
	Method        PaymentMethod `gorm:"size:20;not null" json:"method"`
	Status        PaymentStatus `gorm:"size:20;default:pending" json:"status"`
	Reference     string        `gorm:"size:100" json:"reference,omitempty"`
	Notes         string        `gorm:"type:text" json:"notes,omitempty"`

	// Relationships
	Transaction Transaction `gorm:"foreignKey:TransactionID" json:"transaction,omitempty"`
}

// TableName returns the table name for the Payment model
func (Payment) TableName() string {
	return "payments"
}

// BeforeCreate is a GORM hook that runs before creating a payment
func (p *Payment) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := p.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	// Set default status if not provided
	if p.Status == "" {
		p.Status = PaymentStatusPending
	}

	return nil
}

// IsCompleted checks if the payment is completed
func (p *Payment) IsCompleted() bool {
	return p.Status == PaymentStatusCompleted
}

// Complete marks the payment as completed
func (p *Payment) Complete() {
	p.Status = PaymentStatusCompleted
}

// Fail marks the payment as failed
func (p *Payment) Fail() {
	p.Status = PaymentStatusFailed
}