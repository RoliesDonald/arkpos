# Data Model: Branch Management & Isolated Stock

## Entity Relationships

```
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│      Branch     │──────▶│      User       │──────▶│      Role       │
│                 │       │                 │       │                 │
│ - id (PK)       │       │ - id (PK)       │       │ - id (PK)       │
│ - code          │       │ - username      │       │ - name          │
│ - name          │       │ - email         │       │ - permissions  │
│ - address       │       │ - branch_id     │       │                 │
│ - phone         │       │ - role_id       │       └─────────────────┘
│ - email         │       │ - is_active     │               │
│ - business_hours│       │ - last_login    │               │
│ - tax_rate      │       └─────────────────┘               │
│ - status        │                       │               │
│ - created_at    │                       │               │
│ - updated_at    │                       │               │
│ - deleted_at    │                       │               │
└─────────────────┘                       │               │
        │                                 │               │
        │                                 │               │
        ▼                                 ▼               ▼
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│    Warehouse    │       │  InventoryItem  │       │ StockMovement   │
│                 │       │                 │       │                 │
│ - id (PK)       │       │ - id (PK)       │       │ - id (PK)       │
│ - name          │◀──────│ - branch_id     │◀──────│ - branch_id     │
│ - code          │       │ - warehouse_id  │       │ - item_id       │
│ - address       │       │ - sku           │       │ - warehouse_id  │
│ - is_active     │       │ - name          │       │ - type          │
│ - branch_id     │       │ - description   │       │ - quantity      │
│ - created_at    │       │ - stock_quantity│       │ - unit_price    │
│ - updated_at    │       │ - min_stock     │       │ - reference_id  │
│ - deleted_at    │       │ - max_stock     │       │ - created_by_id │
└─────────────────┘       │ - unit_price    │       │ - from_branch_id│
                          │ - cost          │       │ - to_branch_id  │
                          │ - barcode       │       │ - created_at    │
                          │ - is_active     │       │ - updated_at    │
                          │ - branch_id     │       │ - deleted_at    │
                          │ - warehouse_id  │       └─────────────────┘
                          │ - supplier_id   │
                          │ - created_at    │
                          │ - updated_at    │
                          │ - deleted_at    │
                          └─────────────────┘
```

## Core Entities

### Branch (Core Entity)

Represents a physical retail store location with complete operational settings.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `code` (string, unique): Branch code for business identification
- `name` (string, required): Human-readable branch name
- `address` (string, optional): Physical location address
- `phone` (string, optional): Contact phone number
- `email` (string, optional): Contact email address
- `business_hours` (text, optional): JSON-encoded business hours configuration
- `tax_rate` (decimal, required): Local tax rate for calculations
- `status` (enum, required): Operational status (active/inactive/suspended/deleted)
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Has Many: Users, InventoryItems, Warehouses, StockMovements, Transactions
- Belongs To: None (root entity)

**Validation Rules:**
- Code must be unique across all branches
- Tax rate must be between 0 and 1.0000
- Status must be one of predefined values
- Name is required and must be at least 3 characters

### User (Core Entity)

Represents system users with RBAC permissions and branch assignments.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `username` (string, unique): Login username
- `email` (string, unique): Contact email address
- `password_hash` (string, required): Hashed password
- `first_name` (string, optional): User's first name
- `last_name` (string, optional): User's last name
- `phone` (string, optional): Contact phone number
- `is_active` (boolean, default: true): Account status
- `last_login` (timestamp, optional): Last successful login time
- `branch_id` (uint, foreign key): Primary branch assignment
- `role_id` (uint, foreign key): User role for permissions
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Belongs To: Branch, Role
- Has Many: StockMovements (as creator)
- Many-to-Many: Branches (for multi-branch access)

**Validation Rules:**
- Username and email must be unique
- Email must be valid format
- Password hash must be present
- Branch and role assignments are required

### Role (Core Entity)

Defines user roles with associated permissions for RBAC system.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `name` (string, unique): Role name (Super Admin, Admin, etc.)
- `description` (string, optional): Role description
- `permissions` (text, required): JSON array of permission strings
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Has Many: Users
- Many-to-Many: Permissions

