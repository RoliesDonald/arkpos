---

description: "Task list for Branch Management & Isolated Stock implementation"
---

# Tasks: Branch Management & Isolated Stock

**Input**: Design documents from `/specs/001-branch-management/`
**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: Per ARKPOS Constitution, tests are MANDATORY with >80% coverage required for all business logic. Include RBAC verification tests for every endpoint.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

**CONSTITUTION MANDATES**: All tasks MUST comply with ARKPOS Constitution principles:
- Principle I: Go 1.23+ with GORM required
- Principle II: RBAC + Branch ID verification MANDATORY for all endpoints
- Principle III: ACID transactions for all write operations
- Testing Requirements: >80% coverage, RBAC verification tests mandatory

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions (Per ARKPOS Constitution - Go-First)

- **Go Backend**: `backend/internal/` for business logic, `backend/cmd/` for main, `backend/pkg/` for shared packages
- **Tests**: `backend/tests/` with `unit/`, `integration/`, `contract/` subdirectories
- **Frontend**: `frontend/src/` (if applicable)
- **Docker**: `Dockerfile.backend`, `Dockerfile.frontend`, `docker-compose.yml`
- **Config**: `.env`, `config/` directory for configuration files
- Paths shown below assume Go project structure - Constitution Principle I requires Go implementation

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [ ] T001 Create Go project structure with backend/internal, backend/cmd, backend/pkg directories
- [ ] T002 Initialize Go module with required dependencies (GORM, Gin, JWT-go, Testify)
- [ ] T003 [P] Configure Go tooling (gofmt, golint, go vet) in Makefile
- [ ] T004 [P] Create Docker configuration files (Dockerfile.backend, docker-compose.yml)
- [ ] T005 Create environment configuration template (.env.example)
- [ ] T006 [P] Setup basic project README with development instructions

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [ ] T007 Setup GORM with PostgreSQL driver and database connection management
- [ ] T008 [P] Implement JWT authentication middleware in backend/internal/middleware/auth.go
- [ ] T009 [P] Implement RBAC authorization middleware in backend/internal/middleware/rbac.go
- [ ] T010 [P] Implement Branch ID verification middleware in backend/internal/middleware/branch_isolation.go
- [ ] T011 Create base GORM model with ID, timestamps, soft delete in backend/internal/models/base.go
- [ ] T012 Configure structured logging with correlation IDs in backend/internal/utils/logger.go
- [ ] T013 Setup error handling infrastructure in backend/internal/utils/errors.go
- [ ] T014 Configure environment variables and config management in backend/internal/config/config.go
- [ ] T015 Setup database migration framework with GORM AutoMigrate structure
- [ ] T016 Create API routing structure with versioning in backend/internal/router/router.go
- [ ] T017 [P] Create base repository interfaces in backend/internal/repositories/interfaces.go
- [ ] T018 [P] Create base service interfaces in backend/internal/services/interfaces.go

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Branch Creation and Management (Priority: P1) 🎯 MVP

**Goal**: Enable Super Admin to create, configure, and manage multiple branch stores

**Independent Test**: Complete branch lifecycle can be tested (creation → configuration → activation → deactivation → deletion) without inventory or transaction features

### Tests for User Story 1 (MANDATORY per ARKPOS Constitution) ⚠️

> **NOTE: Write these tests FIRST, ensure they FAIL before implementation**
> **CONSTITUTION REQUIREMENTS**: >80% coverage, RBAC verification tests MANDATORY

**Security Tests (MANDATORY):**
- [ ] T020 [P] [US1] RBAC authorization test - verify only Super Admin can create/manage branches in tests/integration/test_branch_rbac.go
- [ ] T021 [P] [US1] Branch ID access test - verify users cannot access unauthorized branch data in tests/integration/test_branch_isolation.go
- [ ] T022 [P] [US1] Cross-branch access denial test - verify proper branch isolation enforcement in tests/unit/test_branch_middleware.go

