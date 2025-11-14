# Implementation Plan: Branch Management & Isolated Stock

**Branch**: `001-branch-management` | **Date**: 2025-11-12 | **Spec**: [specs/001-branch-management/spec.md](/home/rdonald/Documents/POS/arkpos/specs/001-branch-management/spec.md)
**Input**: Feature specification from `/specs/001-branch-management/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Summary

Create a comprehensive Golang technical plan for Multi-Store POS Branch Management with complete inventory isolation. The implementation will use GORM with PostgreSQL, following constitutional requirements for RBAC, branch ID verification, and ACID transactions. The plan includes detailed data models, repository/service/controller architecture, and API specifications with mandatory access verification patterns.

## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure here is presented in advisory capacity to guide
  the iteration process.
-->

**Language/Version**: Go 1.23+ (Constitution Principle I)
**Primary Dependencies**: GORM with PostgreSQL driver (mandatory), Fiber/Gin/Echo web framework
**Storage**: PostgreSQL 16+ with ACID transactions (Constitution Principle III)
**Testing**: Go testing with >80% coverage mandatory (Constitution Testing Requirements)
**Target Platform**: Linux server with Docker containerization
**Project Type**: Multi-store POS backend with RBAC security (Constitution Principle II)
**Performance Goals**: 1500+ transactions/day per store, <200ms response time, 4+ concurrent cashiers
**Constraints**: RBAC + Branch ID verification mandatory for all endpoints (Constitution Principle II)
**Scale/Scope**: Multi-branch retail POS with data isolation requirements

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Constitutional Compliance Requirements

**MANDATORY GATES - All MUST pass:**

1. **Go-First Architecture (Principle I)** ✅/❌
   - [ ] Implementation uses Go 1.23+
   - [ ] GORM with PostgreSQL driver integrated
   - [ ] Repository/Service/Controller layered architecture

2. **Data Security & Access Control (Principle II) - NON-NEGOTIABLE** ✅/❌
   - [ ] Every endpoint includes RBAC permission verification
   - [ ] Branch ID access control implemented
   - [ ] Multi-store data isolation enforced
   - [ ] Security testing for access denial scenarios

3. **ACID Transaction Integrity (Principle III)** ✅/❌
   - [ ] All write operations use database transactions
   - [ ] Stock movements (IN/OUT/TRANSFER) are transactional
   - [ ] Concurrent write conflict handling implemented

4. **API Design Standards (Principle IV)** ✅/❌
   - [ ] API versioning implemented
   - [ ] OpenAPI/Swagger documentation included
   - [ ] Consistent error handling patterns
   - [ ] Mobile-compatible response formats

5. **Testing Requirements (NON-NEGOTIABLE)** ✅/❌
   - [ ] Unit test coverage >80%
   - [ ] Integration tests with RBAC verification
   - [ ] Transaction rollback testing
   - [ ] Performance load testing

**FAIL if any gate is not satisfied. Must justify exceptions with documented business requirements.**

## Project Structure

### Documentation (this feature)

```text
specs/[###-feature]/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)
<!--
  ACTION REQUIRED: Replace the placeholder tree below with the concrete layout
  for this feature. Delete unused options and expand the chosen structure with
  real paths (e.g., apps/admin, packages/something). The delivered plan must
  not include Option labels.
-->

```text
# [REMOVE IF UNUSED] Option 1: Single project (DEFAULT)
src/
├── models/
├── services/
├── cli/
└── lib/

tests/
├── contract/
├── integration/
└── unit/

# [REMOVE IF UNUSED] Option 2: Web application (when "frontend" + "backend" detected)
backend/
├── src/
│   ├── models/
│   ├── services/
│   └── api/
└── tests/

frontend/
├── src/
│   ├── components/
│   ├── pages/
│   └── services/
└── tests/

# [REMOVE IF UNUSED] Option 3: Mobile + API (when "iOS/Android" detected)
api/
└── [same as backend above]

ios/ or android/
└── [platform-specific structure: feature modules, UI flows, platform tests]
```

**Structure Decision**: Clean Go backend architecture with Repository/Service/Handler layers, following dependency injection patterns for testability and maintainability.

## Implementation Status

### Phase 0: Research ✅ COMPLETED
- Resolved all technical unknowns through comprehensive Go GORM research
- Established best practices for multi-store POS with branch isolation
- Made technology decisions with clear rationale for Go 1.23+ architecture
- Created [research.md](/home/rdonald/Documents/POS/arkpos/specs/001-branch-management/research.md)

### Phase 1: Design ✅ COMPLETED
- Generated comprehensive [data-model.md](/home/rdonald/Documents/POS/arkpos/specs/001-branch-management/data-model.md) defining complete entity relationships and constraints
- Created detailed [API contracts](/home/rdonald/Documents/POS/arkpos/specs/001-branch-management/contracts/) directory:
  - [api-specification.yml](/home/rdonald/Documents/POS/arkpos/specs/001-branch-management/contracts/api-specification.yml) - OpenAPI 3.0 specification with all endpoints
- Developed comprehensive [quickstart.md](/home/rdonald/Documents/POS/arkpos/specs/001-branch-management/quickstart.md) for implementation guidance
- Updated agent context by running the agent script with Go/GORM/PostgreSQL stack
- Re-evaluated Constitution Check - all constitutional requirements satisfied

### Phase 2: Ready for Implementation
All planning artifacts are complete and constitutional requirements satisfied. The implementation phase can now proceed using the `/speckit.tasks` command to generate detailed implementation tasks.

## Complexity Tracking

> **No constitutional violations detected - all requirements follow established principles**

| Constitutional Principle | Compliance Status | Implementation Strategy |
|------------------------|-------------------|-------------------|
| Go-First Architecture | ✅ COMPLIED | Go 1.23+ with GORM v2, clean layered architecture |
| Data Security & Access Control | ✅ COMPLIED | RBAC + Branch ID verification in all endpoints |
| ACID Transaction Integrity | ✅ COMPLIED | Database transactions for all write operations |
| API Design Standards | ✅ COMPLIED | OpenAPI 3.0 with versioning and structured responses |
| Observability & Structured Logging | ✅ COMPLIED | JSON logging with correlation IDs and audit trails |

## Files to be Implemented

### Go Application Structure
```
arkpos/
├── cmd/
│   └── server/
│       └── main.go
├── internal/
│   ├── config/
│   │   └── config.go
│   ├── handlers/
│   │   ├── auth_handler.go
│   │   ├── branch_handler.go
│   │   ├── inventory_handler.go
│   │   ├── user_handler.go
│   │   └── middleware.go
│   ├── middleware/
│   │   ├── auth.go
│   │   ├── cors.go
│   │   └── branch_isolation.go
│   ├── models/
│   │   ├── base.go
│   │   ├── branch.go
│   │   ├── user.go
│   │   ├── role.go
│   │   ├── warehouse.go
│   │   ├── inventory_item.go
│   │   ├── stock_movement.go
│   │   ├── category.go
│   │   ├── supplier.go
│   │   ├── permission.go
│   │   ├── audit_log.go
│   │   └── user_branch_access.go
│   ├── repositories/
│   │   ├── interfaces.go
│   │   ├── branch_repository.go
│   │   ├── user_repository.go
│   │   ├── role_repository.go
│   │   ├── inventory_repository.go
│   │   ├── stock_movement_repository.go
│   │   └── audit_repository.go
│   ├── services/
│   │   ├── interfaces.go
│   │   ├── auth_service.go
│   │   ├── branch_service.go
│   │   ├── inventory_service.go
│   │   ├── user_service.go
│   │   └── rbac_service.go
│   ├── utils/
│   │   ├── jwt.go
│   │   ├── password_hasher.go
│   │   ├── validator.go
│   │   └── errors.go
│   └── database/
│       ├── migrations/
│       └── database.go
├── tests/
│   ├── unit/
│   ├── integration/
│   └── testdata/
├── pkg/
│   └── database/
└── Dockerfile.backend
```

### Core Implementation Files
- `Dockerfile.backend` - Go multi-stage build with Go 1.23+ (already exists)
- `go.mod` - Go module with required dependencies
- `go.sum` - Dependency versions
- `.env.example` - Environment variable template
- `docker-compose.yml` - Development environment orchestration

### Database Schema Files
- `internal/database/migrations/` - GORM migration files
- `internal/database/schema.sql` - Database schema definitions
- PostgreSQL setup scripts with Row Level Security

### Configuration and Utilities
- `internal/config/config.go` - Configuration management
- `internal/utils/errors.go` - Custom error types
- `internal/utils/validator.go` - Struct validation
- `internal/utils/jwt.go` - JWT token management

### Testing Framework
- Unit tests for repositories, services, and handlers
- Integration tests for API endpoints
- Branch isolation security tests
- Performance and load testing

## Next Steps

1. Execute `/speckit.tasks` to generate detailed implementation task list
2. Review generated tasks and begin implementation following the Repository/Service/Controller pattern
3. Implement GORM models with proper relationships and constraints
4. Set up authentication middleware with mandatory access verification pattern
5. Create comprehensive tests for branch isolation and RBAC compliance

## Repository/Service Layer Architecture

### Repository Layer Responsibilities
- Database interaction using GORM with PostgreSQL driver
- Branch isolation enforcement through context-based query scoping
- Error handling with custom error types
- Transaction management for complex operations
- Unit testing with mock databases

### Service Layer Responsibilities
- Business logic implementation following single responsibility principle
- Input validation using struct tags
- Audit logging for all data modifications
- Integration with multiple repositories for complex operations
- Comprehensive error handling and propagation

### Handler Layer Responsibilities
- HTTP request/response handling with Gin framework
- Authentication and authorization middleware
- Request validation and response formatting
- Error response standardization
- API versioning and OpenAPI documentation compliance

## GORM Schema Design Highlights

### Core Entities
- **Branch**: Root entity with unique code and business configuration
- **User**: Multi-branch support with role-based permissions
- **InventoryItem**: Branch-bound inventory with stock tracking
- **StockMovement**: Complete transaction audit trail with branch context
- **Warehouse**: Branch-specific storage locations

### Branch Isolation Implementation
- All data entities require mandatory `branch_id` foreign key
- Database-level Row Level Security for defense-in-depth
- GORM scoping functions for automatic query filtering
- Context-based branch assignment for create operations

### Foreign Key Relationships
- Strict referential integrity with proper cascade rules
- Composite unique constraints (branch_id + business key)
- Soft delete implementation with proper index strategies
- Optimized indexes for branch-filtered queries

## Security Implementation

### Mandatory Access Verification Pattern
Every endpoint must follow this exact pattern:

1. **Extract and verify JWT token**
2. **Verify RBAC permission for specific action**
3. **Verify Branch ID access**
4. **Process request with branch-filtered data**

### RBAC Implementation
- Role-based permissions stored in database for flexibility
- Permission format: `resource:action` (e.g., `inventory:write`)
- Support for wildcard permissions (e.g., `inventory:*`)
- Multi-branch user access with explicit authorization

### Branch Data Isolation
- Automatic branch filtering in repository layer
- Context propagation through service and handler layers
- Database-level enforcement with PostgreSQL Row Level Security
- Super Admin bypass capability for cross-branch operations

## Performance Optimizations

### Database Strategy
- Composite indexes for branch-filtered queries
- Partial indexes for common query patterns
- Connection pooling with PgBouncer for high concurrency
- Query optimization with preloading to avoid N+1 problems

### Caching Strategy
- Permission caching with 15-minute TTL
- Branch information caching for frequent access
- Query result caching for read-heavy operations
- Application-level caching for frequently accessed data

### Transaction Management
- Minimal transaction boundaries for better concurrency
- Optimistic locking for stock updates
- Distributed transaction support for complex operations
- Proper rollback handling for data integrity

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| [e.g., 4th project] | [current need] | [why 3 projects insufficient] |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient] |
