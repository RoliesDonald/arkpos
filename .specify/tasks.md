# TDD Task Breakdown: JWT Authentication & Authorization for Branch Management

**Focus**: Test-Driven Development approach for JWT Authentication Handler and Authorization Middleware
**Target Endpoint**: `/api/v1/branches` with Super Admin permission verification
**Approach**: Write failing tests first, then implement code to make tests pass

---

## Phase 1: JWT Authentication TDD Tasks

### Task 1: JWT Token Generation Tests (Write First) ❌

**Test File**: `backend/tests/unit/test_jwt_generator.go`

**Tests to Write (MUST FAIL FIRST):**

```go
- [ ] T001-TEST Should generate valid JWT token with user claims
- [ ] T002-TEST Should reject token generation without user ID
- [ ] T003-TEST Should include branch assignments in token claims
- [ ] T004-TEST Should include user permissions in token claims
- [ ] T005-TEST Should set appropriate expiration time
- [ ] T006-TEST Should use secure signing method (HS256)
```

**Implementation File**: `backend/internal/utils/jwt_generator.go` (Write AFTER tests fail)

### Task 2: JWT Token Validation Tests (Write First) ❌

**Test File**: `backend/tests/unit/test_jwt_validator.go`

**Tests to Write (MUST FAIL FIRST):**

```go
- [ ] T007-TEST Should validate valid JWT token successfully
- [ ] T008-TEST Should reject expired JWT token
- [ ] T009-TEST Should reject malformed JWT token
- [ ] T010-TEST Should reject token with invalid signature
- [ ] T011-TEST Should extract user claims from valid token
- [ ] T012-TEST Should reject token missing required claims (user_id, role)
```

**Implementation File**: `backend/internal/utils/jwt_validator.go` (Write AFTER tests fail)

### Task 3: JWT Authentication Middleware Tests (Write First) ❌

**Test File**: `backend/tests/unit/test_auth_middleware.go`

**Tests to Write (MUST FAIL FIRST):**

```go
- [ ] T013-TEST Should authenticate request with valid JWT token
- [ ] T014-TEST Should reject request without Authorization header
- [ ] T015-TEST Should reject request with invalid JWT token
- [ ] T016-TEST Should reject request with expired JWT token
- [ ] T017-TEST Should set user context in request when authenticated
- [ ] T018-TEST Should handle malformed Authorization header format
- [ ] T019-TEST Should return 401 Unauthorized for authentication failures
```

**Implementation File**: `backend/internal/middleware/auth.go` (Write AFTER tests fail)

---

## Phase 2: Authorization TDD Tasks

### Task 4: RBAC Permission Tests (Write First) ❌

**Test File**: `backend/tests/unit/test_rbac_permissions.go`

**Tests to Write (MUST FAIL FIRST):**

```go
- [ ] T020-TEST Should verify Super Admin has all permissions
- [ ] T021-TEST Should verify regular admin has limited permissions
- [ ] T022-TEST Should verify branch manager has branch-specific permissions
- [ ] T023-TEST Should reject permission check for non-existent permission
- [ ] T024-TEST Should support wildcard permissions (e.g., "branch:*")
- [ ] T025-TEST Should cache permission results for performance
```

**Implementation File**: `backend/internal/services/rbac_service.go` (Write AFTER tests fail)

### Task 5: Authorization Middleware Tests (Write First) ❌

**Test File**: `backend/tests/unit/test_authorization_middleware.go`

**Tests to Write (MUST FAIL FIRST):**

```go
- [ ] T026-TEST Should authorize Super Admin for branch:create permission
- [ ] T027-TEST Should reject regular user for branch:create permission
- [ ] T028-TEST Should authorize user with specific required permission
- [ ] T029-TEST Should reject user without required permission
- [ ] T030-TEST Should handle requests without user context (unauthenticated)
- [ ] T031-TEST Should return 403 Forbidden for authorization failures
- [ ] T032-TEST Should support multiple required permissions (AND logic)
- [ ] T033-TEST Should support any permission logic (OR logic)
```

**Implementation File**: `backend/internal/middleware/authorization.go` (Write AFTER tests fail)

---

## Phase 3: Branch-Specific Authorization TDD Tasks

### Task 6: Branch Access Control Tests (Write First) ❌

**Test File**: `backend/tests/unit/test_branch_access.go`

**Tests to Write (MUST FAIL FIRST):**

```go
- [ ] T034-TEST Should allow Super Admin to access any branch
- [ ] T035-TEST Should allow user to access their assigned branch
- [ ] T036-TEST Should reject user accessing unauthorized branch
- [ ] T037-TEST Should support multi-branch user access
- [ ] T038-TEST Should validate branch exists in access check
- [ ] T039-TEST Should handle branch access for cross-branch operations
```

**Implementation File**: `backend/internal/services/branch_access_service.go` (Write AFTER tests fail)

### Task 7: Branch Isolation Middleware Tests (Write First) ❌

**Test File**: `backend/tests/unit/test_branch_isolation_middleware.go`

**Tests to Write (MUST FAIL FIRST):**

```go
- [ ] T040-TEST Should filter queries by user's branch context
- [ ] T041-TEST Should allow Super Admin to bypass branch filtering
- [ ] T042-TEST Should set branch context in database queries
- [ ] T043-TEST Should handle multi-branch user context appropriately
- [ ] T044-TEST Should validate branch_id parameter exists in request
- [ ] T045-TEST Should reject requests with invalid branch_id
```

**Implementation File**: `backend/internal/middleware/branch_isolation.go` (Write AFTER tests fail)

---

## Phase 4: Integration TDD Tasks