**Validation Rules:**
- Role name must be unique
- Permissions must be valid JSON array
- Predefined roles must have specific permission sets

### Warehouse (Core Entity)

Physical storage location within a branch for inventory management.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `name` (string, required): Warehouse name
- `code` (string, required): Warehouse code for identification
- `address` (string, optional): Physical address within branch
- `is_active` (boolean, default: true): Operational status
- `branch_id` (uint, foreign key): Branch assignment
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Belongs To: Branch
- Has Many: InventoryItems, StockMovements

**Validation Rules:**
- Code must be unique within branch
- Name is required
- Branch assignment is required

### InventoryItem (Core Entity)

Represents products/SKUs with branch-specific stock and pricing.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `sku` (string, required): Stock Keeping Unit
- `name` (string, required): Product name
- `description` (text, optional): Product description
- `category_id` (uint, optional): Product category
- `stock_quantity` (integer, default: 0): Current stock level
- `min_stock_level` (integer, default: 0): Reorder threshold
- `max_stock_level` (integer, default: 0): Maximum stock capacity
- `unit_price` (decimal, default: 0.00): Selling price
- `cost` (decimal, default: 0.00): Purchase cost
- `barcode` (string, optional): Product barcode
- `is_active` (boolean, default: true): Product availability status
- `branch_id` (uint, foreign key): Branch assignment (MANDATORY)
- `warehouse_id` (uint, foreign key): Warehouse location
- `supplier_id` (uint, optional): Primary supplier
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Belongs To: Branch, Warehouse, Category (optional), Supplier (optional)
- Has Many: StockMovements

**Validation Rules:**
- SKU must be unique within branch
- Stock quantity cannot be negative
- Unit price and cost must be non-negative
- Branch and warehouse assignments are required
- Min stock cannot exceed max stock

### StockMovement (Core Entity)

Records all inventory movements (IN, OUT, TRANSFER) with branch isolation.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `type` (enum, required): Movement type (IN/OUT/TRANSFER)
- `quantity` (integer, required): Movement quantity (never zero)
- `reference_type` (string, optional): Reference document type
- `reference_id` (uint, optional): Reference document ID
- `unit_price` (decimal): Unit price at time of movement
- `total_price` (decimal): Total value (quantity × unit_price)
- `notes` (text, optional): Movement notes
- `branch_id` (uint, foreign key): Branch where movement occurred (MANDATORY)
- `item_id` (uint, foreign key): Inventory item being moved
- `warehouse_id` (uint, foreign key): Source/destination warehouse
- `created_by_id` (uint, foreign key): User who created movement
- `from_branch_id` (uint, optional): Source branch for transfers
- `to_branch_id` (uint, optional): Destination branch for transfers
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Belongs To: Branch, InventoryItem, Warehouse, User (creator), FromBranch, ToBranch
- Has Many: None

**Validation Rules:**
- Quantity cannot be zero
- Movement type must be valid
- Branch, item, warehouse, and creator assignments are required
- Transfer movements require both from_branch_id and to_branch_id

## Supporting Entities

### Category (Supporting Entity)

Product categorization for inventory organization.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `name` (string, required): Category name
- `description` (text, optional): Category description
- `parent_id` (uint, optional): Parent category for hierarchical structure
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Belongs To: Parent Category (optional)
- Has Many: Child Categories, InventoryItems

### Supplier (Supporting Entity)

Supplier information for inventory procurement.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `name` (string, required): Supplier name
- `contact_person` (string, optional): Contact person name
- `phone` (string, optional): Contact phone number
- `email` (string, optional): Contact email address
- `address` (text, optional): Supplier address
- `is_active` (boolean, default: true): Supplier status
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Has Many: InventoryItems

### Permission (Supporting Entity)

Individual permissions for RBAC system.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `name` (string, unique): Permission name
- `description` (string, optional): Permission description
- `resource` (string, required): Resource being protected
- `action` (string, required): Action being controlled
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Many-to-Many: Roles

### AuditLog (Supporting Entity)

