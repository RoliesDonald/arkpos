# Quick Start Guide: Branch Management & Isolated Stock

This guide provides step-by-step instructions for implementing and testing the Branch Management & Isolated Stock feature in the ARKPOS system.

## Prerequisites

### System Requirements
- **Go**: Version 1.23+ (Constitution Principle I)
- **PostgreSQL**: Version 16+ with Row Level Security support
- **GORM**: v2+ with PostgreSQL driver
- **Docker**: For containerized deployment
- **Git**: Version control management

### Knowledge Requirements
- **Go Programming**: Intermediate level with interface-based design
- **GORM**: ORM experience with relationship modeling
- **REST API**: Understanding of HTTP methods and status codes
- **RBAC**: Familiarity with role-based access control concepts
- **Database Design**: Understanding of foreign keys and constraints

## Quick Setup (5 Minutes)

### 1. Clone Repository
```bash
git clone <repository-url> arkpos
cd arkpos
git checkout 001-branch-management
```

### 2. Initialize Go Module
```bash
# Initialize Go module if not exists
go mod init github.com/example/arkpos

# Install required dependencies
go get -u gorm.io/gorm
go get -u gorm.io/driver/postgres
go get -u github.com/gin-gonic/gin
go get -u github.com/golang-jwt/jwt/v5
go get -u github.com/go-playground/validator/v10
go get -u github.com/google/uuid
go get -u github.com/shopspring/decimal
```

### 3. Environment Configuration
```bash
# Copy environment template
cp .env.example .env

# Edit .env with your settings
nano .env
```

**Required Environment Variables:**
```bash
# Database
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=your_secure_password
DB_NAME=arkpos

# JWT
JWT_SECRET=your_very_secure_jwt_secret_at_least_32_chars
JWT_ACCESS_TOKEN_EXPIRY=3600
JWT_REFRESH_TOKEN_EXPIRY=86400

# Server
SERVER_PORT=8080
GIN_MODE=release
```

## Implementation Steps

### Phase 1: Database Models

Create the GORM models following the constitutional requirements:

**Create `internal/models/branch.go`:**
```go
package models

import (
    "time"
    "gorm.io/gorm"
    "github.com/shopspring/decimal"
)

// BaseModel provides common fields for all models
type BaseModel struct {
    ID        uint           `gorm:"primaryKey" json:"id"`
    CreatedAt time.Time      `gorm:"autoCreateTime" json:"created_at"`
    UpdatedAt time.Time      `gorm:"autoUpdateTime" json:"updated_at"`
    DeletedAt gorm.DeletedAt `gorm:"index" json:"deleted_at,omitempty"`
}

// Branch represents a retail store location
type Branch struct {
    BaseModel
    Code          string         `gorm:"uniqueIndex;size:20;not null" json:"code"`
    Name          string         `gorm:"size:100;not null" json:"name"`
    Address       string         `gorm:"size:500" json:"address"`
    Phone         string         `gorm:"size:20" json:"phone"`
    Email         string         `gorm:"size:100" json:"email"`
    BusinessHours string         `gorm:"type:text" json:"business_hours"`
    TaxRate       decimal.Decimal `gorm:"type:decimal(5,4);default:0.0000" json:"tax_rate"`
    Status        string         `gorm:"size:20;default:'active';check:status IN ('active','inactive','suspended')" json:"status"`

    // Relationships
    Users         []User         `gorm:"foreignKey:BranchID;constraint:OnDelete:CASCADE" json:"users,omitempty"`
    Inventory     []InventoryItem `gorm:"foreignKey:BranchID;constraint:OnDelete:CASCADE" json:"inventory,omitempty"`
    Warehouses    []Warehouse    `gorm:"foreignKey:BranchID;constraint:OnDelete:CASCADE" json:"warehouses,omitempty"`
}

// TableName returns the table name
func (Branch) TableName() string {
    return "branches"
}
```

