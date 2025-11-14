# Docker Compose Environment Quick Start

This guide will help you get the Multi-Store POS system Docker environment running in minutes.

## Prerequisites

### System Requirements
- **Operating System**: Linux, macOS, or Windows (with WSL2)
- **Docker**: Version 20.10 or higher
- **Docker Compose**: Version 2.0 or higher
- **RAM**: Minimum 4GB, recommended 8GB
- **Storage**: At least 10GB free disk space
- **Available Ports**: 3000, 8080, 8081

### Installation Check
Verify your Docker installation:
```bash
docker --version
docker-compose --version
```

You should see output similar to:
```
Docker version 24.0.7, build afdd53b
Docker Compose version v2.21.0
```

## Quick Start (5 Minutes)

### 1. Clone and Navigate
```bash
git clone <repository-url> arkpos
cd arkpos
```

### 2. Configure Environment
```bash
# Copy the environment template
cp .env.example .env

# Edit the environment file with your settings
nano .env
```

**Important**: Change at least these values in `.env`:
```bash
POSTGRES_PASSWORD=your_secure_password_here
REDIS_PASSWORD=your_redis_password_here
```

### 3. Start All Services
```bash
# Start the entire stack
docker-compose up -d

# Or use the Makefile (if available)
make up
```

### 4. Verify Services
```bash
# Check that all services are running
docker-compose ps

# You should see all services with "Up" status:
# NAME                COMMAND                  SERVICE             STATUS              PORTS
# arkpos-api-1        "./main"                 api                 Up (healthy)        0.0.0.0:8080->8080/tcp
# arkpos-frontend-1   "docker-entrypoint.s…"   frontend            Up (healthy)        0.0.0.0:3000->3000/tcp
# arkpos-postgres-1   "docker-entrypoint.s…"   postgres            Up (healthy)        5432/tcp
# arkpos-pgbouncer-1  "pgbouncer /etc/pgbou…"   pgbouncer           Up (healthy)        6432/tcp
# arkpos-redis-1      "redis-server /usr/lo…"   redis               Up (healthy)        6379/tcp
# arkpos-adminer-1    "entrypoint.sh docke…"   adminer             Up                 0.0.0.0:8081->8080/tcp
```

### 5. Access Applications
- **Frontend Dashboard**: http://localhost:3000
- **Backend API**: http://localhost:8080
- **Database GUI**: http://localhost:8081
- **API Health Check**: http://localhost:8080/health

## Advanced Usage

### Development Workflow
```bash
# Start with hot reload enabled
docker-compose up

# View logs for a specific service
docker-compose logs -f api
docker-compose logs -f frontend

# Restart a specific service
docker-compose restart api

# Access service shell
docker-compose exec api sh
docker-compose exec postgres psql -U postgres -d pos_db
```

### Production Deployment
```bash
# Use production environment
export NODE_ENV=production
docker-compose -f docker-compose.yml up -d

# Scale services
docker-compose up -d --scale api=3 --scale frontend=2
```

### Database Operations
```bash
# Access database
docker-compose exec postgres psql -U postgres -d pos_db

# Create backup
docker-compose exec postgres pg_dump -U postgres pos_db > backup.sql

# Restore backup
docker-compose exec -T postgres psql -U postgres pos_db < backup.sql

# View PgBouncer statistics
docker-compose exec pgbouncer psql -h localhost -p 6432 -U stats -d pgbouncer -c "SHOW STATS;"
```

## Troubleshooting

### Common Issues

#### Port Already in Use
```bash
Error: Port 3000 is already allocated
```
**Solution**: Stop other services using the port or change the port in `.env`:
```bash
# Find what's using the port
lsof -i :3000

# Or change the frontend port in .env
FRONTEND_PORT=3001
```

#### Out of Memory
```bash
Error: Container killed due to memory limit
```
**Solution**: Increase Docker memory allocation:
1. Open Docker Desktop
2. Go to Settings → Resources
3. Increase memory to at least 4GB

#### Service Won't Start
```bash
# Check service logs
docker-compose logs service-name

# Check resource usage
docker stats

# Restart the service
docker-compose restart service-name
```

#### Database Connection Issues
```bash
# Test database connection
docker-compose exec postgres pg_isready -U postgres

# Check PgBouncer connection
docker-compose exec pgbouncer psql -h localhost -p 6432 -U postgres -d postgres -c "SELECT 1;"
```

### Performance Issues

#### Slow Startup
Increase health check timeouts in `docker-compose.yml`:
```yaml
healthcheck:
  interval: 60s
  timeout: 30s
  retries: 5
  start_period: 120s
```

#### High Memory Usage
Optimize PostgreSQL settings in `.env`:
```bash
POSTGRES_SHARED_BUFFERS=128MB
POSTGRES_WORK_MEM=2MB
POSTGRES_MAX_CONNECTIONS=100
```

## Development Tips

### Hot Reload Configuration
```bash
# For Next.js frontend
NEXT_DEV=1

# For Go backend (if configured)
GO_ENV=development
```

### Debug Mode
```bash
# Enable debug logging
LOG_LEVEL=debug

# View detailed service logs
docker-compose logs -f --tail=100 api
```

### Testing
```bash
# Run tests in containers
docker-compose -f docker-compose.test.yml up --abort-on-container-exit

# Run integration tests
docker-compose exec api go test ./...
```

## Environment Configuration

### Development
```bash
NODE_ENV=development
LOG_LEVEL=debug
HOT_RELOAD=true
```

### Staging
```bash
NODE_ENV=staging
LOG_LEVEL=info
HOT_RELOAD=false
ENABLE_METRICS=true
```

### Production
```bash
NODE_ENV=production
LOG_LEVEL=warn
HOT_RELOAD=false
ENABLE_METRICS=true
SSL_MODE=require
```

## Monitoring and Maintenance

### Health Monitoring
```bash
# Check all service health
docker-compose exec api curl -f http://localhost:8080/health
docker-compose exec frontend curl -f http://localhost:3000

# Monitor resource usage
docker stats --no-stream

# Check disk usage
docker system df
```

### Log Management
```bash
# View aggregated logs
docker-compose logs --tail=100

# Clean up old logs
docker-compose exec api logrotate -f /etc/logrotate.conf
```

### Backup Automation
```bash
# Create daily backup script
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
docker-compose exec postgres pg_dump -U postgres pos_db > "backup_$DATE.sql"

# Add to crontab for automated backups
# 0 2 * * * /path/to/backup-script.sh
```

## Getting Help

### Useful Commands
```bash
# Display all running containers
docker ps

# Show Docker Compose configuration
docker-compose config

# Stop all services and remove containers
docker-compose down -v

# Clean up unused Docker resources
docker system prune -a
```

### Support
- **Documentation**: Check the `docs/` directory
- **Logs**: Use `docker-compose logs` to investigate issues
- **Health Checks**: Access service health endpoints for status

### Next Steps
1. Review the [Docker documentation](https://docs.docker.com/)
2. Read the application-specific documentation
3. Explore the monitoring and scaling options
4. Set up CI/CD pipelines for automated deployments