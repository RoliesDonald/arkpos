# Environment Variables Specification

This document defines the environment variables required for the Docker Compose environment.

## Required Environment Variables

### Database Configuration
```bash
# PostgreSQL Database
POSTGRES_DB=pos_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=your_secure_password_here
DATABASE_URL=postgres://postgres:your_secure_password_here@postgres:5432/pos_db

# PgBouncer Connection Pool
PGBOUNCER_DATABASES_HOST=postgres
PGBOUNCER_DATABASES_PORT=5432
PGBOUNCER_DATABASES_USER=postgres
PGBOUNCER_DATABASES_PASSWORD=your_secure_password_here
PGBOUNCER_DATABASES_DBNAME=pos_db
PGBOUNCER_POOL_MODE=transaction
PGBOUNCER_ADMIN_USERS=postgres
PGBOUNCER_STATS_USERS=stats
```

### Application Configuration
```bash
# Environment
NODE_ENV=development
ENVIRONMENT=development

# Frontend Configuration
NEXT_PUBLIC_API_URL=http://localhost:8080
FRONTEND_PORT=3000
FRONTEND_HOSTNAME=0.0.0.0

# Backend Configuration
API_PORT=8080
API_HOST=0.0.0.0
CORS_ORIGINS=http://localhost:3000,http://localhost:8081
```

### Cache Configuration
```bash
# Redis Configuration (Optional)
REDIS_HOST=redis
REDIS_PORT=6379
REDIS_PASSWORD=your_redis_password_here
REDIS_DB=0

# Redis persistence settings
REDIS_MAXMEMORY=256mb
REDIS_MAXMEMORY_POLICY=allkeys-lru
```

### Development Configuration
```bash
# Development-specific
NEXT_TELEMETRY_DISABLED=1
HOT_RELOAD=true
LOG_LEVEL=debug
```

## Optional Environment Variables

### Performance Tuning
```bash
# PostgreSQL Performance
POSTGRES_SHARED_BUFFERS=256MB
POSTGRES_EFFECTIVE_CACHE_SIZE=1GB
POSTGRES_WORK_MEM=4MB
POSTGRES_MAINTENANCE_WORK_MEM=64MB
POSTGRES_MAX_CONNECTIONS=200
POSTGRES_CHECKPOINT_COMPLETION_TARGET=0.9

# PgBouncer Performance
PGBOUNCER_MAX_CLIENT_CONN=200
PGBOUNCER_DEFAULT_POOL_SIZE=20
PGBOUNCER_MIN_POOL_SIZE=5
PGBOUNCER_RESERVE_POOL_SIZE=5
PGBOUNCER_RESERVE_POOL_TIMEOUT=5
PGBOUNCER_MAX_DB_CONNECTIONS=100
PGBOUNCER_MAX_USER_CONNECTIONS=50
```

### Logging Configuration
```bash
# Application Logging
LOG_FORMAT=json
LOG_OUTPUT=stdout
LOG_LEVEL=info

# PostgreSQL Logging
POSTGRES_LOG_MIN_DURATION_STATEMENT=1000
POSTGRES_LOG_CHECKPOINTS=on
POSTGRES_LOG_CONNECTIONS=on
POSTGRES_LOG_DISCONNECTIONS=on
POSTGRES_LOG_LOCK_WAITS=on

# PgBouncer Logging
PGBOUNCER_LOG_CONNECTIONS=1
PGBOUNCER_LOG_DISCONNECTIONS=1
PGBOUNCER_LOG_POOLER_ERRORS=1
```

### Security Configuration
```bash
# Security Headers
ENABLE_CORS=true
ENABLE_RATE_LIMITING=true
RATE_LIMIT_REQUESTS=100
RATE_LIMIT_WINDOW=60

# SSL Configuration
SSL_MODE=prefer
SSL_CERT_PATH=/etc/ssl/certs/cert.pem
SSL_KEY_PATH=/etc/ssl/private/key.pem
```

### Monitoring Configuration
```bash
# Health Check Configuration
HEALTH_CHECK_INTERVAL=30s
HEALTH_CHECK_TIMEOUT=10s
HEALTH_CHECK_RETRIES=3
HEALTH_CHECK_START_PERIOD=60s

# Metrics Configuration
ENABLE_METRICS=true
METRICS_PORT=9090
METRICS_PATH=/metrics
```

## Environment File Templates

