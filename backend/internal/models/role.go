package models

import (
	"encoding/json"
)

// Role represents a user role with associated permissions for RBAC system
type Role struct {
	BaseModel
	Name        string `gorm:"uniqueIndex;size:100;not null" json:"name"`
	Description string `gorm:"type:text" json:"description,omitempty"`
	Permissions string `gorm:"type:text;not null" json:"permissions"` // JSON array of permission strings

	// Relationships
	Users []User `gorm:"foreignKey:RoleID" json:"users,omitempty"`
}

// TableName returns the table name for the Role model
func (Role) TableName() string {
	return "roles"
}

// GetPermissions returns the permissions as a string slice
func (r *Role) GetPermissions() ([]string, error) {
	var permissions []string
	if r.Permissions == "" {
		return permissions, nil
	}

	err := json.Unmarshal([]byte(r.Permissions), &permissions)
	return permissions, err
}

// SetPermissions sets the permissions from a string slice
func (r *Role) SetPermissions(permissions []string) error {
	if len(permissions) == 0 {
		r.Permissions = "[]"
		return nil
	}

	data, err := json.Marshal(permissions)
	if err != nil {
		return err
	}

	r.Permissions = string(data)
	return nil
}

// HasPermission checks if the role has a specific permission
func (r *Role) HasPermission(permission string) bool {
	permissions, err := r.GetPermissions()
	if err != nil {
		return false
	}

	for _, p := range permissions {
		if p == permission || p == "*" || (p == "branch:*" && permission == "branch:create") {
			return true
		}
	}

	return false
}

// Predefined roles
const (
	RoleSuperAdmin  = "super_admin"
	RoleAdmin       = "admin"
	RoleBranchAdmin = "branch_admin"
	RoleCashier     = "cashier"
)

// GetDefaultPermissions returns default permissions for predefined roles
func GetDefaultPermissions(roleName string) []string {
	switch roleName {
	case RoleSuperAdmin:
		return []string{"*"} // All permissions
	case RoleAdmin:
		return []string{
			"branch:*",
			"user:*",
			"inventory:*",
			"reports:*",
		}
	case RoleBranchAdmin:
		return []string{
			"branch:read",
			"branch:update",
			"user:read",
			"user:create",
			"user:update",
			"inventory:*",
			"reports:read",
		}
	case RoleCashier:
		return []string{
			"branch:read",
			"inventory:read",
			"inventory:create", // For stock movements
			"transaction:*",
		}
	default:
		return []string{}
	}
}