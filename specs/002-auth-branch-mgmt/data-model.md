# Data Model: Authentication & Branch Management UI

## Frontend Data Models

This document defines the TypeScript interfaces and Prisma schema for the Next.js frontend that will integrate with the existing Golang backend API.

## TypeScript Interfaces

### Authentication Models

```typescript
// User authentication session
interface UserSession {
  id: string;
  username: string;
  email: string;
  firstName?: string;
  lastName?: string;
  role: UserRole;
  permissions: string[];
  branchId?: string;
  branchAssignments: string[];
  lastLogin?: string;
  token: string;
  tokenExpiresAt: string;
}

// User roles in the system
type UserRole =
  | 'super_admin'      // Can access all branches and all features
  | 'admin'            // Can manage assigned branches
  | 'accountant'       // Financial reporting and accounting
  | 'store_manager'    // Single branch management
  | 'warehouse_manager' // Warehouse operations
  | 'cashier';         // POS operations

// Login request payload
interface LoginRequest {
  username: string;
  password: string;
  rememberMe?: boolean;
}

// Login response from backend
interface LoginResponse {
  user: Omit<UserSession, 'token' | 'tokenExpiresAt'>;
  token: string;
  expiresIn: number;
  tokenType: 'Bearer';
}

// Session refresh request
interface RefreshTokenRequest {
  refreshToken: string;
}

// Session refresh response
interface RefreshTokenResponse {
  token: string;
  expiresIn: number;
}
```

### Branch Management Models

```typescript
// Branch entity matching Golang backend
interface Branch {
  id: string;
  code: string;
  name: string;
  address?: string;
  phone?: string;
  email?: string;
  businessHours?: BusinessHours;
  taxRate: number;
  status: BranchStatus;
  createdAt: string;
  updatedAt: string;
  deletedAt?: string;
}

// Branch operational status
type BranchStatus = 'active' | 'inactive' | 'suspended' | 'deleted';

// Business hours configuration
interface BusinessHours {
  monday?: DayHours;
  tuesday?: DayHours;
  wednesday?: DayHours;
  thursday?: DayHours;
  friday?: DayHours;
  saturday?: DayHours;
  sunday?: DayHours;
}

interface DayHours {
  isOpen: boolean;
  openTime?: string; // HH:mm format
  closeTime?: string; // HH:mm format
  breakStart?: string; // Optional break time
  breakEnd?: string;   // Optional break end time
}

// Branch creation request
interface CreateBranchRequest {
  code: string;
  name: string;
  address?: string;
  phone?: string;
  email?: string;
  businessHours?: BusinessHours;
  taxRate: number;
  status?: BranchStatus;
}

// Branch update request (partial updates)
interface UpdateBranchRequest {
  name?: string;
  address?: string;
  phone?: string;
  email?: string;
  businessHours?: BusinessHours;
  taxRate?: number;
  status?: BranchStatus;
}

// Paginated branch list response
interface BranchListResponse {
  data: Branch[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
  hasNextPage: boolean;
  hasPrevPage: boolean;
}

// Branch filtering and search parameters
interface BranchFilters {
  search?: string;
  status?: BranchStatus;
  sortBy?: 'code' | 'name' | 'createdAt' | 'status';
  sortOrder?: 'asc' | 'desc';
  page?: number;
  limit?: number;
}
```

### Form State Models

```typescript
// Form validation errors
interface FormErrors {
  [key: string]: string[];
}

// Branch form state for create/edit
interface BranchFormState {
  values: CreateBranchRequest | UpdateBranchRequest;
  errors: FormErrors;
  isSubmitting: boolean;
  isDirty: boolean;
  isValid: boolean;
}

// Initial branch form values
const initialBranchFormValues: CreateBranchRequest = {
  code: '',
  name: '',
  address: '',
  phone: '',
  email: '',
  businessHours: {
    monday: { isOpen: true, openTime: '09:00', closeTime: '17:00' },
    tuesday: { isOpen: true, openTime: '09:00', closeTime: '17:00' },
    wednesday: { isOpen: true, openTime: '09:00', closeTime: '17:00' },
    thursday: { isOpen: true, openTime: '09:00', closeTime: '17:00' },
    friday: { isOpen: true, openTime: '09:00', closeTime: '17:00' },
    saturday: { isOpen: false },
    sunday: { isOpen: false },
  },
  taxRate: 0.0000,
  status: 'active',
};
```

### API Response Models

```typescript
// Standard API response wrapper
interface ApiResponse<T = any> {
  success: boolean;
  data?: T;
  error?: string;
  message?: string;
  errors?: Record<string, string[]>;
}

// Error response from backend
interface ErrorResponse {
  error: string;
  message: string;
  details?: Record<string, any>;
  timestamp: string;
  path: string;
}

// Success response with data
interface SuccessResponse<T> {
  success: true;
  data: T;
  message: string;
  timestamp: string;
}
```

