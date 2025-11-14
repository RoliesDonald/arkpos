# ARKPOS Backend

Multi-store POS backend with branch management and inventory isolation.

## Tech Stack

- **Language**: Go 1.23+
- **Framework**: Gin Web Framework
- **ORM**: GORM with PostgreSQL driver
- **Authentication**: JWT-based authentication
- **Database**: PostgreSQL 16+
- **Architecture**: Repository/Service/Handler layered architecture

## Features

### Branch Management
- ✅ Create, read, update, delete branches
- ✅ Super Admin permission verification
- ✅ Branch data isolation
- ✅ Comprehensive validation and error handling

### Security
- ✅ JWT authentication middleware
- ✅ Role-based access control (RBAC)
- ✅ Branch-level data isolation
- ✅ Permission-based endpoint protection

### Testing
- ✅ Test-Driven Development (TDD) approach
- ✅ Unit tests for all components
- ✅ Integration tests for API endpoints
- ✅ Security tests for authentication/authorization

## Getting Started

### Prerequisites

- Go 1.23+
- PostgreSQL 16+
- Docker (optional)

### Installation

1. Clone the repository
2. Copy `.env.example` to `.env` and configure your environment
3. Install dependencies:
   ```bash
   go mod download
   ```

4. Run the server:
   ```bash
   go run cmd/server/main.go
   ```

### Environment Variables

See `.env.example` for all available configuration options.

Key variables:
- `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`: Database connection
- `JWT_SECRET`: Secret key for JWT token signing
- `SERVER_PORT`: Server port (default: 8080)

## API Documentation

### Authentication

All API endpoints require JWT authentication. Include the token in the Authorization header:

```
Authorization: Bearer <your-jwt-token>
```

### Branch Endpoints

#### Create Branch
```http
POST /api/v1/branches
Content-Type: application/json
Authorization: Bearer <token>

{
  "code": "BR001",
  "name": "Main Branch",
  "address": "123 Main St",
  "phone": "555-0123",
  "email": "main@branch.com",
  "tax_rate": 0.0825
}
```

#### Get Branch
```http
GET /api/v1/branches/{id}
Authorization: Bearer <token>
```

#### List Branches
```http
GET /api/v1/branches?page=1&limit=10
Authorization: Bearer <token>
```

#### Update Branch
```http
PUT /api/v1/branches/{id}
Content-Type: application/json
Authorization: Bearer <token>

{
  "name": "Updated Branch Name",
  "address": "123 New Address"
}
```

#### Delete Branch
```http
DELETE /api/v1/branches/{id}
Authorization: Bearer <token>
```

## Permissions

The system uses role-based access control with the following permissions:

- `branch:create` - Create new branches (Super Admin only)
- `branch:read` - View branch information
- `branch:update` - Update branch information
- `branch:delete` - Delete branches
- `*` - All permissions (Super Admin only)

## Development

### Running Tests

```bash
# Run all tests
go test ./...

# Run unit tests
go test ./tests/unit/...

# Run with coverage
go test -cover ./...
```

### Project Structure

```
backend/
├── cmd/server/           # Main application entry point
├── internal/
│   ├── config/          # Configuration management
│   ├── handlers/        # HTTP handlers
│   ├── middleware/      # HTTP middleware
│   ├── models/          # Data models
│   ├── services/        # Business logic
│   └── utils/           # Utility functions
├── tests/
│   ├── unit/            # Unit tests
│   ├── integration/     # Integration tests
│   └── contract/        # Contract tests
├── pkg/                 # Public packages
├── go.mod               # Go module file
└── README.md            # This file
```

## Architecture

The backend follows a clean architecture pattern:

- **Handlers**: HTTP request/response handling
- **Services**: Business logic implementation
- **Models**: Data models and validation
- **Middleware**: Cross-cutting concerns (auth, logging, etc.)
- **Utils**: Shared utility functions

All endpoints follow the mandatory access verification pattern:
1. Extract and verify JWT token
2. Verify RBAC permission for specific action
3. Verify Branch ID access (if applicable)
4. Process request with proper authorization

## License

[Add your license information here]