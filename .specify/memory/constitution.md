<!--
Sync Impact Report:
Version change: 0.0.0 → 1.0.0
Modified principles: None (initial creation)
Added sections: Core Principles, Security Architecture, Development Standards, Governance
Templates requiring updates: ✅ plan-template.md ✅ spec-template.md ✅ tasks-template.md
Follow-up TODOs: None
-->

# ARKPOS Constitution

## Core Principles

### I. Go-First Architecture
All backend services MUST be implemented in Go (Golang 1.23+) using GORM with PostgreSQL driver. Go provides the required performance characteristics for handling 1500+ transactions/day per store with 4+ concurrent cashiers, excellent concurrency support through goroutines, and robust ecosystem for production systems.

### II. Data Security & Access Control (NON-NEGOTIABLE)
Every API endpoint MUST verify Role-Based Access Control (RBAC) permissions AND Branch ID before processing any data requests. Multi-store data isolation is mandatory - users can only access data from their assigned branch(es) based on role permissions. This principle prevents unauthorized cross-branch data access and ensures data privacy.

### III. ACID Transaction Integrity
All write operations (stock IN, OUT, TRANSFER, sales transactions) MUST be performed within ACID-compliant database transactions. PostgreSQL's transaction capabilities MUST be utilized to prevent double writes, stock mismatches, and ensure data consistency across high-concurrency operations.

### IV. API Design Standards
All APIs MUST be versioned, documented with OpenAPI/Swagger, and designed to serve both Next.js web and Flutter mobile clients. REST or GraphQL approaches must be consistent across endpoints, with proper error handling and structured responses.

### V. Observability & Structured Logging
All services MUST implement structured JSON logging with correlation IDs for request tracing. Performance metrics, audit trails, and health checks must be built into every service to ensure operational visibility and debugging capabilities.

## Security Architecture

### Role-Based Access Control Matrix
The system implements the following role hierarchy with branch-scoped permissions:

| Role | Level | Primary Access | Branch Scope |
|------|-------|----------------|--------------|
| **Super Admin** | Central | System settings, branch management, global monitoring | All branches |
| **Admin** | Branch/Central | Transaction oversight, inventory, operational reports | Assigned branches |
| **Accountant** | Central/Branch | Financial data, P&L reports, accounting integration | Assigned branches |
| **Store Manager** | Branch | Daily operations, cashier management, display/sales | Single branch |
| **Warehouse Manager** | Branch | Physical warehouse management, stock transfers | Single branch |
| **Cashier** | Branch | POS transactions, returns, till operations | Single branch |

### Mandatory Access Verification Pattern
```go
// Every endpoint MUST follow this pattern:
func (h *Handler) HandleEndpoint(c *fiber.Ctx) error {
    // 1. Extract and verify JWT token
    user, err := h.authService.ValidateToken(c)
    if err != nil {
        return c.Status(401).JSON(fiber.Map{"error": "Unauthorized"})
    }

    // 2. Verify RBAC permission for specific action
    if !h.rbacService.HasPermission(user.Role, "required_action") {
        return c.Status(403).JSON(fiber.Map{"error": "Insufficient permissions"})
    }

    // 3. Verify Branch ID access
    branchID := c.Params("branchId")
    if !h.rbacService.CanAccessBranch(user, branchID) {
        return c.Status(403).JSON(fiber.Map{"error": "Branch access denied"})
    }

    // 4. Process request with branch-filtered data
    return h.processRequest(c, user, branchID)
}
```

### Data Isolation Rules
- Branch data MUST be filtered by user's assigned branch(es) at database query level
- Cross-branch operations require explicit admin approval and audit logging
- Super Admin is the only role that can access data across all branches without restriction
- All stock movements must respect branch boundaries with proper transfer authorization

## Development Standards

### Technology Stack Requirements
- **Language**: Go 1.23+ (mandatory)
- **ORM**: GORM with PostgreSQL driver (mandatory)
- **Database**: PostgreSQL 16+ with PgBouncer connection pooling
- **Web Framework**: Fiber, Gin, or Echo (choose one, use consistently)
- **Authentication**: JWT-based with role claims
- **Logging**: Structured JSON with correlation IDs
- **Configuration**: Environment variables (.env) or YAML
- **Containerization**: Docker with multi-stage builds

### Code Organization
- Repository/Service/Controller layered architecture (mandatory)
- Domain-driven design preferred for business logic organization
- Clear separation between web layer and business logic
- Interfaces for all external dependencies (database, cache, auth)

### Performance Requirements
- Handle 1500+ transactions/day per store minimum
- Support 4+ concurrent cashiers per branch
- Database queries must be optimized with proper indexes
- Connection pooling via PgBouncer for high concurrency
- Response times < 200ms for 95th percentile

### Testing Requirements (NON-NEGOTIABLE)
- Unit tests for all business logic (>80% coverage mandatory)
- Integration tests for all API endpoints with RBAC verification
- Database transaction testing for all write operations
- Cross-branch access denial tests for security validation
- Load testing for transaction processing requirements

## Governance

### Amendment Process
1. Any constitutional amendment MUST be documented with clear rationale
2. Changes affecting security principles (Principle II) require unanimous approval from all project stakeholders
3. Technology stack changes require migration plan and backward compatibility analysis
4. Performance requirement changes must be validated with benchmark data
5. All amendments must update version according to semantic versioning:
   - **MAJOR**: Backward incompatible changes to principles or security model
   - **MINOR**: New principles or expanded requirements
   - **PATCH**: Clarifications, wording improvements, non-semantic refinements

### Compliance Requirements
- All pull requests MUST verify constitutional compliance
- Security access patterns (Principle II) cannot be overridden or bypassed
- Database transaction requirements (Principle III) must be verified in code review
- Role-based access must be tested for every new endpoint
- Performance requirements must be validated before production deployment

### Enforcement
- Constitution supersedes all other technical practices and standards
- Development workflows MUST integrate compliance checks
- Code reviews MUST include constitutional compliance verification
- Architecture decisions MUST reference applicable constitutional principles
- Violations must be justified with documented business requirements

### Runtime Guidance
For specific implementation guidance and examples, reference the runtime development guide and the backend_golang.md context document for detailed technical specifications and patterns.

**Version**: 1.0.0 | **Ratified**: 2025-11-12 | **Last Amended**: 2025-11-12