**Create `internal/models/user.go`:**
```go
package models

import (
    "time"
    "gorm.io/gorm"
)

// User represents a system user with RBAC
type User struct {
    BaseModel
    Username     string    `gorm:"uniqueIndex:idx_branch_username;size:50;not null" json:"username"`
    Email        string    `gorm:"uniqueIndex;size:100;not null" json:"email"`
    PasswordHash string    `gorm:"size:255;not null" json:"-"`
    FirstName    string    `gorm:"size:50" json:"first_name"`
    LastName     string    `gorm:"size:50" json:"last_name"`
    Phone        string    `gorm:"size:20" json:"phone"`
    IsActive     bool      `gorm:"default:true" json:"is_active"`
    LastLogin    *time.Time `json:"last_login"`

    // Foreign Keys
    BranchID     uint      `gorm:"not null;index" json:"branch_id"`
    RoleID       uint      `gorm:"not null" json:"role_id"`

    // Relationships
    Branch       Branch    `gorm:"foreignKey:BranchID;constraint:OnDelete:RESTRICT" json:"branch"`
    Role         Role      `gorm:"foreignKey:RoleID;constraint:OnDelete:RESTRICT" json:"role"`

    // Multi-branch access
    BranchAccess []Branch  `gorm:"many2many:user_branch_access;" json:"branch_access,omitempty"`
}

func (User) TableName() string {
    return "users"
}

// BeforeCreate ensures branch isolation
func (u *User) BeforeCreate(tx *gorm.DB) error {
    if branchID, ok := tx.Statement.Context.Value("branch_id").(uint); ok {
        u.BranchID = branchID
    }
    return nil
}
```

### Phase 2: Repository Layer

Create the repository interfaces following the Repository pattern:

**Create `internal/repositories/branch_repository.go`:**
```go
package repositories

import (
    "context"
    "errors"
    "fmt"

    "github.com/your-org/arkpos/internal/models"
    "gorm.io/gorm"
)

// BranchRepository interface defines branch data operations
type BranchRepository interface {
    Create(branch *models.Branch) error
    GetByID(ctx context.Context, id uint) (*models.Branch, error)
    GetByCode(ctx context.Context, code string) (*models.Branch, error)
    Update(ctx context.Context, branch *models.Branch) error
    Delete(ctx context.Context, id uint) error
    List(ctx context.Context, offset, limit int) ([]*models.Branch, error)
    GetActiveBranches(ctx context.Context) ([]*models.Branch, error)
    ExistsByCode(ctx context.Context, code string) (bool, error)
}

type gormBranchRepository struct {
    db *gorm.DB
}

func NewBranchRepository(db *gorm.DB) BranchRepository {
    return &gormBranchRepository{db: db}
}

// GORM scope for branch filtering
func WithBranch(branchID uint) func(db *gorm.DB) *gorm.DB {
    return func(db *gorm.DB) *gorm.DB {
        return db.Where("branch_id = ?", branchID)
    }
}

// Scope for multi-branch access
func WithBranchAccess(branchIDs []uint) func(db *gorm.DB) *gorm.DB {
    return func(db *gorm.DB) *gorm.DB {
        return db.Where("branch_id IN ?", branchIDs)
    }
}

// Scope for super admin (all branches)
func WithoutBranchFilter() func(db *gorm.DB) *gorm.DB {
    return func(db *gorm.DB) *gorm.DB {
        return db
    }
}

func (r *gormBranchRepository) Create(branch *models.Branch) error {
    if err := r.db.Create(branch).Error; err != nil {
        return fmt.Errorf("failed to create branch: %w", err)
    }
    return nil
}

func (r *gormBranchRepository) GetByID(ctx context.Context, id uint) (*models.Branch, error) {
    var branch models.Branch
    query := r.applyBranchFilter(ctx)

    if err := query.First(&branch, id).Error; err != nil {
        if errors.Is(err, gorm.ErrRecordNotFound) {
            return nil, ErrNotFound
        }
        return nil, fmt.Errorf("failed to get branch: %w", err)
    }
    return &branch, nil
}

// Helper method to apply branch filtering based on context
func (r *gormBranchRepository) applyBranchFilter(ctx context.Context) *gorm.DB {
    // Check if bypass is enabled (for super admin)
    if bypass, ok := ctx.Value("bypass_branch_filter").(bool); ok && bypass {
        return r.db
    }

    // Get branch ID from context
    if branchID, ok := ctx.Value("branch_id").(uint); ok {
        return r.db.Scopes(WithBranch(branchID))
    }

    // Get multiple branch IDs for multi-branch access
    if branchIDs, ok := ctx.Value("branch_ids").([]uint); ok {
        return r.db.Scopes(WithBranchAccess(branchIDs))
    }

    // Default: return empty result to prevent data leakage
    return r.db.Where("1 = 0")
}
```

