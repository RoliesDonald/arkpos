# ARKPOS - Point of Sale System

A modern, full-featured Point of Sale (POS) system built with Go backend and Next.js frontend.

## 🏗️ Project Structure

```
arkpos/
├── backend/              # Go backend with Fiber/Gin framework
│   ├── cmd/server/       # Main server application
│   ├── internal/         # Internal application logic
│   ├── pkg/             # Shared packages
│   ├── go.mod           # Go module dependencies
│   └── Dockerfile.backend
├── frontend/             # Next.js frontend application
│   ├── src/             # React components and pages
│   ├── public/          # Static assets
│   ├── package.json     # Node.js dependencies
│   └── Dockerfile.frontend
├── config/              # Configuration files
├── specs/               # API specifications
├── mobile_pos_flutter/  # Flutter mobile app (future)
├── docker-compose.yml   # Docker orchestration
└── README.md           # This file
```

## 🚀 Quick Start

### Prerequisites

- **Go 1.23+** with GORM and PostgreSQL driver
- **Node.js 18+** and npm
- **PostgreSQL 16+** with ACID transactions
- **Docker** and Docker Compose

### Port Allocation (Project Isolation)

**ARKPOS Project Ports:**
- Frontend: `3000-3001` (Next.js dev server)
- Backend: `8080` (Go API server)
- PostgreSQL: `5432` (Database)
- Redis: `6379` (Caching)

**⚠️ Important:** Do not use these ports for other projects to avoid conflicts!

### Setup Instructions

#### 1. Clone the Repository
```bash
git clone git@github.com:RoliesDonald/arkpos.git
cd arkpos
```

#### 2. Backend Setup
```bash
# Navigate to backend directory
cd backend

# Install Go dependencies
go mod tidy

# Set up Go workspace (if needed)
export PATH=$PWD/go/bin:$PATH
export GOROOT=$PWD/go

# Build and run the server
go run cmd/server/main.go
```

#### 3. Frontend Setup
```bash
# Navigate to frontend directory (in a new terminal)
cd frontend

# Install Node.js dependencies
npm install

# Run the development server
npm run dev
```

#### 4. Database Setup (Docker)
```bash
# Start PostgreSQL and Redis using Docker Compose
docker compose up -d

# This starts:
# - PostgreSQL on port 5432
# - Redis on port 6379
```

#### 5. Access the Application

- **Frontend:** http://localhost:3001
- **Login Page:** http://localhost:3001/login
- **Admin Dashboard:** http://localhost:3001/dashboard
- **Cashier POS:** http://localhost:3001/cashier

## 🔧 Development Workflow

### Starting the Project

1. **Start Database Services:**
   ```bash
   docker compose up -d
   ```

2. **Start Backend Server:**
   ```bash
   cd backend
   export PATH=$PWD/go/bin:$PATH
   export GOROOT=$PWD/go
   go run cmd/server/main.go
   ```

3. **Start Frontend Server:**
   ```bash
   cd frontend
   npm run dev
   ```

### Stopping the Project

1. **Stop Development Servers:**
   ```bash
   # Kill npm dev processes (Ctrl+C in terminals)
   # Or if running in background, find and kill processes
   pkill -f "npm run dev"
   pkill -f "go run cmd/server/main.go"
   ```

2. **Stop Docker Services:**
   ```bash
   docker compose down
   ```

## 🏛️ Project Architecture

### Backend (Go)
- **Framework:** Fiber/Gin/Echo (web framework)
- **ORM:** GORM with PostgreSQL driver
- **Database:** PostgreSQL 16+ with ACID transactions
- **Architecture:** Clean Architecture with proper layering

### Frontend (Next.js)
- **Framework:** Next.js 15.1.0 with App Router
- **Styling:** Tailwind CSS + shadcn/ui components
- **State Management:** React Context API
- **Authentication:** JWT-based with refresh tokens

### Features Implemented

#### ✅ Authentication & Authorization
- User login/logout with JWT tokens
- Role-based access control (super_admin, admin, cashier)
- Branch-level permissions
- Token refresh mechanism

#### ✅ Admin Dashboard
- Multi-store management interface
- User management system
- Inventory tracking
- Sales reporting and analytics
- Responsive design with sidebar navigation

#### ✅ Cashier POS System
- **Standalone Interface:** `/cashier` route without admin navigation
- **Product Catalog:** Table-based product display with search
- **Shopping Cart:** Add/remove items, quantity management
- **Payment Processing:** Multiple payment methods (Cash, Card, E-Wallet, QRIS)
- **Tax Calculation:** 11% tax with automatic calculation
- **Transaction Management:** Unique transaction IDs and receipt printing

## 🛡️ Project Isolation

### Port Conflicts Prevention
The ARKPOS project uses dedicated port ranges to avoid conflicts with other projects:

- **Frontend Development:** `3000-3001`
- **Backend API:** `8080`
- **Database:** `5432`
- **Cache:** `6379`

### Environment Isolation
- Each project has separate `.env` files
- Docker Compose uses project-specific network names
- Go and Node.js dependencies are project-local

### Database Isolation
- **Database Name:** `arkpos_db`
- **Docker Network:** `arkpos_pos-network`
- **Volume Names:** Prefixed with `arkpos_`

## 📁 Key Directories and Files

### Backend Structure
- `cmd/server/` - Main application entry point
- `internal/auth/` - Authentication handlers
- `internal/middleware/` - HTTP middleware
- `internal/models/` - Database models
- `internal/handlers/` - API route handlers
- `pkg/` - Shared utility packages

### Frontend Structure
- `src/app/` - Next.js App Router pages
- `src/components/` - React components
- `src/contexts/` - React contexts (auth, etc.)
- `src/hooks/` - Custom React hooks
- `src/lib/` - Utility functions and configurations

## 🔐 Default Credentials

For initial development, use these default credentials:
- **Email:** admin@arkpos.com
- **Password:** admin123

## 📱 Mobile App (Future)

A Flutter mobile application is planned for:
- iOS and Android native apps
- Offline transaction support
- Real-time synchronization with backend

## 🚀 Deployment

### Docker Deployment
```bash
# Build and deploy all services
docker compose up --build

# Production deployment
docker compose -f docker-compose.prod.yml up -d
```

### Manual Deployment
1. Build backend: `go build -o arkpos-server cmd/server/main.go`
2. Build frontend: `npm run build`
3. Configure reverse proxy (nginx/caddy)
4. Set up PostgreSQL database
5. Deploy with systemd or similar

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/new-feature`
3. Make your changes and test thoroughly
4. Commit your changes: `git commit -m 'Add new feature'`
5. Push to branch: `git push origin feature/new-feature`
6. Submit a pull request

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For support and questions:
- GitHub Issues: [Create an issue](https://github.com/RoliesDonald/arkpos/issues)
- Email: rolies.donald@example.com

---

**⚠️ Important Notes:**
- Always stop development servers before starting other projects
- Use the dedicated port ranges to avoid conflicts
- Do not modify global Go or Node.js installations
- Keep project dependencies local to avoid version conflicts