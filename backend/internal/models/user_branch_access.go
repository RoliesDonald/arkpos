package models

import (
	"gorm.io/gorm"
)

// UserBranchAccess represents the many-to-many relationship between users and branches
type UserBranchAccess struct {
	BaseModel
	UserID    uint `gorm:"index;not null" json:"user_id"`
	BranchID  uint `gorm:"index;not null" json:"branch_id"`
	IsActive  bool `gorm:"default:true" json:"is_active"`

	// Relationships
	User   User   `gorm:"foreignKey:UserID" json:"user,omitempty"`
	Branch Branch `gorm:"foreignKey:BranchID" json:"branch,omitempty"`
}

// TableName returns the table name for the UserBranchAccess model
func (UserBranchAccess) TableName() string {
	return "user_branch_access"
}

// BeforeCreate is a GORM hook that runs before creating user branch access
func (uba *UserBranchAccess) BeforeCreate(tx *gorm.DB) error {
	// Call base model hook
	if err := uba.BaseModel.BeforeCreate(tx); err != nil {
		return err
	}

	return nil
}