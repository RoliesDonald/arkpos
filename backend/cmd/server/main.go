package main

import (
	"fmt"
	"log"

	"arkpos-backend/internal/config"
	"arkpos-backend/internal/handlers"
	"arkpos-backend/internal/middleware"
	"arkpos-backend/internal/models"
	"arkpos-backend/internal/services"

	"github.com/gin-gonic/gin"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"
)

func main() {
	// Load configuration
	cfg, err := config.LoadConfig()
	if err != nil {
		log.Fatalf("Failed to load configuration: %v", err)
	}

	// Set Gin mode
	gin.SetMode(cfg.Server.Mode)

	// Initialize database
	db, err := initDatabase(cfg)
	if err != nil {
		log.Fatalf("Failed to initialize database: %v", err)
	}

	// Initialize services
	userService := services.NewUserService(db)
	branchService := services.NewBranchService(db) // Replace mock with real service

	// Initialize handlers
	authHandler := handlers.NewAuthHandler(userService)
	branchHandler := handlers.NewBranchHandler(branchService)

	// Create initial super admin user
	if err := userService.CreateInitialSuperAdmin(); err != nil {
		log.Printf("Warning: Failed to create initial super admin: %v", err)
	}

	// Setup router
	router := setupRouter(cfg, authHandler, branchHandler)

	// Start server
	log.Printf("Starting ARKPOS Backend server on %s", cfg.GetServerAddress())
	log.Printf("Database connected: %s", cfg.Database.DBName)
	log.Printf("Default super admin credentials: admin@arkpos.com / admin123")
	if err := router.Run(cfg.GetServerAddress()); err != nil {
		log.Fatalf("Failed to start server: %v", err)
	}
}

// initDatabase initializes the database connection and runs migrations
func initDatabase(cfg *config.Config) (*gorm.DB, error) {
	// Connect to database
	db, err := gorm.Open(postgres.Open(cfg.GetDSN()), &gorm.Config{})
	if err != nil {
		return nil, fmt.Errorf("failed to connect to database: %w", err)
	}

	// Disable foreign key constraints during migration
	if err := db.Exec("SET session_replication_role = replica").Error; err != nil {
		return nil, fmt.Errorf("failed to disable foreign key constraints: %w", err)
	}

	// Clean migration with proper dependency order
	// Migrate in dependency order to avoid foreign key issues
	migrationOrder := []interface{}{
		// 1. Models with no dependencies (base entities)
		&models.Role{},
		&models.Branch{},
		&models.ProductCategory{}, // For product organization
		&models.Brand{},           // For product branding

		// 2. Core models that depend on base entities
		&models.User{},
		&models.Product{},        // Core product catalog

		// REMOVED: Complex inventory models for minimal backend
		// These require more complex relationships and can be added later:
		// &models.Warehouse{},
		// &models.InventoryItem{},
		// &models.StockMovement{},
		// &models.Transaction{},
		// &models.TransactionItem{},
		// &models.Payment{},
	}

	// Migrate each model in order
	for _, model := range migrationOrder {
		if err := db.AutoMigrate(model); err != nil {
			return nil, fmt.Errorf("failed to migrate %T: %w", model, err)
		}
	}

	// Seed initial data
	if err := seedInitialData(db); err != nil {
		return nil, fmt.Errorf("failed to seed initial data: %w", err)
	}

	// Re-enable foreign key constraints after migration
	if err := db.Exec("SET session_replication_role = DEFAULT").Error; err != nil {
		return nil, fmt.Errorf("failed to re-enable foreign key constraints: %w", err)
	}

	return db, nil
}

// seedInitialData seeds the database with initial roles and data
func seedInitialData(db *gorm.DB) error {
	// Create roles
	roles := []models.Role{
		{
			Name:        models.RoleSuperAdmin,
			Description: "Super administrator with full system access",
		},
		{
			Name:        models.RoleAdmin,
			Description: "Administrator with branch and user management access",
		},
		{
			Name:        models.RoleBranchAdmin,
			Description: "Branch administrator with local branch management access",
		},
		{
			Name:        models.RoleCashier,
			Description: "Cashier with transaction and inventory access",
		},
	}

	for _, role := range roles {
		// Set default permissions for role
		permissions := models.GetDefaultPermissions(role.Name)
		if err := role.SetPermissions(permissions); err != nil {
			return fmt.Errorf("failed to set permissions for role %s: %w", role.Name, err)
		}

		// Create or update role
		var existingRole models.Role
		err := db.Where("name = ?", role.Name).First(&existingRole).Error
		if err == nil {
			// Update existing role
			existingRole.Description = role.Description
			existingRole.Permissions = role.Permissions
			if err := db.Save(&existingRole).Error; err != nil {
				return fmt.Errorf("failed to update role %s: %w", role.Name, err)
			}
		} else if err == gorm.ErrRecordNotFound {
			// Create new role
			if err := db.Create(&role).Error; err != nil {
				return fmt.Errorf("failed to create role %s: %w", role.Name, err)
			}
		} else {
			return fmt.Errorf("failed to check for existing role %s: %w", role.Name, err)
		}
	}

	return nil
}

func setupRouter(cfg *config.Config, authHandler *handlers.AuthHandler, branchHandler *handlers.BranchHandler) *gin.Engine {
	router := gin.New()

	// Add middleware
	router.Use(gin.Logger())
	router.Use(gin.Recovery())
	router.Use(middleware.CORSMiddleware())

	// Health check endpoint
	router.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{
			"status":  "ok",
			"service": "arkpos-backend",
			"version": cfg.App.Version,
		})
	})

	// API v1 routes
	v1 := router.Group("/api/v1")
	{
		// Public routes (no authentication required)
		auth := v1.Group("/auth")
		{
			auth.POST("/login", authHandler.Login)
			auth.POST("/refresh", authHandler.RefreshToken)
		}

		// Protected routes (authentication required)
		protected := v1.Group("")
		protected.Use(middleware.AuthMiddleware())
		{
			// Authentication routes
			authProtected := protected.Group("/auth")
			{
				authProtected.POST("/logout", authHandler.Logout)
				authProtected.GET("/me", authHandler.GetCurrentUser)
				authProtected.POST("/change-password", authHandler.ChangePassword)
				authProtected.POST("/forgot-password", authHandler.RequestPasswordReset)
				authProtected.POST("/reset-password", authHandler.ResetPassword)
			}

			// Branch routes (require branch:read permission)
			branches := protected.Group("/branches")
			branches.Use(middleware.RequirePermission("branch:read"))
			{
				branches.GET("", branchHandler.ListBranches)
				branches.GET("/:id", branchHandler.GetBranch)

				// Branch creation requires branch:create permission
				branches.POST("", middleware.RequirePermission("branch:create"), branchHandler.CreateBranch)

				// Branch update requires branch:update permission
				branches.PUT("/:id", middleware.RequirePermission("branch:update"), branchHandler.UpdateBranch)

				// Branch deletion requires branch:delete permission
				branches.DELETE("/:id", middleware.RequirePermission("branch:delete"), branchHandler.DeleteBranch)
			}
		}
	}

	return router
}