### Phase 3: Service Layer

Create the service layer with business logic:

**Create `internal/services/branch_service.go`:**
```go
package services

import (
    "fmt"
    "github.com/go-playground/validator/v10"

    "github.com/your-org/arkpos/internal/models"
    "github.com/your-org/arkpos/internal/repositories"
)

// BranchService handles branch business logic
type BranchService interface {
    CreateBranch(ctx context.Context, req *CreateBranchRequest) (*BranchResponse, error)
    GetBranch(ctx context.Context, id uint) (*BranchResponse, error)
    UpdateBranch(ctx context.Context, id uint, req *UpdateBranchRequest) (*BranchResponse, error)
    DeleteBranch(ctx context.Context, id uint) error
    ListBranches(ctx context.Context, req *ListBranchesRequest) (*PaginatedBranchResponse, error)
    ActivateBranch(ctx context.Context, id uint) error
    DeactivateBranch(ctx context.Context, id uint) error
}

type branchService struct {
    branchRepo   repositories.BranchRepository
    userRepo     repositories.UserRepository
    auditRepo    repositories.AuditRepository
    validator    *validator.Validate
}

func NewBranchService(
    branchRepo repositories.BranchRepository,
    userRepo repositories.UserRepository,
    auditRepo repositories.AuditRepository,
) BranchService {
    return &branchService{
        branchRepo: branchRepo,
        userRepo:   userRepo,
        auditRepo:  auditRepo,
        validator:  validator.New(),
    }
}

func (s *branchService) CreateBranch(ctx context.Context, req *CreateBranchRequest) (*BranchResponse, error) {
    // Validate request
    if err := s.validator.Struct(req); err != nil {
        return nil, fmt.Errorf("%w: %v", ErrInvalidInput, err)
    }

    // Check for duplicate code
    exists, err := s.branchRepo.ExistsByCode(ctx, req.Code)
    if err != nil {
        return nil, fmt.Errorf("failed to check existing branch: %w", err)
    }
    if exists {
        return nil, fmt.Errorf("%w: branch code %s already exists", ErrDuplicateResource, req.Code)
    }

    // Create branch
    branch := &models.Branch{
        Code:          req.Code,
        Name:          req.Name,
        Address:       req.Address,
        Phone:         req.Phone,
        Email:         req.Email,
        BusinessHours: req.BusinessHours,
        TaxRate:       req.TaxRate,
        Status:        "active",
    }

    if err := s.branchRepo.Create(branch); err != nil {
        return nil, fmt.Errorf("failed to create branch: %w", err)
    }

    // Log audit event
    if err := s.logAuditEvent(ctx, "CREATE_BRANCH", "BRANCH", branch.ID, fmt.Sprintf("Created branch %s", branch.Code), 0); err != nil {
        // Log error but don't fail the operation
        fmt.Printf("Failed to create audit log: %v", err)
    }

    return s.branchToResponse(branch), nil
}

func (s *branchService) branchToResponse(branch *models.Branch) *BranchResponse {
    return &BranchResponse{
        ID:            branch.ID,
        Code:          branch.Code,
        Name:          branch.Name,
        Address:       branch.Address,
        Phone:         branch.Phone,
        Email:         branch.Email,
        BusinessHours: branch.BusinessHours,
        TaxRate:       branch.TaxRate,
        Status:        branch.Status,
        CreatedAt:     branch.CreatedAt,
        UpdatedAt:     branch.UpdatedAt,
    }
}
```

### Phase 4: Authentication Service

Create JWT-based authentication with RBAC:

