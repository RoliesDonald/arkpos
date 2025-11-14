import { ApiRequestConfig, ApiClientConfig, ApiResponse, ApiError, NetworkError } from '@/types/api';
import { authHttpClient } from './auth';

// API client configuration
const apiConfig: ApiClientConfig = {
  baseURL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8080',
  timeout: 10000, // 10 seconds
  retries: 3,
  retryDelay: 1000, // 1 second
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  },
};

// Error classification utility
export function classifyError(error: unknown): ApiError | NetworkError {
  if (error && typeof error === 'object') {
    if ('code' in error && typeof error.code === 'string') {
      return error as ApiError;
    }
  }

  if (error instanceof Error) {
    if (error.message.includes('timeout') || error.message.includes('TIMEOUT')) {
      return { type: 'timeout', message: error.message };
    }

    if (error.message.includes('fetch') || error.message.includes('network')) {
      return { type: 'offline', message: 'Network connection error' };
    }

    if (error.message.includes('Failed to fetch')) {
      return { type: 'offline', message: 'Network connection lost. Please check your internet connection.' };
    }
  }

  return { type: 'unknown', message: 'An unexpected error occurred.' };
}

// Get user-friendly error message
export function getErrorMessage(error: ApiError | NetworkError): string {
  // Check if it's a NetworkError (has type property)
  if ('type' in error) {
    switch (error.type) {
      case 'timeout':
        return 'Request timed out. Please try again.';
      case 'offline':
        return 'Network connection lost. Please check your internet connection.';
      case 'server_error':
        return 'Server is currently unavailable. Please try again later.';
      case 'unknown':
        return error.message || 'An unexpected error occurred.';
    }
  }

  // It's an ApiError
  return error.message || 'An unexpected error occurred.';
}

// Main API client
export const apiClient = {
  // Generic request method
  async request<T>(endpoint: string, options: ApiRequestConfig = {}): Promise<ApiResponse<T>> {
    const { method = 'GET', headers = {}, body, params } = options;

    // Build URL with parameters
    let finalUrl = endpoint.startsWith('http') ? endpoint : `${apiConfig.baseURL}${endpoint}`;

    if (params) {
      const searchParams = new URLSearchParams();
      Object.entries(params).forEach(([key, value]) => {
        if (value !== undefined && value !== null) {
          searchParams.append(key, String(value));
        }
      });
      const paramString = searchParams.toString();
      if (paramString) {
        finalUrl += (finalUrl.includes('?') ? '&' : '?') + paramString;
      }
    }

    // Setup request options
    const requestOptions: RequestInit = {
      method,
      headers: {
        ...apiConfig.headers,
        ...headers,
      },
    };

    // Add body for non-GET requests
    if (body && method !== 'GET') {
      if (typeof body === 'object') {
        requestOptions.body = JSON.stringify(body);
      } else {
        requestOptions.body = body;
      }
    }

    // Use authHttpClient for authenticated requests
    try {
      const response = await authHttpClient.request<T>(finalUrl, requestOptions);
      return response;
    } catch (error) {
      const classifiedError = classifyError(error);

      // Return error in API response format
      return {
        success: false,
        error: ('type' in classifiedError && classifiedError.type === 'server_error') ? 'SERVER_ERROR' : 'REQUEST_ERROR',
        message: getErrorMessage(classifiedError),
      };
    }
  },

  // GET request
  async get<T>(endpoint: string, params?: Record<string, any>): Promise<ApiResponse<T>> {
    return this.request<T>(endpoint, { method: 'GET', params });
  },

  // POST request
  async post<T>(endpoint: string, data?: any, options: Partial<ApiRequestConfig> = {}): Promise<ApiResponse<T>> {
    return this.request<T>(endpoint, { method: 'POST', body: data, ...options });
  },

  // PUT request
  async put<T>(endpoint: string, data?: any, options: Partial<ApiRequestConfig> = {}): Promise<ApiResponse<T>> {
    return this.request<T>(endpoint, { method: 'PUT', body: data, ...options });
  },

  // PATCH request
  async patch<T>(endpoint: string, data?: any, options: Partial<ApiRequestConfig> = {}): Promise<ApiResponse<T>> {
    return this.request<T>(endpoint, { method: 'PATCH', body: data, ...options });
  },

  // DELETE request
  async delete<T>(endpoint: string, options: Partial<ApiRequestConfig> = {}): Promise<ApiResponse<T>> {
    return this.request<T>(endpoint, { method: 'DELETE', ...options });
  },

  // Upload file
  async upload<T>(endpoint: string, file: File, additionalData?: Record<string, any>): Promise<ApiResponse<T>> {
    const formData = new FormData();
    formData.append('file', file);

    if (additionalData) {
      Object.entries(additionalData).forEach(([key, value]) => {
        formData.append(key, String(value));
      });
    }

    return this.request<T>(endpoint, {
      method: 'POST',
      body: formData,
      headers: {
        // Remove Content-Type to let browser set it with boundary for FormData
        'Content-Type': undefined as any,
      },
    });
  },

  // Download file
  async download(endpoint: string, filename?: string): Promise<void> {
    try {
      const response = await authHttpClient.request(endpoint, { method: 'GET' });

      // Create blob from response
      const blob = new Blob([response as any]);
      const downloadUrl = window.URL.createObjectURL(blob);

      // Create temporary link element
      const link = document.createElement('a');
      link.href = downloadUrl;
      link.download = filename || 'download';
      document.body.appendChild(link);

      // Trigger download
      link.click();

      // Cleanup
      document.body.removeChild(link);
      window.URL.revokeObjectURL(downloadUrl);
    } catch {
      throw new Error('Download failed');
    }
  },
};

// API endpoint builders
export const endpoints = {
  // Authentication endpoints
  auth: {
    login: '/api/v1/auth/login',
    logout: '/api/v1/auth/logout',
    refresh: '/api/v1/auth/refresh',
    me: '/api/v1/auth/me',
  },

  // Branch management endpoints
  branches: {
    list: '/api/v1/branches',
    create: '/api/v1/branches',
    get: (id: string) => `/api/v1/branches/${id}`,
    update: (id: string) => `/api/v1/branches/${id}`,
    delete: (id: string) => `/api/v1/branches/${id}`,
  },

  // User management endpoints
  users: {
    list: '/users',
    create: '/users',
    get: (id: string) => `/users/${id}`,
    update: (id: string) => `/users/${id}`,
    delete: (id: string) => `/users/${id}`,
  },

  // Reports endpoints
  reports: {
    sales: '/reports/sales',
    inventory: '/reports/inventory',
    financial: '/reports/financial',
  },
};

export default apiClient;