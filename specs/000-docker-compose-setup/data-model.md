# Docker Environment Data Model

## Service Configuration Entities

### Docker Service Definition
```yaml
Service:
  name: string (unique identifier)
  image: string (Docker image reference)
  build:
    context: string (build context path)
    dockerfile: string (Dockerfile path)
    target: string (build stage)
  ports: array of PortMapping
  environment: EnvironmentVariables
  volumes: array of VolumeMounts
  depends_on: array of ServiceDependencies
  networks: array of NetworkNames
  restart: string (restart policy)
  healthcheck: HealthCheckConfig
  command: string (override command)
  deploy: DeploymentConfig
```

### Port Mapping
```yaml
PortMapping:
  published: number (host port)
  target: number (container port)
  protocol: string ("tcp" | "udp")
```

### Environment Variable
```yaml
EnvironmentVariable:
  name: string (variable name)
  value: string (variable value)
  source: string ("file" | "literal" | "external")
```

### Volume Mount
```yaml
VolumeMount:
  type: string ("bind" | "volume")
  source: string (host path or volume name)
  target: string (container path)
  read_only: boolean (default: false)
  consistency: string (consistency mode)
```

### Health Check
```yaml
HealthCheckConfig:
  test: array of string (command to execute)
  interval: string (check interval, e.g., "30s")
  timeout: string (timeout, e.g., "10s")
  retries: number (retry count)
  start_period: string (grace period)
```

## Network Configuration

### Docker Network
```yaml
Network:
  name: string (network name)
  driver: string ("bridge" | "overlay" | "host")
  scope: string ("local" | "swarm" | "global")
  attachable: boolean (manual container attachment)
  internal: boolean (isolated from external)
  ipam: IPAMConfig
```

### IP Address Management
```yaml
IPAMConfig:
  driver: string ("default" | "local")
  config: array of IPAMPool

IPAMPool:
  subnet: string (CIDR notation)
  gateway: string (gateway IP)
  ip_range: string (IP allocation range)
  aux_addresses: map[string]string (reserved IPs)
```

## Volume Configuration

### Docker Volume
```yaml
Volume:
  name: string (volume name)
  driver: string ("local" | "nfs" | "bind")
  driver_opts: map[string]string (driver options)
  labels: map[string]string (metadata)
  external: boolean (externally managed)
  name: string (external volume name)
```

## Service Dependencies

### Service Dependency
```yaml
ServiceDependency:
  service: string (service name)
  condition: string ("service_started" | "service_healthy" | "service_completed_successfully")
  required: boolean (whether dependency must be satisfied)
```

## Configuration Values

### Environment Configuration
```yaml
EnvironmentConfig:
  database:
    host: string (database hostname)
    port: number (database port)
    name: string (database name)
    user: string (database username)
    password: string (database password)
    ssl_mode: string ("disable" | "require" | "verify-full")

  redis:
    host: string (Redis hostname)
    port: number (Redis port)
    password: string (Redis password, optional)
    db: number (database number)

  pgbouncer:
    host: string (PgBouncer hostname)
    port: number (PgBouncer port)
    pool_mode: string ("session" | "transaction" | "statement")
    max_connections: number
    default_pool_size: number

  application:
    environment: string ("development" | "production" | "test")
    log_level: string ("debug" | "info" | "warn" | "error")
    debug_mode: boolean

  frontend:
    api_url: string (backend API URL)
    base_url: string (application base URL)
    asset_optimization: boolean
    hot_reload: boolean

  backend:
    api_port: number (API service port)
    cors_origins: array of string
    jwt_secret: string
    session_timeout: string

  monitoring:
    health_check_interval: string
    metrics_port: number
    enable_tracing: boolean
```

## Build Configuration

### Build Configuration
```yaml
BuildConfig:
  context: string (build context directory)
  dockerfile: string (Dockerfile path)
  target: string (build stage)
  args: map[string]string (build arguments)
  cache_from: array of string (build cache sources)
  labels: map[string]string (build labels)
  network: string (build network)
  shm_size: string (shared memory size)
```

### Dockerfile Stages
```yaml
BuildStage:
  name: string (stage name)
  base_image: string (base image reference)
  commands: array of string (build commands)
  artifacts: array of string (files to preserve)
  ports: array of number (exposed ports)
  environment: map[string]string (environment variables)
```

## Deployment Configuration

### Deployment Configuration
```yaml
DeploymentConfig:
  replicas: number (service replicas)
  resources:
    limits:
      cpus: string (CPU limit)
      memory: string (memory limit)
    reservations:
      cpus: string (CPU reservation)
      memory: string (memory reservation)
  placement:
    constraints: array of string (placement constraints)
    preferences: array of PlacementPreference
  update_config:
    parallelism: number (parallel updates)
    delay: string (update delay)
    failure_action: string ("pause" | "continue" | "rollback")
    monitor: string (monitor duration)
    max_failure_ratio: string (failure threshold)
```

## Validation Rules

### Service Validation
- All service names must be unique within the compose file
- Port mappings must be unique on the host (can't map same host port multiple times)
- Environment variable names must be valid shell variable names
- Volume mount paths must be valid filesystem paths
- Health check intervals must be reasonable (minimum 1 second)
- Service dependencies must reference existing services

### Network Validation
- Network names must be unique within the compose file
- Subnet configurations must not overlap
- Gateway IP must be within subnet range
- IP ranges must be valid CIDR blocks

### Volume Validation
- Volume names must be unique within the compose file
- External volumes must exist before service creation
- Mount paths must be absolute paths
- Volume types must be supported by the driver

## State Transitions

### Service Lifecycle
```
Creating → Starting → Running → Healthy
    ↓        ↓        ↓        ↓
  Failed  ← Failed  ← Stopped ← Stopping
    ↓
  Removed
```

### Volume States
```
Creating → In Use → Removing → Removed
    ↓        ↓        ↓
  Failed  ← Failed
```

### Network States
```
Creating → Active → Removing → Removed
    ↓        ↓        ↓
  Failed  ← Failed
```