**Create `internal/services/auth_service.go`:**
```go
package services

import (
    "errors"
    "fmt"
    "time"

    "github.com/golang-jwt/jwt/v5"
    "github.com/your-org/arkpos/internal/models"
    "github.com/your-org/arkpos/internal/repositories"
)

// AuthService handles authentication and authorization
type AuthService interface {
    Login(ctx context.Context, req *LoginRequest) (*LoginResponse, error)
    ValidateToken(token string) (*TokenClaims, error)
    GetUserPermissions(ctx context.Context, userID uint) ([]string, error)
    CheckPermission(userID uint, resource, action string) bool
}

type authService struct {
    userRepo       repositories.UserRepository
    roleRepo       repositories.RoleRepository
    jwtService     JWTService
    passwordHasher PasswordHasher
}

// TokenClaims represents JWT token claims
type TokenClaims struct {
    UserID      uint     `json:"user_id"`
    Username    string   `json:"username"`
    RoleID      uint     `json:"role_id"`
    BranchID    uint     `json:"branch_id"`
    BranchIDs   []uint   `json:"branch_ids"`
    Permissions []string `json:"permissions"`
    TokenType   string   `json:"token_type"`
    jwt.RegisteredClaims
}

func (s *authService) Login(ctx context.Context, req *LoginRequest) (*LoginResponse, error) {
    // Validate input
    if err := s.validator.Struct(req); err != nil {
        return nil, fmt.Errorf("%w: %v", ErrInvalidInput, err)
    }

    // Find user by username or email
    user, err := s.userRepo.GetByUsername(ctx, req.Username)
    if err != nil {
        if errors.Is(err, repositories.ErrNotFound) {
            // Try email
            user, err = s.userRepo.GetByEmail(ctx, req.Username)
            if err != nil {
                return nil, fmt.Errorf("invalid credentials")
            }
        } else {
            return nil, fmt.Errorf("failed to get user: %w", err)
        }
    }

    // Check if user is active
    if !user.IsActive {
        return nil, fmt.Errorf("user account is inactive")
    }

    // Verify password
    if !s.passwordHasher.Verify(req.Password, user.PasswordHash) {
        return nil, fmt.Errorf("invalid credentials")
    }

    // Get user permissions
    permissions, err := s.getUserPermissions(ctx, user.ID)
    if err != nil {
        return nil, fmt.Errorf("failed to get user permissions: %w", err)
    }

    // Get accessible branches
    branchIDs := s.getUserBranchIDs(ctx, user)

    // Generate tokens
    accessToken, err := s.jwtService.GenerateAccessToken(&TokenClaims{
        UserID:      user.ID,
        Username:    user.Username,
        RoleID:      user.RoleID,
        BranchID:    user.BranchID,
        BranchIDs:   branchIDs,
        Permissions: permissions,
        TokenType:   "access",
    })

    if err != nil {
        return nil, fmt.Errorf("failed to generate access token: %w", err)
    }

    return &LoginResponse{
        User:         s.userToResponse(user),
        AccessToken:  accessToken,
        TokenType:    "Bearer",
        ExpiresIn:    3600,
    }, nil
}

func (s *authService) ValidateToken(token string) (*TokenClaims, error) {
    claims, err := s.jwtService.ValidateToken(token)
    if err != nil {
        return nil, fmt.Errorf("invalid token: %w", err)
    }

    if claims.TokenType != "access" {
        return nil, fmt.Errorf("invalid token type")
    }

    return claims, nil
}

func (s *authService) CheckPermission(userID uint, resource, action string) bool {
    permissions, err := s.getUserPermissions(context.Background(), userID)
    if err != nil {
        return false
    }

    requiredPermission := fmt.Sprintf("%s:%s", resource, action)
    for _, permission := range permissions {
        if permission == "*" || permission == requiredPermission {
            return true
        }
    }

    return false
}
```

### Phase 5: API Handlers

Create the HTTP handlers following the mandatory access verification pattern:

**Create `internal/handlers/branch_handler.go`:**
```go
package handlers

import (
    "net/http"
    "strconv"

    "github.com/gin-gonic/gin"

    "github.com/your-org/arkpos/internal/services"
)

// BranchHandler handles HTTP requests for branch operations
type BranchHandler struct {
    branchService services.BranchService
    authService   services.AuthService
}

func NewBranchHandler(branchService services.BranchService, authService services.AuthService) *BranchHandler {
    return &BranchHandler{
        branchService: branchService,
        authService:   authService,
    }
}

// CreateBranch godoc
// @Summary Create a new branch
// @Description Create a new branch with specified configuration. Super Admin only.
// @Tags Branch Management
// @Accept json
// @Produce json
// @Param branch body services.CreateBranchRequest true "Branch creation request"
// @Success 201 {object} services.BranchResponse
// @Failure 400 {object} Error
// @Failure 401 {object} Error
// @Failure 403 {object} Error
// @Failure 409 {object} Error
// @Router /branches [post]
func (h *BranchHandler) CreateBranch(c *gin.Context) {
    // 1. Extract and verify JWT token
    claims, err := h.authService.ValidateToken(getTokenFromHeader(c))
    if err != nil {
        c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
        return
    }

    // 2. Verify RBAC permission for specific action
    if !h.authService.CheckPermission(claims.UserID, "branches", "create") {
        c.JSON(http.StatusForbidden, gin.H{"error": "Insufficient permissions"})
        return
    }

    // 3. Process request with branch-filtered data
    var req services.CreateBranchRequest
    if err := c.ShouldBindJSON(&req); err != nil {
        c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid request body"})
        return
    }

    // Set created_by from claims
    req.CreatedBy = claims.UserID

    branch, err := h.branchService.CreateBranch(c.Request.Context(), &req)
    if err != nil {
        handleError(c, err)
        return
    }

    c.JSON(http.StatusCreated, gin.H{"data": branch})
}

// GetBranch godoc
// @Summary Get branch by ID
// @Description Retrieve a specific branch by ID. Users can only access branches they have permission for.
// @Tags Branch Management
// @Produce json
// @Param id path int true "Branch ID"
// @Success 200 {object} services.BranchResponse
// @Failure 401 {object} Error
// @Failure 403 {object} Error
// @Failure 404 {object} Error
// @Router /branches/{id} [get]
func (h *BranchHandler) GetBranch(c *gin.Context) {
    // 1. Extract and verify JWT token
    claims, err := h.authService.ValidateToken(getTokenFromHeader(c))
    if err != nil {
        c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
        return
    }

    // 2. Verify RBAC permission
    if !h.authService.CheckPermission(claims.UserID, "branches", "read") {
        c.JSON(http.StatusForbidden, gin.H{"error": "Insufficient permissions"})
        return
    }

    // 3. Get branch ID from URL
    id, err := strconv.ParseUint(c.Param("id"), 10, 64)
    if err != nil {
        c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid branch ID"})
        return
    }

    // 4. Process request with branch filtering
    branch, err := h.branchService.GetBranch(c.Request.Context(), id)
    if err != nil {
        handleError(c, err)
        return
    }

    c.JSON(http.StatusOK, gin.H{"data": branch})
}

// Helper function to extract token from header
func getTokenFromHeader(c *gin.Context) string {
    authHeader := c.GetHeader("Authorization")
    if authHeader == "" {
        return ""
    }
    return authHeader[len("Bearer "):]
}

// Helper function to handle errors consistently
func handleError(c *gin.Context, err error) {
    switch {
    case errors.Is(err, repositories.ErrNotFound):
        c.JSON(http.StatusNotFound, gin.H{"error": "Resource not found"})
    case errors.Is(err, repositories.ErrDuplicateResource):
        c.JSON(http.StatusConflict, gin.H{"error": "Resource already exists"})
    case errors.Is(err, services.ErrInvalidInput):
        c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid input"})
    case errors.Is(err, services.ErrInsufficientStock):
        c.JSON(http.StatusConflict, gin.H{"error": "Insufficient stock"})
    default:
        c.JSON(http.StatusInternalServerError, gin.H{"error": "Internal server error"})
    }
}
```

## Testing

### Unit Testing

**Create test files in `tests/unit/`:**
```bash
# Branch repository tests
go test ./tests/unit/repositories/branch_repository_test.go

# Service layer tests
go test ./tests/unit/services/branch_service_test.go

# Authentication tests
go test ./tests/unit/services/auth_service_test.go
```

### Integration Testing

**Create integration tests in `tests/integration/`:**
```bash
# API endpoint tests
go test ./tests/integration/handlers/branch_handler_test.go

# Database integration tests
go test ./tests/integration/repositories/branch_integration_test.go
```

