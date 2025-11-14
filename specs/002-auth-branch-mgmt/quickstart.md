# Quick Start Guide: Next.js 15 Authentication & Branch Management UI

This guide provides step-by-step instructions for implementing the authentication and branch management features using Next.js 15, Prisma, and shadcn/ui.

## Prerequisites

- Node.js 18+ and npm/yarn/pnpm
- PostgreSQL database (for Prisma)
- Golang backend API running on port 8080
- Basic understanding of React, TypeScript, and Next.js

## Project Setup

### 1. Initialize Next.js 15 Project

```bash
npx create-next-app@latest arkpos-frontend --typescript --tailwind --eslint --app --src-dir --import-alias "@/*"
cd arkpos-frontend

# Install required dependencies
npm install @prisma/client prisma
npm install @tanstack/react-query @tanstack/react-table
npm install class-variance-authority clsx tailwind-merge
npm install react-hook-form @hookform/resolvers zod
npm install lucide-react next-themes
npm install @types/node

# Install shadcn/ui components
npx shadcn@latest init
npx shadcn@latest add button form input label table card badge
npx shadcn@latest add dialog alert-dialog separator
npx shadcn@latest add dropdown-menu checkbox
npx shadcn@latest add skeleton loading-spinner
```

### 2. Configure shadcn/ui

Create `components.json` if not already created:

```json
{
  "$schema": "https://ui.shadcn.com/schema.json",
  "style": "new-york",
  "rsc": true,
  "tsx": true,
  "tailwind": {
    "config": "tailwind.config.ts",
    "css": "src/app/globals.css",
    "baseColor": "slate",
    "cssVariables": true,
    "prefix": ""
  },
  "aliases": {
    "components": "@/components",
    "utils": "@/lib/utils",
    "ui": "@/components/ui"
  }
}
```

## Prisma Setup

### 1. Initialize Prisma

```bash
npx prisma init
```

### 2. Configure Database Connection

Update `.env` file:

```env
# Database
DATABASE_URL="postgresql://username:password@localhost:5432/arkpos_frontend"

# Golang Backend API
NEXT_PUBLIC_API_URL="http://localhost:8080/api/v1"
NEXT_PUBLIC_APP_URL="http://localhost:3000"

# JWT
JWT_SECRET="your-super-secret-jwt-key"
```

### 3. Create Prisma Schema

Update `prisma/schema.prisma`:

```prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

// Models from the data model specification
model UserSession {
  id            String   @id @default(cuid())
  userId        String   @map("user_id")
  username      String
  email         String
  firstName     String?  @map("first_name")
  lastName      String?  @map("last_name")
  role          UserRole
  permissions   String[]
  branchId      String?  @map("branch_id")
  branchAssignments String[] @default([])
  lastLogin     DateTime? @map("last_login")
  token         String
  tokenExpiresAt DateTime @map("token_expires_at")
  isActive      Boolean  @default(true)
  createdAt     DateTime @default(now()) @map("created_at")
  updatedAt     DateTime @updatedAt @map("updated_at")

  @@map("user_sessions")
}

model BranchCache {
  id            String      @id @default(cuid())
  branchId      String      @unique @map("branch_id")
  code          String
  name          String
  address       String?
  phone         String?
  email         String?
  businessHours Json?       @map("business_hours")
  taxRate       Decimal     @default(0.0000) @map("tax_rate") @db.Decimal(5, 4)
  status        BranchStatus @default(ACTIVE)
  backendCreatedAt DateTime @map("created_at")
  backendUpdatedAt DateTime @map("updated_at")
  cachedAt      DateTime    @default(now()) @map("cached_at")
  expiresAt     DateTime    @map("expires_at")

  @@map("branch_cache")
}

model FrontendAuditLog {
  id          String   @id @default(cuid())
  userId      String   @map("user_id")
  action      String
  resourceType String  @map("resource_type")
  resourceId  String?  @map("resource_id")
  description String
  oldData     Json?    @map("old_data")
  newData     Json?    @map("new_data")
  ipAddress   String?  @map("ip_address")
  userAgent   String?  @map("user_agent")
  branchId    String?  @map("branch_id")
  createdAt   DateTime @default(now()) @map("created_at")

  @@map("frontend_audit_logs")
}

model UserPreferences {
  id          String   @id @default(cuid())
  userId      String   @unique @map("user_id")
  theme       String   @default("light")
  language    String   @default("en")
  timezone    String   @default("UTC")
  dateFormat  String   @default("MM/dd/yyyy")
  timeFormat  String   @default("12h")
  pageSize    Int      @default(20)
  notifications Json   @default("{}")
  createdAt   DateTime @default(now()) @map("created_at")
  updatedAt   DateTime @updatedAt @map("updated_at")

  @@map("user_preferences")
}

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

### 4. Generate Prisma Client

```bash
npx prisma generate
npx prisma db push
```

## Project Structure

Create the following directory structure:

```
src/
├── app/
│   ├── (auth)/
│   │   ├── login/
│   │   │   └── page.tsx
│   │   └── layout.tsx
│   ├── dashboard/
│   │   ├── layout.tsx
│   │   └── page.tsx
│   ├── branches/
│   │   ├── page.tsx
│   │   └── components/
│   │       ├── branches-table.tsx
│   │       ├── create-branch-dialog.tsx
│   │       └── edit-branch-dialog.tsx
│   ├── api/
│   │   ├── auth/
│   │   │   ├── login/route.ts
│   │   │   ├── refresh/route.ts
│   │   │   └── logout/route.ts
│   │   └── branches/
│   │       ├── route.ts
│   │       └── [id]/
│   │           ├── route.ts
│   │           ├── PUT/route.ts
│   │           └── DELETE/route.ts
│   ├── globals.css
│   ├── layout.tsx
│   └── providers.tsx
├── components/
│   ├── ui/ (shadcn/ui components)
│   ├── forms/
│   ├── layout/
│   └── lib/
├── lib/
│   ├── utils.ts
│   ├── validations.ts
│   ├── api.ts
│   └── auth.ts
├── hooks/
│   ├── use-auth.ts
│   └── use-branches.ts
└── types/
    ├── auth.ts
    ├── branch.ts
    └── api.ts