### .env.example
```bash
# =============================================================================
# Multi-Store POS System - Docker Compose Environment Configuration
# =============================================================================

# Application Environment
NODE_ENV=development
ENVIRONMENT=development

# =============================================================================
# Database Configuration
# =============================================================================
POSTGRES_DB=pos_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=CHANGE_THIS_SECURE_PASSWORD
DATABASE_URL=postgres://postgres:CHANGE_THIS_SECURE_PASSWORD@postgres:5432/pos_db

# =============================================================================
# PgBouncer Configuration
# =============================================================================
PGBOUNCER_DATABASES_HOST=postgres
PGBOUNCER_DATABASES_PORT=5432
PGBOUNCER_DATABASES_USER=postgres
PGBOUNCER_DATABASES_PASSWORD=CHANGE_THIS_SECURE_PASSWORD
PGBOUNCER_DATABASES_DBNAME=pos_db
PGBOUNCER_POOL_MODE=transaction
PGBOUNCER_ADMIN_USERS=postgres
PGBOUNCER_STATS_USERS=stats

# =============================================================================
# Frontend Configuration
# =============================================================================
FRONTEND_PORT=3000
FRONTEND_HOSTNAME=0.0.0.0
NEXT_PUBLIC_API_URL=http://localhost:8080
NEXT_TELEMETRY_DISABLED=1

# =============================================================================
# Backend Configuration
# =============================================================================
API_PORT=8080
API_HOST=0.0.0.0
CORS_ORIGINS=http://localhost:3000,http://localhost:8081

# =============================================================================
# Redis Configuration (Optional)
# =============================================================================
REDIS_HOST=redis
REDIS_PORT=6379
REDIS_PASSWORD=CHANGE_THIS_REDIS_PASSWORD
REDIS_DB=0
REDIS_MAXMEMORY=256mb
REDIS_MAXMEMORY_POLICY=allkeys-lru

# =============================================================================
# Development Configuration
# =============================================================================
HOT_RELOAD=true
LOG_LEVEL=debug
LOG_FORMAT=json

# =============================================================================
# Performance Configuration
# =============================================================================
POSTGRES_SHARED_BUFFERS=256MB
POSTGRES_EFFECTIVE_CACHE_SIZE=1GB
POSTGRES_WORK_MEM=4MB
POSTGRES_MAX_CONNECTIONS=200

PGBOUNCER_MAX_CLIENT_CONN=200
PGBOUNCER_DEFAULT_POOL_SIZE=20
PGBOUNCER_MIN_POOL_SIZE=5

# =============================================================================
# Health Check Configuration
# =============================================================================
HEALTH_CHECK_INTERVAL=30s
HEALTH_CHECK_TIMEOUT=10s
HEALTH_CHECK_RETRIES=3
HEALTH_CHECK_START_PERIOD=60s
```

### .env.production (example)
```bash
# Production Environment Configuration
NODE_ENV=production
ENVIRONMENT=production

# Use stronger passwords in production
POSTGRES_PASSWORD=prod_secure_password_32_chars_long
REDIS_PASSWORD=prod_redis_secure_password_24_chars

# Production-specific settings
LOG_LEVEL=warn
HOT_RELOAD=false
ENABLE_METRICS=true
SSL_MODE=require
```

## Variable Validation

### Password Requirements
- Minimum 16 characters
- Include uppercase letters, lowercase letters, numbers, and special characters
- Database and Redis passwords must be different

### Port Configuration
- Ensure all ports are available on the host system
- Default ports:
  - Frontend: 3000
  - Backend: 8080
  - Adminer: 8081
  - PostgreSQL: 5432 (internal only)
  - PgBouncer: 6432 (internal only)
  - Redis: 6379 (internal only)

### Memory Configuration
- Minimum requirements:
  - PostgreSQL: 512MB shared buffers
  - Redis: 256MB max memory
  - System: 4GB total RAM recommended

## Security Considerations

### Sensitive Variables
The following variables should never be committed to version control:
- `POSTGRES_PASSWORD`
- `REDIS_PASSWORD`
- Any API keys or secrets
- SSL certificate paths and keys

### Environment Isolation
- Use different `.env` files for each environment
- Never use production credentials in development
- Rotate passwords regularly
- Use environment-specific configuration overrides

### Access Control
- Limit database access to application users only
- Use read-only users for reporting where possible
- Implement proper network segmentation
- Use VPNs or jump boxes for database access