Comprehensive audit trail for all system operations.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `action` (string, required): Action performed
- `resource_type` (string, required): Type of resource affected
- `resource_id` (uint, required): ID of affected resource
- `description` (text, required): Human-readable description
- `old_data` (json, optional): Previous state data
- `new_data` (json, optional): New state data
- `created_by_id` (uint, foreign key): User who performed action
- `branch_id` (uint, foreign key): Branch where action occurred
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Belongs To: User, Branch

### UserRole (Join Entity)

Many-to-many relationship between users and roles.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `user_id` (uint, foreign key): User reference
- `role_id` (uint, foreign key): Role reference
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Belongs To: User, Role

### UserBranchAccess (Join Entity)

Many-to-many relationship between users and branches for multi-branch access.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `user_id` (uint, foreign key): User reference
- `branch_id` (uint, foreign key): Branch reference
- `granted_by_id` (uint, foreign key): User who granted access
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Belongs To: User, Branch, GrantedBy User

### RolePermission (Join Entity)

Many-to-many relationship between roles and permissions.

**Fields:**
- `id` (uint, primary key): Unique identifier
- `role_id` (uint, foreign key): Role reference
- `permission_id` (uint, foreign key): Permission reference
- `created_at`, `updated_at`, `deleted_at`: Timestamps

**Relationships:**
- Belongs To: Role, Permission

## State Transitions

### Branch Status Transitions

```
[Created] → [Active] → [Inactive] → [Suspended] → [Deleted]
    ↑           ↑          ↑            ↑
    └───────────┴──────────┴────────────┘
```

- **Created → Active**: Branch is configured and ready for operations
- **Active → Inactive**: Branch temporarily suspended (preserves data)
- **Inactive → Active**: Branch re-activated for operations
- **Active → Suspended**: Branch suspended due to violations or issues
- **Suspended → Active**: Branch restored after resolving issues
- **Any → Deleted**: Branch permanently removed (data archiving required)

### Inventory Stock State Transitions

```
[Normal Stock] → [Low Stock Alert] → [Reorder Required] → [Stock Replenished]
       ↑                ↑                    ↑
       └────────────────┴────────────────┘
```

- **Normal Stock**: Stock quantity > min_stock_level
- **Low Stock Alert**: Stock quantity ≤ min_stock_level
- **Reorder Required**: Automatic reorder request created
- **Stock Replenished**: Stock quantity updated back to normal

### User Account State Transitions

```
[Created] → [Active] → [Inactive] → [Deleted]
    ↑          ↑          ↑
    └──────────┴──────────┘
```

- **Created → Active**: User account activated
- **Active → Inactive**: User temporarily disabled
- **Inactive → Active**: User re-enabled
- **Any → Deleted**: User account permanently removed

## Validation Rules Summary

### Data Integrity Rules

1. **Branch Isolation**: All business data entities must have valid branch_id
2. **Referential Integrity**: Foreign keys must reference existing records
3. **Business Rules**:
   - Stock quantities cannot be negative
   - Transfer movements require source and destination branches
   - Users must have valid branch and role assignments
   - SKUs must be unique within branch

### Security Rules

1. **Access Control**: All data access must be filtered by user's branch permissions
2. **Audit Requirements**: All create/update/delete operations must be logged
3. **Authentication**: User authentication required for all operations
4. **Authorization**: RBAC permissions must be verified for each action

### Performance Rules

1. **Index Requirements**: Branch-prefixed indexes for all entity queries
2. **Query Optimization**: Avoid N+1 queries through proper preloading
3. **Transaction Boundaries**: Minimize transaction duration
4. **Connection Pooling**: Use connection pooling for database access

## Data Model Evolution

### Version 1.0 (Current)

- Core entities: Branch, User, Role, Warehouse, InventoryItem, StockMovement
- Basic RBAC system with role-based permissions
- Branch isolation enforced at all levels
- Audit logging for compliance

### Future Extensions

1. **Category Hierarchy**: Multi-level product categories
2. **Supplier Management**: Advanced supplier relationships
3. **Pricing Tiers**: Customer-specific pricing
4. **Inventory Tracking**: Serialized item tracking
5. **Reporting**: Advanced analytics and reporting
6. **Integration**: External system integration capabilities