### Branch Isolation Testing

**Example test for branch data isolation:**
```go
func TestBranchIsolation_Integration(t *testing.T) {
    // Setup test database
    db := setupTestDB(t)
    defer cleanupTestDB(t, db)

    // Create test branches
    branch1, _ := createTestBranch(db, "BRANCH1", "Branch 1")
    branch2, _ := createTestBranch(db, "BRANCH2", "Branch 2")

    // Create inventory items for each branch
    item1 := createTestInventoryItem(db, "ITEM001", branch1.ID)
    item2 := createTestInventoryItem(db, "ITEM002", branch2.ID)

    // Test branch isolation
    ctx1 := context.WithValue(context.Background(), "branch_id", branch1.ID)
    items1, _ := repo.ListByBranch(ctx1, 0, 10)

    assert.Len(t, items1, 1)
    assert.Equal(t, "ITEM001", items1[0].SKU)
}
```

## Deployment

### Docker Configuration

**Update `Dockerfile.backend`:**
```dockerfile
# Add this to the existing Dockerfile
# Copy application source code
COPY ./backend/ ./

# Build the application
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o main ./cmd/server

# Health check
HEALTHCHECK --interval=30s --timeout=3s \
  CMD curl -f http://localhost:8080/health || exit 1
```

### Environment Variables

Create `.env.production`:
```bash
NODE_ENV=production
DB_HOST=postgres
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=your_production_password
DB_NAME=arkpos_prod
JWT_SECRET=your_production_jwt_secret
SERVER_PORT=8080
GIN_MODE=release
```

## Success Criteria

### Functional Criteria ✅

- [ ] Branch CRUD operations work correctly
- [ ] Inventory items are automatically bound to branches
- [ ] Cross-branch data access is prevented for regular users
- [ ] Super Admin has cross-branch access
- [ ] RBAC permissions are enforced
- [ ] JWT authentication works correctly
- [ ] All API endpoints follow mandatory access verification pattern

### Technical Criteria ✅

- [ ] Go 1.23+ with GORM implementation
- [ ] Repository/Service/Controller layered architecture
- [ ] Database foreign key relationships work correctly
- [ ] Branch isolation is enforced at database level
- [ ] ACID transactions for all write operations
- [ ] API versioning and documentation
- [ ] Structured JSON logging with correlation IDs

### Performance Criteria ✅

- [ ] Sub-200ms response times for branch operations
- [ ] 1000+ concurrent users supported
- [ ] Database queries use proper indexing
- [ ] No N+1 query problems
- [ ] Connection pooling implemented

### Security Criteria ✅

- [ ] Every endpoint includes RBAC + Branch ID verification
- [ ] JWT tokens properly validated
- [ ] SQL injection prevention through GORM
- [ ] XSS protection in API responses
- [ ] Rate limiting for authentication endpoints
- [ ] Comprehensive audit logging

## Troubleshooting

### Common Issues

1. **Branch Isolation Not Working**
   - Check if context is properly passed through service calls
   - Verify branch filtering scopes are applied in repositories
   - Ensure middleware sets branch context correctly

2. **Database Migration Issues**
   - Run `go run cmd/migrate/main.go` to update schema
   - Check foreign key constraints
   - Verify GORM auto-migration configuration

3. **Authentication Failures**
   - Verify JWT secret matches between services
   - Check token expiration times
   - Ensure middleware is properly configured

4. **Performance Issues**
   - Check database query execution plans
   - Verify indexes are being used
   - Monitor connection pool usage

### Getting Help

- Check the Constitution document for requirements
- Review the research findings for best practices
- Examine the data model for relationship definitions
- Look at API specification for endpoint details

## Next Steps

1. **Run `/speckit.tasks`** to generate detailed implementation tasks
2. **Create task-specific implementation** following the repository/service pattern
3. **Implement comprehensive testing** with branch isolation verification
4. **Set up CI/CD pipeline** for automated testing and deployment
5. **Monitor performance** and optimize based on real-world usage

This quick start guide provides the foundation for implementing a secure, scalable, and maintainable multi-store POS system with complete branch isolation and RBAC compliance.