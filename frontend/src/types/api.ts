// Standard API response wrapper
export interface ApiResponse<T = any> {
  success: boolean;
  data?: T;
  error?: string;
  message?: string;
  errors?: Record<string, string[]>;
}

// Error response from backend
export interface ErrorResponse {
  error: string;
  message: string;
  details?: Record<string, any>;
  timestamp: string;
  path: string;
}

// Success response with data
export interface SuccessResponse<T> {
  success: true;
  data: T;
  message: string;
  timestamp: string;
}

// API request configuration
export interface ApiRequestConfig {
  method?: 'GET' | 'POST' | 'PUT' | 'DELETE' | 'PATCH';
  headers?: Record<string, string>;
  body?: any;
  params?: Record<string, any>;
  timeout?: number;
  retries?: number;
}

// API client configuration
export interface ApiClientConfig {
  baseURL: string;
  timeout: number;
  retries: number;
  retryDelay: number;
  headers: Record<string, string>;
}

// Pagination parameters
export interface PaginationParams {
  page?: number;
  limit?: number;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

// Paginated response
export interface PaginatedResponse<T> {
  data: T[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
  hasNextPage: boolean;
  hasPrevPage: boolean;
}

// API error types
export interface ApiError {
  code: string;
  message: string;
  details?: Record<string, any>;
  statusCode?: number;
  timestamp?: string;
}

// Network error types
export interface NetworkError {
  type: 'timeout' | 'offline' | 'server_error' | 'unknown';
  message: string;
  statusCode?: number;
}

// Request state for React Query
export interface RequestState<T> {
  data: T | null;
  isLoading: boolean;
  error: string | null;
  refetch: () => void;
  invalidate: () => void;
}