## Prisma Schema

```prisma
// This is your Prisma schema file,
// learn more about it in the docs: https://pris.ly/d/prisma-schema

generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

// User authentication and session management
model UserSession {
  id            String   @id @default(cuid())
  userId        String   @map("user_id")
  username      String
  email         String
  firstName     String?  @map("first_name")
  lastName      String?  @map("last_name")
  role          UserRole
  permissions   String[] // Array of permission strings
  branchId      String?  @map("branch_id")
  branchAssignments String[] @default([]) // Multi-branch access
  lastLogin     DateTime? @map("last_login")
  token         String   // JWT token
  tokenExpiresAt DateTime @map("token_expires_at")
  isActive      Boolean  @default(true) @map("is_active")
  createdAt     DateTime @default(now()) @map("created_at")
  updatedAt     DateTime @updatedAt @map("updated_at")

  @@map("user_sessions")
  @@index([userId])
  @@index([token])
  @@index([isActive])
}

// Branch data cached from backend for performance
model BranchCache {
  id            String      @id @default(cuid())
  branchId      String      @unique @map("branch_id") // Backend branch ID
  code          String
  name          String
  address       String?
  phone         String?
  email         String?
  businessHours Json?       @map("business_hours") // Business hours as JSON
  taxRate       Decimal     @default(0.0000) @map("tax_rate") @db.Decimal(5, 4)
  status        BranchStatus @default(ACTIVE)
  backendCreatedAt DateTime @map("created_at")
  backendUpdatedAt DateTime @map("updated_at")
  backendDeletedAt DateTime? @map("deleted_at")
  cachedAt      DateTime    @default(now()) @map("cached_at")
  expiresAt     DateTime    @map("expires_at") // Cache expiration

  @@map("branch_cache")
  @@index([branchId])
  @@index([code])
  @@index([status])
  @@index([expiresAt])
}

// Audit log for frontend actions
model FrontendAuditLog {
  id          String   @id @default(cuid())
  userId      String   @map("user_id")
  action      String   // 'login', 'logout', 'branch_view', 'branch_create', etc.
  resourceType String  @map("resource_type") // 'branch', 'user', etc.
  resourceId  String?  @map("resource_id")
  description String
  oldData     Json?    @map("old_data") // Previous state for updates
  newData     Json?    @map("new_data") // New state for creates/updates
  ipAddress   String?  @map("ip_address")
  userAgent   String?  @map("user_agent")
  branchId    String?  @map("branch_id") // Branch context if applicable
  createdAt   DateTime @default(now()) @map("created_at")

  @@map("frontend_audit_logs")
  @@index([userId])
  @@index([action])
  @@index([resourceType])
  @@index([createdAt])
  @@index([branchId])
}

// User preferences and settings
model UserPreferences {
  id          String   @id @default(cuid())
  userId      String   @unique @map("user_id")
  theme       String   @default("light") // 'light' | 'dark' | 'system'
  language    String   @default("en")
  timezone    String   @default("UTC")
  dateFormat  String   @default("MM/dd/yyyy")
  timeFormat  String   @default("12h") // '12h' | '24h'
  pageSize    Int      @default(20) // Default page size for tables
  notifications Json   @default("{}") // Notification preferences
  createdAt   DateTime @default(now()) @map("created_at")
  updatedAt   DateTime @updatedAt @map("updated_at")

  @@map("user_preferences")
  @@index([userId])
}

// Enums matching backend
enum UserRole {
  SUPER_ADMIN
  ADMIN
  ACCOUNTANT
  STORE_MANAGER
  WAREHOUSE_MANAGER
  CASHIER
}

enum BranchStatus {
  ACTIVE
  INACTIVE
  SUSPENDED
  DELETED
}
```

## Data Flow Architecture

### Authentication Flow

```typescript
// Authentication data flow
interface AuthDataFlow {
  // 1. User enters credentials
  loginRequest: LoginRequest;

  // 2. API call to Golang backend
  backendResponse: LoginResponse;

  // 3. Store in session and local state
  userSession: UserSession;

  // 4. Update UI state
  authState: {
    isAuthenticated: boolean;
    isLoading: boolean;
    error: string | null;
    user: UserSession | null;
  };
}
```

### Branch Management Flow

```typescript
// Branch management data flow
interface BranchDataFlow {
  // 1. Fetch branches with filters
  fetchParams: BranchFilters;

  // 2. API response from backend
  apiResponse: BranchListResponse;

  // 3. React Query cache state
  queryState: {
    data: Branch[];
    isLoading: boolean;
    error: string | null;
    refetch: () => void;
  };

  // 4. UI table state
  tableState: {
    pagination: {
      pageIndex: number;
      pageSize: number;
    };
    sorting: {
      id: string;
      desc: boolean;
    };
    columnFilters: ColumnFiltersState;
    rowSelection: RowSelectionState;
  };
}
```