**Functional Tests:**
- [ ] T023 [P] [US1] Contract test for POST /api/v1/branches endpoint in tests/contract/test_branch_create.go
- [ ] T024 [P] [US1] Contract test for GET /api/v1/branches endpoint in tests/contract/test_branch_list.go
- [ ] T025 [P] [US1] Contract test for PUT /api/v1/branches/{id} endpoint in tests/contract/test_branch_update.go
- [ ] T026 [P] [US1] Integration test for complete branch lifecycle in tests/integration/test_branch_lifecycle.go
- [ ] T027 [P] [US1] Transaction rollback test - verify ACID compliance for branch operations in tests/unit/test_branch_transactions.go

### Implementation for User Story 1

**Infrastructure (Constitution Principle I - Go-First):**
- [ ] T030 [P] [US1] Create Branch model in backend/internal/models/branch.go
- [ ] T031 [P] [US1] Create Branch repository in backend/internal/repositories/branch_repository.go
- [ ] T032 [P] [US1] Create User model (basic for branch assignment) in backend/internal/models/user.go
- [ ] T033 [P] [US1] Create User repository in backend/internal/repositories/user_repository.go

**Security Implementation (Constitution Principle II - MANDATORY):**
- [ ] T034 [P] [US1] Apply RBAC middleware to all branch endpoints with branch:* permission checks
- [ ] T035 [P] [US1] Apply Branch ID verification middleware to ensure proper data isolation
- [ ] T036 [P] [US1] Implement mandatory access verification pattern for all branch operations

**Business Logic:**
- [ ] T040 [P] [US1] Create Branch service in backend/internal/services/branch_service.go
- [ ] T041 [P] [US1] Create User service for branch assignment in backend/internal/services/user_service.go
- [ ] T042 [P] [US1] Create Branch API handlers in backend/internal/handlers/branch_handler.go
- [ ] T043 [P] [US1] Add branch validation with business rules in backend/internal/utils/validator.go
- [ ] T044 [US1] Add structured logging for all branch operations with audit context
- [ ] T045 [US1] Add API versioning and OpenAPI documentation for branch endpoints
- [ ] T046 [US1] Register branch routes with proper authentication middleware

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - Inventory Isolation and Branch Binding (Priority: P1) 🎯

**Goal**: Ensure all inventory entities are automatically bound to specific branches with complete data isolation

**Independent Test**: Can be fully tested by creating inventory items and verifying proper branch binding with comprehensive access control testing

### Tests for User Story 2 (MANDATORY per ARKPOS Constitution) ⚠️

**Security Tests (MANDATORY):**
- [ ] T050 [P] [US2] RBAC authorization test - verify inventory access requires proper permissions in tests/integration/test_inventory_rbac.go
- [ ] T051 [P] [US2] Branch isolation test - verify inventory bound to correct branch in tests/unit/test_inventory_isolation.go
- [ ] T052 [P] [US2] Cross-branch inventory access denial test - verify data leakage prevention in tests/integration/test_inventory_cross_branch.go

**Functional Tests:**
- [ ] T053 [P] [US2] Contract test for POST /api/v1/inventory endpoint in tests/contract/test_inventory_create.go
- [ ] T054 [P] [US2] Contract test for GET /api/v1/inventory endpoint in tests/contract/test_inventory_list.go
- [ ] T055 [P] [US2] Integration test for inventory branch binding in tests/integration/test_inventory_branch_binding.go
- [ ] T056 [P] [US2] Transaction rollback test - verify ACID compliance for inventory operations in tests/unit/test_inventory_transactions.go

### Implementation for User Story 2

**Infrastructure:**
- [ ] T060 [P] [US2] Create InventoryItem model in backend/internal/models/inventory_item.go
- [ ] T061 [P] [US2] Create Warehouse model in backend/internal/models/warehouse.go
- [ ] T062 [P] [US2] Create Category model in backend/internal/models/category.go
- [ ] T063 [P] [US2] Create Supplier model in backend/internal/models/supplier.go
- [ ] T064 [P] [US2] Create StockMovement model in backend/internal/models/stock_movement.go
- [ ] T065 [P] [US2] Create Inventory repository in backend/internal/repositories/inventory_repository.go
- [ ] T066 [P] [US2] Create Warehouse repository in backend/internal/repositories/warehouse_repository.go
- [ ] T067 [P] [US2] Create StockMovement repository in backend/internal/repositories/stock_movement_repository.go

