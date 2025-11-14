package config

import (
	"fmt"
	"os"
	"strconv"
	"time"

	"github.com/joho/godotenv"
)

// Config holds all application configuration
type Config struct {
	// Database configuration
	Database DatabaseConfig `json:"database"`

	// JWT configuration
	JWT JWTConfig `json:"jwt"`

	// Server configuration
	Server ServerConfig `json:"server"`

	// Logging configuration
	Logging LoggingConfig `json:"logging"`

	// Security configuration
	Security SecurityConfig `json:"security"`

	// Application configuration
	App AppConfig `json:"app"`
}

// DatabaseConfig holds database-specific configuration
type DatabaseConfig struct {
	Host            string        `json:"host"`
	Port            int           `json:"port"`
	User            string        `json:"user"`
	Password        string        `json:"password"`
	DBName          string        `json:"db_name"`
	SSLMode         string        `json:"ssl_mode"`
	Timezone        string        `json:"timezone"`
	MaxConnections  int           `json:"max_connections"`
	MaxIdleConns    int           `json:"max_idle_connections"`
	ConnMaxLifetime time.Duration `json:"conn_max_lifetime"`
}

// JWTConfig holds JWT-specific configuration
type JWTConfig struct {
	Secret                string        `json:"secret"`
	AccessTokenExpiresIn  time.Duration `json:"access_token_expires_in"`
	RefreshTokenExpiresIn time.Duration `json:"refresh_token_expires_in"`
}

// ServerConfig holds server-specific configuration
type ServerConfig struct {
	Host string `json:"host"`
	Port int    `json:"port"`
	Mode string `json:"mode"`
}

// LoggingConfig holds logging-specific configuration
type LoggingConfig struct {
	Level  string `json:"level"`
	Format string `json:"format"`
}

// SecurityConfig holds security-specific configuration
type SecurityConfig struct {
	BCryptCost         int      `json:"bcrypt_cost"`
	CORSAllowedOrigins []string `json:"cors_allowed_origins"`
	CORSAllowedMethods []string `json:"cors_allowed_methods"`
	CORSAllowedHeaders []string `json:"cors_allowed_headers"`
}

// AppConfig holds application-specific configuration
type AppConfig struct {
	Name    string `json:"name"`
	Version string `json:"version"`
}

// LoadConfig loads configuration from environment variables
func LoadConfig() (*Config, error) {
	// Load .env file if it exists
	if err := godotenv.Load(); err != nil {
		// .env file not found is not an error in production
		fmt.Println("Warning: .env file not found")
	}

	config := &Config{
		Database: DatabaseConfig{
			Host:            getEnv("DB_HOST", "localhost"),
			Port:            getEnvInt("DB_PORT", 5432),
			User:            getEnv("DB_USER", "arkpos"),
			Password:        getEnv("DB_PASSWORD", ""),
			DBName:          getEnv("DB_NAME", "arkpos_db"),
			SSLMode:         getEnv("DB_SSLMODE", "disable"),
			Timezone:        getEnv("DB_TIMEZONE", "UTC"),
			MaxConnections:  getEnvInt("MAX_CONNECTIONS", 25),
			MaxIdleConns:    getEnvInt("MAX_IDLE_CONNECTIONS", 5),
			ConnMaxLifetime: getEnvDuration("CONNECTION_MAX_LIFETIME", 300*time.Second),
		},
		JWT: JWTConfig{
			Secret:                getEnv("JWT_SECRET", "your_super_secret_jwt_key_change_in_production"),
			AccessTokenExpiresIn:  getEnvDuration("JWT_ACCESS_TOKEN_EXPIRES", 15*time.Minute),
			RefreshTokenExpiresIn: getEnvDuration("JWT_REFRESH_TOKEN_EXPIRES", 168*time.Hour),
		},
		Server: ServerConfig{
			Host: getEnv("SERVER_HOST", "0.0.0.0"),
			Port: getEnvInt("SERVER_PORT", 8080),
			Mode: getEnv("GIN_MODE", "debug"),
		},
		Logging: LoggingConfig{
			Level:  getEnv("LOG_LEVEL", "info"),
			Format: getEnv("LOG_FORMAT", "json"),
		},
		Security: SecurityConfig{
			BCryptCost:         getEnvInt("BCRYPT_COST", 12),
			CORSAllowedOrigins: getEnvSlice("CORS_ALLOWED_ORIGINS", []string{"http://localhost:3000"}),
			CORSAllowedMethods: getEnvSlice("CORS_ALLOWED_METHODS", []string{"GET", "POST", "PUT", "DELETE", "OPTIONS"}),
			CORSAllowedHeaders: getEnvSlice("CORS_ALLOWED_HEADERS", []string{"*"}),
		},
		App: AppConfig{
			Name:    getEnv("APP_NAME", "ARKPOS Backend"),
			Version: getEnv("APP_VERSION", "1.0.0"),
		},
	}

	// Validate critical configuration
	if err := config.Validate(); err != nil {
		return nil, fmt.Errorf("invalid configuration: %w", err)
	}

	return config, nil
}

// Validate validates the configuration
func (c *Config) Validate() error {
	if c.Database.Password == "" {
		return fmt.Errorf("database password is required")
	}

	if c.JWT.Secret == "" || c.JWT.Secret == "your_super_secret_jwt_key_change_in_production" {
		if c.Server.Mode == "release" {
			return fmt.Errorf("JWT secret must be set in production")
		}
	}

	if c.Database.Port <= 0 || c.Database.Port > 65535 {
		return fmt.Errorf("invalid database port: %d", c.Database.Port)
	}

	if c.Server.Port <= 0 || c.Server.Port > 65535 {
		return fmt.Errorf("invalid server port: %d", c.Server.Port)
	}

	return nil
}

// GetDSN returns the database connection string
func (c *Config) GetDSN() string {
	return fmt.Sprintf("host=%s port=%d user=%s password=%s dbname=%s sslmode=%s TimeZone=%s",
		c.Database.Host,
		c.Database.Port,
		c.Database.User,
		c.Database.Password,
		c.Database.DBName,
		c.Database.SSLMode,
		c.Database.Timezone,
	)
}

// GetServerAddress returns the server address
func (c *Config) GetServerAddress() string {
	return fmt.Sprintf("%s:%d", c.Server.Host, c.Server.Port)
}

// Helper functions

func getEnv(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}

func getEnvInt(key string, defaultValue int) int {
	if value := os.Getenv(key); value != "" {
		if intValue, err := strconv.Atoi(value); err == nil {
			return intValue
		}
	}
	return defaultValue
}

func getEnvDuration(key string, defaultValue time.Duration) time.Duration {
	if value := os.Getenv(key); value != "" {
		if duration, err := time.ParseDuration(value); err == nil {
			return duration
		}
	}
	return defaultValue
}

func getEnvSlice(key string, defaultValue []string) []string {
	if value := os.Getenv(key); value != "" {
		// Simple comma-separated parsing
		return []string{value} // For now, return as single value
	}
	return defaultValue
}