## State Management Strategy

### Global State (Context)

```typescript
// Authentication context state
interface AuthContextState {
  user: UserSession | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  login: (credentials: LoginRequest) => Promise<void>;
  logout: () => void;
  refreshToken: () => Promise<void>;
  hasPermission: (permission: string) => boolean;
  hasBranchAccess: (branchId: string) => boolean;
}

// UI context state
interface UIContextState {
  theme: 'light' | 'dark' | 'system';
  sidebarOpen: boolean;
  notifications: Notification[];
  addNotification: (notification: Notification) => void;
  removeNotification: (id: string) => void;
  toggleSidebar: () => void;
}
```

### Server State (React Query)

```typescript
// React Query keys for cache management
const queryKeys = {
  branches: ['branches'],
  branch: (id: string) => ['branches', id],
  userSession: ['userSession'],
  branchList: (filters: BranchFilters) => ['branches', 'list', filters],
} as const;

// Query configurations
const queryConfigs = {
  branches: {
    staleTime: 5 * 60 * 1000, // 5 minutes
    refetchInterval: 30 * 1000, // 30 seconds
    refetchOnWindowFocus: true,
    refetchOnReconnect: true,
  },
  userSession: {
    staleTime: 0,
    refetchInterval: false,
    refetchOnWindowFocus: false,
  },
};
```

## Validation Schemas

### Zod Schemas for Form Validation

```typescript
import { z } from 'zod';

// Branch creation validation schema
const createBranchSchema = z.object({
  code: z.string()
    .min(1, 'Branch code is required')
    .max(50, 'Branch code must be 50 characters or less')
    .regex(/^[A-Z0-9_-]+$/, 'Branch code can only contain uppercase letters, numbers, underscores, and hyphens'),

  name: z.string()
    .min(3, 'Branch name must be at least 3 characters')
    .max(200, 'Branch name must be 200 characters or less'),

  address: z.string().optional(),
  phone: z.string().optional(),
  email: z.string().email('Invalid email address').optional(),

  taxRate: z.number()
    .min(0, 'Tax rate must be 0 or greater')
    .max(1, 'Tax rate cannot exceed 1.0')
    .refine(val => val.toString().split('.')[1].length <= 4, {
      message: 'Tax rate can have maximum 4 decimal places',
    }),

  status: z.enum(['active', 'inactive', 'suspended']).optional(),
});

// Branch update validation schema
const updateBranchSchema = createBranchSchema.partial();

// Login validation schema
const loginSchema = z.object({
  username: z.string()
    .min(1, 'Username is required')
    .max(50, 'Username must be 50 characters or less'),

  password: z.string()
    .min(1, 'Password is required')
    .max(255, 'Password must be 255 characters or less'),

  rememberMe: z.boolean().optional(),
});

// Type inference from schemas
type CreateBranchSchema = z.infer<typeof createBranchSchema>;
type UpdateBranchSchema = z.infer<typeof updateBranchSchema>;
type LoginSchema = z.infer<typeof loginSchema>;
```

## Error Handling Patterns

### Error Types

```typescript
// API error types
interface ApiError {
  code: string;
  message: string;
  details?: Record<string, any>;
  statusCode?: number;
}

// Validation error types
interface ValidationError {
  field: string;
  message: string;
  code: string;
}

// Network error types
interface NetworkError {
  type: 'timeout' | 'offline' | 'server_error' | 'unknown';
  message: string;
  statusCode?: number;
}
```

### Error Handling Utilities

```typescript
// Error classification utility
function classifyError(error: unknown): ApiError | ValidationError | NetworkError {
  if (error && typeof error === 'object' && 'code' in error) {
    return error as ApiError;
  }

  if (error && typeof error === 'object' && 'field' in error) {
    return error as ValidationError;
  }

  if (error instanceof Error) {
    if (error.message.includes('timeout')) {
      return { type: 'timeout', message: error.message };
    }

    if (error.message.includes('fetch')) {
      return { type: 'offline', message: 'Network connection error' };
    }
  }

  return { type: 'unknown', message: 'An unexpected error occurred' };
}

// User-friendly error messages
function getErrorMessage(error: ApiError | ValidationError | NetworkError): string {
  switch (error.type) {
    case 'timeout':
      return 'Request timed out. Please try again.';
    case 'offline':
      return 'Network connection lost. Please check your internet connection.';
    case 'server_error':
      return 'Server is currently unavailable. Please try again later.';
    default:
      return error.message || 'An unexpected error occurred.';
  }
}
```

This data model provides a comprehensive foundation for the Next.js frontend that integrates seamlessly with the existing Golang backend while maintaining type safety, performance optimization, and user experience requirements.