```

## Core Implementation

### 1. Authentication Setup

Create `lib/auth.ts`:

```typescript
import { jwtDecode } from 'jwt-decode';

export interface UserSession {
  id: string;
  username: string;
  email: string;
  role: UserRole;
  permissions: string[];
  branchId?: string;
  branchAssignments: string[];
  firstName?: string;
  lastName?: string;
  lastLogin?: string;
  token: string;
  tokenExpiresAt: string;
}

export type UserRole =
  | 'super_admin'
  | 'admin'
  | 'accountant'
  | 'store_manager'
  | 'warehouse_manager'
  | 'cashier';

export async function login(credentials: { username: string; password: string }): Promise<UserSession> {
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(credentials),
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || 'Login failed');
  }

  const data = await response.json();
  const session = {
    ...data.data.user,
    token: data.data.token,
    tokenExpiresAt: new Date(Date.now() + data.data.expiresIn * 1000).toISOString(),
  };

  return session;
}

export async function refreshToken(refreshToken: string): Promise<{ token: string; expiresIn: number }> {
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/auth/refresh`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ refreshToken }),
  });

  if (!response.ok) {
    throw new Error('Token refresh failed');
  }

  return response.json();
}

export function verifyToken(token: string): UserSession | null {
  try {
    const decoded = jwtDecode(token) as any;
    return {
      id: decoded.sub,
      username: decoded.username,
      email: decoded.email,
      role: decoded.role,
      permissions: decoded.permissions,
      branchId: decoded.branchId,
      branchAssignments: decoded.branchAssignments || [],
      firstName: decoded.firstName,
      lastName: decoded.lastName,
      lastLogin: decoded.lastLogin,
      token,
      tokenExpiresAt: decoded.exp,
    };
  } catch {
    return null;
  }
}

export function hasPermission(user: UserSession | null, permission: string): boolean {
  if (!user) return false;
  return user.permissions.includes('*') || user.permissions.includes(permission);
}

export function hasBranchAccess(user: UserSession | null, branchId: string): boolean {
  if (!user) return false;
  if (hasPermission(user, 'super_admin')) return true;
  return user.branchId === branchId || user.branchAssignments.includes(branchId);
}
```

### 2. API Client Setup

Create `lib/api.ts`:

```typescript
const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL;

export class ApiClient {
  private getAuthHeaders(): Record<string, string> {
    const token = this.getStoredToken();
    return token ? { Authorization: `Bearer ${token}` } : {};
  }

  private getStoredToken(): string | null {
    if (typeof window !== 'undefined') {
      return localStorage.getItem('auth_token') || sessionStorage.getItem('auth_token');
    }
    return null;
  }

  async request<T>(
    endpoint: string,
    options: RequestInit = {}
  ): Promise<T> {
    const url = `${API_BASE_URL}${endpoint}`;
    const headers = {
      'Content-Type': 'application/json',
      ...this.getAuthHeaders(),
      ...options.headers,
    };

    const response = await fetch(url, {
      ...options,
      headers,
    });

    if (!response.ok) {
      const error = await response.json();
      throw new Error(error.message || 'API request failed');
    }

    return response.json();
  }

  async get<T>(endpoint: string): Promise<T> {
    return this.request<T>(endpoint);
  }

  async post<T>(endpoint: string, data?: any): Promise<T> {
    return this.request<T>(endpoint, {
      method: 'POST',
      body: data ? JSON.stringify(data) : undefined,
    });
  }

  async put<T>(endpoint: string, data?: any): Promise<T> {
    return this.request<T>(endpoint, {
      method: 'PUT',
      body: data ? JSON.stringify(data) : undefined,
    });
  }

  async delete<T>(endpoint: string): Promise<T> {
    return this.request<T>(endpoint, {
      method: 'DELETE',
    });
  }
}

export const apiClient = new ApiClient();
```

### 3. React Query Setup

Create `hooks/use-branches.ts`:

```typescript
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { apiClient } from '@/lib/api';
import { Branch, CreateBranchRequest, UpdateBranchRequest, BranchFilters } from '@/types/branch';

// Query keys
export const branchKeys = {
  all: ['branches'] as const,
  lists: () => [...branchKeys.all, 'list'] as const,
  list: (filters: BranchFilters) => [...branchKeys.lists(), filters] as const,
  details: () => [...branchKeys.all, 'detail'] as const,
  detail: (id: string) => [...branchKeys.details(), id] as const,
};

// Hooks
export function useBranches(filters: BranchFilters = {}) {
  return useQuery({
    queryKey: branchKeys.list(filters),
    queryFn: async () => {
      const params = new URLSearchParams();
      Object.entries(filters).forEach(([key, value]) => {
        if (value !== undefined && value !== '') {
          params.append(key, String(value));
        }
      });

      const response = await apiClient.get(`/branches?${params}`);
      return response.data;
    },
    staleTime: 5 * 60 * 1000, // 5 minutes
    refetchInterval: 30 * 1000, // 30 seconds
  });
}

export function useBranch(id: string) {
  return useQuery({
    queryKey: branchKeys.detail(id),
    queryFn: () => apiClient.get(`/branches/${id}`),
    enabled: !!id,
  });
}

export function useCreateBranch() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: CreateBranchRequest) => apiClient.post('/branches', data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: branchKeys.lists() });
    },
  });
}

export function useUpdateBranch() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: UpdateBranchRequest }) =>
      apiClient.put(`/branches/${id}`, data),
    onSuccess: (_, { id }) => {
      queryClient.invalidateQueries({ queryKey: branchKeys.detail(id) });
      queryClient.invalidateQueries({ queryKey: branchKeys.lists() });
    },
  });
}

export function useDeleteBranch() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (id: string) => apiClient.delete(`/branches/${id}`),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: branchKeys.lists() });
    },
  });
}
```

### 4. Authentication Context

Create `contexts/auth-context.tsx`:

```typescript
'use client';

import React, { createContext, useContext, useEffect, useState } from 'react';
import { UserSession, login as apiLogin, hasPermission, hasBranchAccess } from '@/lib/auth';

interface AuthContextType {
  user: UserSession | null;
  login: (username: string, password: string) => Promise<void>;
  logout: () => void;
  isLoading: boolean;
  hasPermission: (permission: string) => boolean;
  hasBranchAccess: (branchId: string) => boolean;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<UserSession | null>(null);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    const token = localStorage.getItem('auth_token') || sessionStorage.getItem('auth_token');
    if (token) {
      // Validate token and set user
      const userSession = { token, tokenExpiresAt: '', } as UserSession;
      setUser(userSession);
    }
    setIsLoading(false);
  }, []);

  const login = async (username: string, password: string) => {
    try {
      const session = await apiLogin({ username, password });
      setUser(session);

      // Store token
      const storage = localStorage.getItem('rememberMe') ? localStorage : sessionStorage;
      storage.setItem('auth_token', session.token);
    } catch (error) {
      throw error;
    }
  };

  const logout = () => {
    setUser(null);
    localStorage.removeItem('auth_token');
    sessionStorage.removeItem('auth_token');
  };

  const value: AuthContextType = {
    user,
    login,
    logout,
    isLoading,
    hasPermission: (permission: string) => hasPermission(user, permission),
    hasBranchAccess: (branchId: string) => hasBranchAccess(user, branchId),
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return context;
};
```

### 5. Middleware for Authentication

Create `middleware.ts`:

```typescript
import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';

export function middleware(request: NextRequest) {
  const token = request.cookies.get('auth-token')?.value;
  const isAuthPage = request.nextUrl.pathname.startsWith('/auth');
  const isDashboardPage = request.nextUrl.pathname.startsWith('/dashboard');

  // Redirect to login if no token and trying to access dashboard
  if (!token && isDashboardPage) {
    return NextResponse.redirect(new URL('/auth/login', request.url));
  }

  // Redirect to dashboard if has token and trying to access auth pages
  if (token && isAuthPage) {
    return NextResponse.redirect(new URL('/dashboard', request.url));
  }

  // Add authorization header for API routes
  if (token && request.nextUrl.pathname.startsWith('/api/')) {
    const requestHeaders = new Headers(request.headers);
    requestHeaders.set('Authorization', `Bearer ${token}`);

    return NextResponse.next({
      request: {
        headers: requestHeaders,
      },
    });
  }

  return NextResponse.next();
}

export const config = {
  matcher: [
    '/dashboard/:path*',
    '/auth/:path*',
    '/api/:path*',
  ],
};
```

### 6. Login Page

Create `app/auth/login/page.tsx`:

```typescript
'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { useAuth } from '@/contexts/auth-context';

const loginSchema = z.object({
  username: z.string().min(1, 'Username is required'),
  password: z.string().min(1, 'Password is required'),
});

type LoginForm = z.infer<typeof loginSchema>;

export default function LoginPage() {
  const router = useRouter();
  const { login } = useAuth();
  const [error, setError] = useState<string | null>(null);
  const [isLoading, setIsLoading] = useState(false);

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<LoginForm>({
    resolver: zodResolver(loginSchema),
    defaultValues: {
      username: '',
      password: '',
    },
  });

  const onSubmit = async (data: LoginForm) => {
    setIsLoading(true);
    setError(null);

    try {
      await login(data.username, data.password);
      router.push('/dashboard');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Login failed');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50">
      <Card className="w-full max-w-md">
        <CardHeader className="text-center">
          <CardTitle>ARKPOS Login</CardTitle>
          <CardDescription>
            Enter your credentials to access the admin dashboard
          </CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
            {error && (
              <Alert variant="destructive">
                <AlertDescription>{error}</AlertDescription>
              </Alert>
            )}

            <div className="space-y-2">
              <Label htmlFor="username">Username</Label>
              <Input
                id="username"
                type="text"
                placeholder="Enter your username"
                {...register('username')}
                disabled={isLoading}
              />
              {errors.username && (
                <p className="text-sm text-red-500">{errors.username.message}</p>
              )}
            </div>

            <div className="space-y-2">
              <Label htmlFor="password">Password</Label>
              <Input
                id="password"
                type="password"
                placeholder="Enter your password"
                {...register('password')}
                disabled={isLoading}
              />
              {errors.password && (
                <p className="text-sm text-red-500">{errors.password.message}</p>
              )}
            </div>

            <Button type="submit" className="w-full" disabled={isLoading}>
              {isLoading ? 'Signing in...' : 'Sign In'}
            </Button>
          </form>
        </CardContent>
      </Card>
    </div>
  );
}
```

## Branch Management Implementation

### 1. Branches Page

Create `app/branches/page.tsx`:

```typescript
'use client';

import { useState } from 'react';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Badge } from '@/components/ui/badge';
import { DataTable } from '@/components/ui/data-table';
import { Plus, Search } from 'lucide-react';
import { useBranches, useDeleteBranch } from '@/hooks/use-branches';
import { columns } from '@/components/branches/branches-columns';
import { CreateBranchDialog } from '@/components/branches/create-branch-dialog';

export default function BranchesPage() {
  const [searchTerm, setSearchTerm] = useState('');
  const [isCreateDialogOpen, setIsCreateDialogOpen] = useState(false);

  const { data, isLoading, error } = useBranches({ search: searchTerm });
  const deleteMutation = useDeleteBranch();

  const handleDelete = async (id: string) => {
    if (confirm('Are you sure you want to delete this branch?')) {
      try {
        await deleteMutation.mutateAsync(id);
      } catch (error) {
        console.error('Delete failed:', error);
      }
    }
  };

  if (error) {
    return (
      <Card>
        <CardContent className="p-6">
          <p className="text-red-500">Error loading branches: {error.message}</p>
        </CardContent>
      </Card>
    );
  }

  return (
    <div className="container mx-auto py-6">
      <div className="flex justify-between items-center mb-6">
        <div>
          <h1 className="text-3xl font-bold">Branch Management</h1>
          <p className="text-gray-600">Manage your store branches and locations</p>
        </div>
        <Button onClick={() => setIsCreateDialogOpen(true)}>
          <Plus className="w-4 h-4 mr-2" />
          Add Branch
        </Button>
      </div>

      <Card>
        <CardHeader>
          <div className="flex items-center justify-between">
            <div>
              <CardTitle>Branches</CardTitle>
              <CardDescription>
                {data?.total || 0} branches in the system
              </CardDescription>
            </div>
            <div className="flex items-center space-x-2">
              <div className="relative">
                <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 w-4 h-4" />
                <Input
                  placeholder="Search branches..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  className="pl-10 w-64"
                />
              </div>
            </div>
          </div>
        </CardHeader>
        <CardContent>
          <DataTable
            columns={columns({ onDelete: handleDelete })}
            data={data?.data || []}
            isLoading={isLoading}
          />
        </CardContent>
      </Card>

      <CreateBranchDialog
        open={isCreateDialogOpen}
        onOpenChange={setIsCreateDialogOpen}
      />
    </div>
  );
}
```

### 2. Branch Table Columns

Create `components/branches/branches-columns.tsx`:

```typescript
'use client';

import { ColumnDef } from '@tanstack/react-table';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { MoreHorizontal, Edit, Trash2 } from 'lucide-react';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';
import { Branch } from '@/types/branch';

interface BranchColumnsProps {
  onDelete: (id: string) => void;
}

export function columns({ onDelete }: BranchColumnsProps): ColumnDef<Branch>[] {
  return [
    {
      accessorKey: 'code',
      header: 'Code',
      cell: ({ row }) => (
        <div className="font-mono">{row.getValue('code')}</div>
      ),
    },
    {
      accessorKey: 'name',
      header: 'Name',
      cell: ({ row }) => (
        <div>
          <div className="font-medium">{row.getValue('name')}</div>
          <div className="text-sm text-gray-500">{row.getValue('address')}</div>
        </div>
      ),
    },
    {
      accessorKey: 'status',
      header: 'Status',
      cell: ({ row }) => {
        const status = row.getValue('status');
        return (
          <Badge
            variant={
              status === 'active'
                ? 'default'
                : status === 'inactive'
                ? 'secondary'
                : 'destructive'
            }
          >
            {status}
          </Badge>
        );
      },
    },
    {
      accessorKey: 'taxRate',
      header: 'Tax Rate',
      cell: ({ row }) => {
        const rate = row.getValue('taxRate');
        return <div>{(rate * 100).toFixed(2)}%</div>;
      },
    },
    {
      accessorKey: 'createdAt',
      header: 'Created',
      cell: ({ row }) => {
        const date = new Date(row.getValue('createdAt'));
        return <div>{date.toLocaleDateString()}</div>;
      },
    },
    {
      id: 'actions',
      cell: ({ row }) => (
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <Button variant="ghost" className="h-8 w-8 p-0">
              <span className="sr-only">Open menu</span>
              <MoreHorizontal className="h-4 w-4" />
            </Button>
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end">
            <DropdownMenuLabel>Actions</DropdownMenuLabel>
            <DropdownMenuItem
              onClick={() => console.log('Edit branch:', row.original.id)}
            >
              <Edit className="mr-2 h-4 w-4" />
              Edit
            </DropdownMenuItem>
            <DropdownMenuSeparator />
            <DropdownMenuItem
              onClick={() => onDelete(row.original.id)}
              className="text-red-600"
            >
              <Trash2 className="mr-2 h-4 w-4" />
              Delete
            </DropdownMenuItem>
          </DropdownMenuContent>
        </DropdownMenu>
      ),
    },
  ];
}
```

### 3. Create Branch Dialog

Create `components/branches/create-branch-dialog.tsx`:

```typescript
'use client';

import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
import { useCreateBranch } from '@/hooks/use-branches';
import { CreateBranchRequest } from '@/types/branch';

const createBranchSchema = z.object({
  code: z.string().min(1, 'Branch code is required'),
  name: z.string().min(3, 'Branch name must be at least 3 characters'),
  address: z.string().optional(),
  phone: z.string().optional(),
  email: z.string().email().optional(),
  taxRate: z.number().min(0).max(1),
  status: z.enum(['active', 'inactive', 'suspended']).default('active'),
});

interface CreateBranchDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
}

export function CreateBranchDialog({ open, onOpenChange }: CreateBranchDialogProps) {
  const createMutation = useCreateBranch();

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm<CreateBranchRequest>({
    resolver: zodResolver(createBranchSchema),
    defaultValues: {
      status: 'active',
    },
  });

  const onSubmit = async (data: CreateBranchRequest) => {
    try {
      await createMutation.mutateAsync(data);
      reset();
      onOpenChange(false);
    } catch (error) {
      console.error('Create branch failed:', error);
    }
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-[425px]">
        <DialogHeader>
          <DialogTitle>Create New Branch</DialogTitle>
          <DialogDescription>
            Add a new branch to your system. Fill in the required information.
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label htmlFor="code">Branch Code</Label>
              <Input
                id="code"
                placeholder="BR001"
                {...register('code')}
              />
              {errors.code && (
                <p className="text-sm text-red-500">{errors.code.message}</p>
              )}
            </div>

            <div className="space-y-2">
              <Label htmlFor="name">Branch Name</Label>
              <Input
                id="name"
                placeholder="Main Store"
                {...register('name')}
              />
              {errors.name && (
                <p className="text-sm text-red-500">{errors.name.message}</p>
              )}
            </div>
          </div>

          <div className="space-y-2">
            <Label htmlFor="address">Address</Label>
            <Textarea
              id="address"
              placeholder="123 Main St, City, State 12345"
              {...register('address')}
            />
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label htmlFor="phone">Phone</Label>
              <Input
                id="phone"
                placeholder="+1-555-0123"
                {...register('phone')}
              />
            </div>

            <div className="space-y-2">
              <Label htmlFor="email">Email</Label>
              <Input
                id="email"
                type="email"
                placeholder="branch@arkpos.com"
                {...register('email')}
              />
              {errors.email && (
                <p className="text-sm text-red-500">{errors.email.message}</p>
              )}
            </div>
          </div>

          <div className="space-y-2">
            <Label htmlFor="taxRate">Tax Rate</Label>
            <Input
              id="taxRate"
              type="number"
              step="0.0001"
              min="0"
              max="1"
              placeholder="0.0825"
              {...register('taxRate', { valueAsNumber: true })}
            />
            {errors.taxRate && (
              <p className="text-sm text-red-500">{errors.taxRate.message}</p>
            )}
          </div>

          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => {
                reset();
                onOpenChange(false);
              }}
            >
              Cancel
            </Button>
            <Button type="submit" disabled={isSubmitting}>
              {isSubmitting ? 'Creating...' : 'Create Branch'}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
```

## Run the Application

### 1. Development

```bash
npm run dev
```

### 2. Build for Production

```bash
npm run build
npm start
```

### 3. Environment Variables

Create `.env.local`:

```env
NEXT_PUBLIC_API_URL="http://localhost:8080/api/v1"
NEXT_PUBLIC_APP_URL="http://localhost:3000"
```

## Next Steps

1. **Authentication Testing**: Test login flow with Golang backend
2. **Branch Management**: Create, edit, and delete branches
3. **Permission System**: Implement role-based access control
4. **Real-time Updates**: Add WebSocket connections for live updates
5. **Performance**: Implement virtual scrolling for large datasets
6. **Testing**: Add unit and integration tests
7. **Deployment**: Configure production deployment with Docker

This quick start guide provides the foundation for implementing the authentication and branch management features using Next.js 15, Prisma, and shadcn/ui components. The implementation follows best practices for security, performance, and user experience.