**Security Implementation:**
- [ ] T070 [P] [US2] Apply mandatory RBAC middleware to all inventory endpoints
- [ ] T071 [P] [US2] Implement automatic branch filtering in all repository queries
- [ ] T072 [P] [US2] Apply Branch ID verification middleware for inventory operations
- [ ] T073 [P] [US2] Implement mandatory access verification pattern for inventory endpoints

**Business Logic:**
- [ ] T080 [P] [US2] Create Inventory service in backend/internal/services/inventory_service.go
- [ ] T081 [P] [US2] Create Warehouse service in backend/internal/services/warehouse_service.go
- [ ] T082 [P] [US2] Create StockMovement service in backend/internal/services/stock_movement_service.go
- [ ] T083 [P] [US2] Create Inventory API handlers in backend/internal/handlers/inventory_handler.go
- [ ] T084 [P] [US2] Create StockMovement API handlers in backend/internal/handlers/stock_movement_handler.go
- [ ] T085 [US2] Implement automatic branch assignment for inventory creation
- [ ] T086 [US2] Add inventory validation with branch-specific business rules
- [ ] T087 [US2] Add structured logging for all inventory operations with audit context
- [ ] T088 [US2] Add API versioning and OpenAPI documentation for inventory endpoints
- [ ] T089 [US2] Register inventory routes with proper authentication and branch isolation middleware

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - Branch Configuration and Permissions (Priority: P2)

**Goal**: Configure branch-specific settings and assign appropriate user permissions for operational control

**Independent Test**: Can be fully tested by creating branches with different configurations and verifying user experience based on permissions

### Tests for User Story 3 (MANDATORY per ARKPOS Constitution) ⚠️

**Security Tests (MANDATORY):**
- [ ] T090 [P] [US3] RBAC authorization test - verify permission system works correctly in tests/integration/test_permission_rbac.go
- [ ] T091 [P] [US3] Multi-branch access test - verify user can access only assigned branches in tests/unit/test_multi_branch_access.go
- [ ] T092 [P] [US3] Permission inheritance test - verify role-based permission enforcement in tests/integration/test_role_permissions.go

**Functional Tests:**
- [ ] T093 [P] [US3] Contract test for branch configuration endpoints in tests/contract/test_branch_config.go
- [ ] T094 [P] [US3] Contract test for user permission assignment in tests/contract/test_user_permissions.go
- [ ] T095 [P] [US3] Integration test for branch-specific configurations in tests/integration/test_branch_config_behavior.go

### Implementation for User Story 3

**Infrastructure:**
- [ ] T100 [P] [US3] Create Role model in backend/internal/models/role.go
- [ ] T101 [P] [US3] Create Permission model in backend/internal/models/permission.go
- [ ] T102 [P] [US3] Create UserRole join model in backend/internal/models/user_role.go
- [ ] T103 [P] [US3] Create UserBranchAccess join model in backend/internal/models/user_branch_access.go
- [ ] T104 [P] [US3] Create RolePermission join model in backend/internal/models/role_permission.go
- [ ] T105 [P] [US3] Create AuditLog model in backend/internal/models/audit_log.go
- [ ] T106 [P] [US3] Create Role repository in backend/internal/repositories/role_repository.go
- [ ] T107 [P] [US3] Create Permission repository in backend/internal/repositories/permission_repository.go
- [ ] T108 [P] [US3] Create AuditLog repository in backend/internal/repositories/audit_repository.go

**Security Implementation:**
- [ ] T110 [P] [US3] Implement RBAC service with permission checking in backend/internal/services/rbac_service.go
- [ ] T111 [P] [US3] Apply enhanced RBAC middleware with permission granularity
- [ ] T112 [P] [US3] Implement multi-branch access verification in middleware
- [ ] T113 [P] [US3] Create audit logging middleware for all data modifications