### Task 8: End-to-End Authentication Flow Tests (Write First) ❌

**Test File**: `backend/tests/integration/test_auth_integration.go`

**Tests to Write (MUST FAIL FIRST):**

```go
- [ ] T046-TEST Should authenticate Super Admin and authorize branch creation
- [ ] T047-TEST Should reject unauthenticated access to branch endpoints
- [ ] T048-TEST Should reject authenticated but unauthorized access
- [ ] T049-TEST Should handle complete auth flow for branch management
- [ ] T050-TEST Should maintain security context across request chain
```

**Implementation**: Integration of all auth components (Write AFTER tests fail)

### Task 9: Branch Endpoint Security Tests (Write First) ❌

**Test File**: `backend/tests/contract/test_branch_endpoint_security.go`

**Tests to Write (MUST FAIL FIRST):**

```go
- [ ] T051-TEST Should require JWT token for POST /api/v1/branches
- [ ] T052-TEST Should require Super Admin permission for POST /api/v1/branches
- [ ] T053-TEST Should require branch access for GET /api/v1/branches/{id}
- [ ] T054-TEST Should return appropriate security error responses
- [ ] T055-TEST Should validate branch isolation in GET /api/v1/branches
```

**Implementation**: Apply security middleware to branch routes (Write AFTER tests fail)

---

## Phase 5: TDD Implementation Tasks (Write Code to Make Tests Pass)

### Task 10: JWT Implementation (Make Tests Pass) ✅

**Files to Implement:**
- [ ] T056-IMPL `backend/internal/utils/jwt_generator.go` - Make T001-T006 pass
- [ ] T057-IMPL `backend/internal/utils/jwt_validator.go` - Make T007-T012 pass
- [ ] T058-IMPL `backend/internal/middleware/auth.go` - Make T013-T019 pass

**Requirements:**
- Use `github.com/golang-jwt/jwt/v5` library
- Include user_id, role, branch_assignments, permissions in claims
- Set appropriate token expiration (15 minutes for access, 7 days for refresh)
- Use secure signing key from environment variables

### Task 11: RBAC Implementation (Make Tests Pass) ✅

**Files to Implement:**
- [ ] T059-IMPL `backend/internal/services/rbac_service.go` - Make T020-T025 pass
- [ ] T060-IMPL `backend/internal/middleware/authorization.go` - Make T026-T033 pass

**Requirements:**
- Support role-based permissions with database storage
- Implement permission caching with TTL
- Support wildcard and specific permission patterns
- Provide AND/OR logic for multiple permission requirements

### Task 12: Branch Access Implementation (Make Tests Pass) ✅

**Files to Implement:**
- [ ] T061-IMPL `backend/internal/services/branch_access_service.go` - Make T034-T039 pass
- [ ] T062-IMPL `backend/internal/middleware/branch_isolation.go` - Make T040-T045 pass

**Requirements:**
- Enforce branch isolation at all data access levels
- Support multi-branch user assignments
- Provide Super Admin bypass capabilities
- Integrate with GORM for automatic query filtering

### Task 13: Route Security Implementation (Make Tests Pass) ✅

**Files to Implement:**
- [ ] T063-IMPL Apply security middleware to branch routes
- [ ] T064-IMPL Update router configuration with auth chain
- [ ] T065-IMPL Add security context to branch handlers

**Security Chain for /api/v1/branches:**
```
Request → JWT Auth → RBAC Check → Branch Isolation → Handler
```

---

## Phase 6: Test Execution and Validation

### Task 14: Run All Tests (Validation) ✅

**Execution Order:**
```bash
# Run failing tests first to verify they fail
go test ./backend/tests/unit/... -v
go test ./backend/tests/integration/... -v
go test ./backend/tests/contract/... -v

# Run tests after implementation
go test ./backend/... -v -cover
```

**Expected Results:**
- [ ] T066-RUN All unit tests pass (>80% coverage)
- [ ] T067-RUN All integration tests pass
- [ ] T068-RUN All contract tests pass
- [ ] T069-RUN Security tests verify Super Admin access
- [ ] T070-RUN Security tests verify unauthorized access rejection

---

## TDD Success Criteria

**Green Tests**: All 70 tests must pass
- **Unit Tests**: 45 tests covering individual components
- **Integration Tests**: 15 tests covering component interactions
- **Contract Tests**: 10 tests covering API security

**Security Validation**:
- ✅ JWT tokens properly generated and validated
- ✅ Super Admin permissions correctly verified
- ✅ Branch isolation enforced at all levels
- ✅ Unauthorized access properly rejected

**Code Quality**:
- ✅ >80% test coverage achieved
- ✅ All security middleware chain working
- ✅ Branch endpoint properly protected
- ✅ Authentication and authorization working together

---

## Implementation Notes

**TDD Process**: Each test MUST fail first, then code is written to make it pass
**Red-Green-Refactor**: Write failing test (Red) → Make it pass (Green) → Improve code (Refactor)
**Commit Strategy**: Commit after each test-pass cycle
**Security First**: Every endpoint must follow mandatory access verification pattern

**Mandatory Access Verification Pattern**:
1. **Extract and verify JWT token** (Authentication)
2. **Verify RBAC permission for specific action** (Authorization)
3. **Verify Branch ID access** (Data Isolation)
4. **Process request with branch-filtered data** (Secure Processing)

**Dependencies Required**:
- `github.com/golang-jwt/jwt/v5` for JWT handling
- `github.com/gin-gonic/gin` for HTTP framework
- `gorm.io/gorm` for database operations
- `github.com/stretchr/testify` for testing assertions