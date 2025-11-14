// User authentication session
export interface UserSession {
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
export type UserRole =
  | 'super_admin'      // Can access all branches and all features
  | 'admin'            // Can manage assigned branches
  | 'accountant'       // Financial reporting and accounting
  | 'store_manager'    // Single branch management
  | 'warehouse_manager' // Warehouse operations
  | 'cashier';         // POS operations

// Login request payload
export interface LoginRequest {
  email: string;
  password: string;
  rememberMe?: boolean;
}

// Login response from backend
export interface LoginResponse {
  user: Omit<UserSession, 'token' | 'tokenExpiresAt'>;
  access_token: string;
  refresh_token: string;
  expires_at: number;
  token_type: 'Bearer';
}

// Session refresh request
export interface RefreshTokenRequest {
  refreshToken: string;
}

// Session refresh response
export interface RefreshTokenResponse {
  access_token: string;
  refresh_token: string;
  expires_at: number;
  token_type: 'Bearer';
}

// Authentication context state
export interface AuthContextState {
  user: UserSession | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  login: (credentials: LoginRequest) => Promise<void>;
  logout: () => Promise<void>;
  refreshToken: () => Promise<void>;
  hasPermission: (permission: string) => boolean;
  hasBranchAccess: (branchId: string) => boolean;
}

// JWT token payload
export interface JWTPayload {
  sub: string; // user id
  username: string;
  email: string;
  role: UserRole;
  permissions: string[];
  branchId?: string;
  branchAssignments: string[];
  iat: number; // issued at
  exp: number; // expiration
}

// Authentication error types
export interface AuthError extends Error {
  code: AuthErrorCode;
  message: string;
  details?: Record<string, any>;
}

// Common authentication error codes
export const AUTH_ERROR_CODES = {
  INVALID_CREDENTIALS: 'INVALID_CREDENTIALS',
  TOKEN_EXPIRED: 'TOKEN_EXPIRED',
  TOKEN_INVALID: 'TOKEN_INVALID',
  NETWORK_ERROR: 'NETWORK_ERROR',
  UNAUTHORIZED: 'UNAUTHORIZED',
  FORBIDDEN: 'FORBIDDEN',
  SERVER_ERROR: 'SERVER_ERROR',
  VALIDATION_ERROR: 'VALIDATION_ERROR',
  HTTP_ERROR: 'HTTP_ERROR',
  UNKNOWN_ERROR: 'UNKNOWN_ERROR',
  LOGIN_FAILED: 'LOGIN_FAILED',
  LOGIN_ERROR: 'LOGIN_ERROR',
} as const;

export type AuthErrorCode = typeof AUTH_ERROR_CODES[keyof typeof AUTH_ERROR_CODES];