**Business Logic:**
- [ ] T120 [P] [US3] Create Role service in backend/internal/services/role_service.go
- [ ] T121 [P] [US3] Create User service with branch assignment in backend/internal/services/user_service.go
- [ ] T122 [P] [US3] Create AuditLog service in backend/internal/services/audit_service.go
- [ ] T123 [P] [US3] Create Role/Permission API handlers in backend/internal/handlers/role_handler.go
- [ ] T124 [P] [US3] Create User management API handlers in backend/internal/handlers/user_handler.go
- [ ] T125 [US3] Implement branch configuration validation and business rules
- [ ] T126 [US3] Add user permission assignment with proper validation
- [ ] T127 [US3] Add comprehensive audit logging for all configuration changes
- [ ] T128 [US3] Add API versioning and OpenAPI documentation for configuration endpoints
- [ ] T129 [US3] Register configuration and permission routes with proper middleware

**Checkpoint**: All user stories should now be independently functional

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [ ] T130 [P] Update API documentation with OpenAPI 3.0 specification in docs/api/
- [ ] T131 [P] Add comprehensive unit tests for all services and repositories in tests/unit/
- [ ] T132 [P] Performance optimization for database queries and connection pooling
- [ ] T133 Security hardening - add rate limiting, input validation, and CORS configuration
- [ ] T134 Database optimization - add proper indexes for branch-filtered queries
- [ ] T135 [P] Integration tests for complete user workflows in tests/integration/
- [ ] T136 Documentation updates - setup guide, deployment instructions, API reference
- [ ] T137 Error handling improvements with structured error responses
- [ ] T138 Monitoring and observability setup (metrics, health checks)
- [ ] T139 Run quickstart.md validation and ensure all examples work
- [ ] T140 Final compliance check against ARKPOS Constitution requirements

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User stories can then proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2 → P3)
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P1)**: Can start after Foundational (Phase 2) - Depends on User Story 1 for branch functionality
- **User Story 3 (P2)**: Can start after Foundational (Phase 2) - Depends on User Story 1 for branch management

### Within Each User Story

- Tests (if included) MUST be written and FAIL before implementation
- Models before repositories before services before handlers
- Security middleware MUST be applied to all endpoints
- Core implementation before integration
- Story complete before moving to next priority

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel
- All Foundational tasks marked [P] can run in parallel (within Phase 2)
- Once Foundational phase completes, User Stories 1 & 2 can start in parallel (both P1)
- User Story 3 can start after Stories 1 & 2 (P2 priority)
- All tests for a user story marked [P] can run in parallel
- Models within a story marked [P] can run in parallel
- Different user stories can be worked on in parallel by different team members

---

## Parallel Example: User Story 1

```bash
# Launch all security tests for User Story 1 together:
Task: "RBAC authorization test - verify only Super Admin can create/manage branches"
Task: "Branch ID access test - verify users cannot access unauthorized branch data"
Task: "Cross-branch access denial test - verify proper branch isolation enforcement"

# Launch all models for User Story 1 together:
Task: "Create Branch model in backend/internal/models/branch.go"
Task: "Create User model (basic for branch assignment) in backend/internal/models/user.go"

# Launch all repositories for User Story 1 together:
Task: "Create Branch repository in backend/internal/repositories/branch_repository.go"
Task: "Create User repository in backend/internal/repositories/user_repository.go"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently
5. Deploy/demo if ready

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together
2. Once Foundational is done:
   - Developer A: User Story 1 (Branch Management)
   - Developer B: User Story 2 (Inventory Isolation) - can work in parallel after Story 1 models are complete
   - Developer C: User Story 3 (Permissions) - can work in parallel after Story 1 is complete
3. Stories complete and integrate independently

---

## Constitution Compliance Checklist

- ✅ **Principle I**: All implementation uses Go 1.23+ with GORM
- ✅ **Principle II**: All endpoints include RBAC + Branch ID verification (mandatory access verification pattern)
- ✅ **Principle III**: All write operations use ACID transactions with rollback testing
- ✅ **Principle IV**: API versioning and OpenAPI documentation included
- ✅ **Principle V**: Structured logging with correlation IDs and audit trails
- ✅ **Testing**: >80% coverage requirement with mandatory RBAC verification tests

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Verify tests fail before implementing (TDD approach)
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- All endpoints MUST follow mandatory access verification pattern: JWT → RBAC → Branch ID → Process
- Branch isolation is enforced at database, repository, and API levels
- Avoid: vague tasks, same file conflicts, cross-story dependencies that break independence