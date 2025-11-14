import { LoginRequest, LoginResponse, RefreshTokenResponse, UserSession } from '@/types/auth'; // RefreshTokenRequest is unused
import { ApiResponse } from '@/types/api';
import { createAuthError } from './auth-errors';

// Token storage keys
const TOKEN_KEY = 'arkpos_token';
const REFRESH_TOKEN_KEY = 'arkpos_refresh_token';
const USER_SESSION_KEY = 'arkpos_user_session';

// API base URL from environment
// Use server-side variable for server components, client-side for browser
const API_BASE_URL = process.env.API_URL || process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8080';

// Token storage utilities
export const tokenStorage = {
  // Get access token
  getAccessToken: (): string | null => {
    if (typeof window === 'undefined') return null;
    return localStorage.getItem(TOKEN_KEY) || null;
  },

  // Set access token
  setAccessToken: (token: string): void => {
    if (typeof window === 'undefined') return;
    localStorage.setItem(TOKEN_KEY, token);
    // Also set cookie for middleware access
    document.cookie = `${TOKEN_KEY}=${token}; path=/; max-age=${7 * 24 * 60 * 60}; samesite=strict`;
  },

  // Get refresh token
  getRefreshToken: (): string | null => {
    if (typeof window === 'undefined') return null;
    return localStorage.getItem(REFRESH_TOKEN_KEY) || null;
  },

  // Set refresh token
  setRefreshToken: (refreshToken: string): void => {
    if (typeof window === 'undefined') return;
    localStorage.setItem(REFRESH_TOKEN_KEY, refreshToken);
    // Also set cookie for middleware access
    document.cookie = `${REFRESH_TOKEN_KEY}=${refreshToken}; path=/; max-age=${7 * 24 * 60 * 60}; samesite=strict`;
  },

  // Clear all tokens
  clearTokens: (): void => {
    if (typeof window === 'undefined') return;
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(REFRESH_TOKEN_KEY);
    localStorage.removeItem(USER_SESSION_KEY);
    // Also clear cookies
    document.cookie = `${TOKEN_KEY}=; path=/; expires=Thu, 01 Jan 1970 00:00:01 GMT`;
    document.cookie = `${REFRESH_TOKEN_KEY}=; path=/; expires=Thu, 01 Jan 1970 00:00:01 GMT`;
  },

  // Store user session
  setUserSession: (session: UserSession): void => {
    if (typeof window === 'undefined') return;
    localStorage.setItem(USER_SESSION_KEY, JSON.stringify(session));
  },

  // Get user session
  getUserSession: (): UserSession | null => {
    if (typeof window === 'undefined') return null;
    const sessionStr = localStorage.getItem(USER_SESSION_KEY);
    if (!sessionStr) return null;

    try {
      const session = JSON.parse(sessionStr);
      // Check if token is expired
      if (new Date(session.tokenExpiresAt) <= new Date()) {
        tokenStorage.clearTokens();
        return null;
      }
      return session;
    } catch {
      tokenStorage.clearTokens();
      return null;
    }
  },
};

// Token validation utilities
export const tokenUtils = {
  // Parse JWT token payload
  parseJWT: (token: string): any => {
    try {
      const base64Url = token.split('.')[1];
      if (!base64Url) return null;
      const base64 = base64Url.replace(/-/g, '+').replace(/_/g, '/');
      const jsonPayload = decodeURIComponent(
        atob(base64)
          .split('')
          .map((c) => '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2))
          .join('')
      );
      return JSON.parse(jsonPayload);
    } catch {
      return null;
    }
  },

  // Check if token is expired
  isTokenExpired: (token: string): boolean => {
    try {
      const payload = tokenUtils.parseJWT(token);
      if (!payload || !payload.exp) return true;
      return Date.now() >= payload.exp * 1000;
    } catch {
      return true;
    }
  },

  // Get time until token expires (in milliseconds)
  getTokenExpiryTime: (token: string): number => {
    try {
      const payload = tokenUtils.parseJWT(token);
      if (!payload || !payload.exp) return 0;
      return payload.exp * 1000 - Date.now();
    } catch {
      return 0;
    }
  },

  // Check if token will expire within given time (in milliseconds)
  willTokenExpireSoon: (token: string, withinMs: number = 5 * 60 * 1000): boolean => {
    const expiryTime = tokenUtils.getTokenExpiryTime(token);
    return expiryTime <= withinMs;
  },

  // Refresh access token (to be extended later)
  refreshAccessToken: async (): Promise<boolean> => {
    const refreshToken = tokenStorage.getRefreshToken();
    if (!refreshToken) return false;

    try {
      const response = await fetch(`${API_BASE_URL}/api/v1/auth/refresh`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ refreshToken }),
      });

      if (!response.ok) {
        return false;
      }

      const data = await response.json();

      if (!data.success) {
        return false;
      }

      const refreshData: RefreshTokenResponse = data.data;
      tokenStorage.setAccessToken(refreshData.access_token);

      return true;
    } catch {
      tokenStorage.clearTokens();
      return false;
    }
  },
};

// HTTP client with authentication
export const authHttpClient = {
  // Make authenticated API request
  async request<T>(endpoint: string, options: RequestInit = {}): Promise<ApiResponse<T>> {
    const token = tokenStorage.getAccessToken();
    const refreshToken = tokenStorage.getRefreshToken();

    const headers: Record<string, string> = {
      'Content-Type': 'application/json',
      ...options.headers as Record<string, string>,
    };

    // Add authorization header if token exists
    if (token) {
      headers.Authorization = `Bearer ${token}`;
    }

    // Build full URL
    const url = endpoint.startsWith('http') ? endpoint : `${API_BASE_URL}${endpoint}`;

    console.log('Final request URL:', url);

    try {
      // Add timeout and retry logic for better reliability
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 10000); // 10 second timeout

      const response = await fetch(url, {
        ...options,
        headers,
        signal: controller.signal,
      });

      clearTimeout(timeoutId);

      // Handle 401 Unauthorized - try refresh token
      if (response.status === 401 && refreshToken) {
        const refreshed = await tokenUtils.refreshAccessToken();
        if (refreshed) {
          // Retry the original request with new token
          const newToken = tokenStorage.getAccessToken();
          if (newToken) {
            headers.Authorization = `Bearer ${newToken}`;
            return authHttpClient.request<T>(endpoint, { ...options, headers });
          }
        }
      }

      if (!response.ok) {
        console.log('Response status:', response.status);
        console.log('Response headers:', Object.fromEntries(response.headers.entries()));

        let errorData;
        try {
          errorData = await response.json();
          console.log('Error response data:', errorData);
        } catch (parseError) {
          console.log('Failed to parse error response as JSON:', parseError);
          const responseText = await response.text();
          console.log('Response text:', responseText);
          errorData = { rawResponse: responseText };
        }

        throw createAuthError(
          errorData.error || 'HTTP_ERROR',
          errorData.message || `HTTP ${response.status}: ${response.statusText}`,
          errorData
        );
      }

      return await response.json();
    } catch (error) {
      // Re-throw if it's already our AuthError
      if (error && typeof error === 'object' && 'code' in error) {
        throw error;
      }

      // Handle network errors
      if (error instanceof TypeError) {
        throw createAuthError(
          'NETWORK_ERROR',
          'Network connection error. Please check your internet connection.',
          { originalError: error.message }
        );
      }

      throw createAuthError(
        'UNKNOWN_ERROR',
        'An unexpected error occurred.',
        { originalError: error }
      );
    }
  },

  // GET request
  async get<T>(endpoint: string): Promise<ApiResponse<T>> {
    return this.request<T>(endpoint, { method: 'GET' });
  },

  // POST request
  async post<T>(endpoint: string, data?: any): Promise<ApiResponse<T>> {
    return this.request<T>(endpoint, {
      method: 'POST',
      body: data ? JSON.stringify(data) : undefined,
    });
  },

  // PUT request
  async put<T>(endpoint: string, data?: any): Promise<ApiResponse<T>> {
    return this.request<T>(endpoint, {
      method: 'PUT',
      body: data ? JSON.stringify(data) : undefined,
    });
  },

  // DELETE request
  async delete<T>(endpoint: string): Promise<ApiResponse<T>> {
    return this.request<T>(endpoint, { method: 'DELETE' });
  },
};

// Authentication API functions
export const authApi = {
  // Login with credentials
  async login(credentials: LoginRequest): Promise<LoginResponse> {
    try {
      console.log('Auth API Base URL:', API_BASE_URL);
      console.log('Attempting login to endpoint: /api/v1/auth/login');
      console.log('Login credentials:', { email: credentials.email, password: '***' });

      const response = await authHttpClient.post<LoginResponse>('/api/v1/auth/login', credentials);

      console.log('API Response:', response);
      console.log('Response success:', response.success);
      console.log('Response data:', response.data);

      if (!response.success || !response.data) {
        console.error('Login failed - Response validation:', { success: response.success, data: !!response.data, error: response.error });
        throw createAuthError(
          'LOGIN_FAILED',
          response.error || 'Login failed'
        );
      }

      const loginData = response.data;

      // Store tokens and session
      tokenStorage.setAccessToken(loginData.access_token);
      tokenStorage.setRefreshToken(loginData.refresh_token);

      // Create user session
      const userSession: UserSession = {
        ...loginData.user,
        token: loginData.access_token,
        tokenExpiresAt: new Date(loginData.expires_at * 1000).toISOString(),
      };

      console.log('Auth API - Created user session:', userSession);
      console.log('Auth API - Setting user session in storage...');
      tokenStorage.setUserSession(userSession);
      console.log('Auth API - User session stored successfully');

      return loginData;
    } catch (error) {
      // Re-throw if it's already our AuthError
      if (error && typeof error === 'object' && 'code' in error) {
        throw error;
      }

      throw createAuthError(
        'LOGIN_ERROR',
        'Failed to login. Please try again.',
        { originalError: error }
      );
    }
  },

  // Logout current user
  async logout(): Promise<void> {
    try {
      // Call logout endpoint to invalidate token on server
      await authHttpClient.post('/api/v1/auth/logout');
    } catch (error) {
      // Continue with local logout even if server call fails
      console.warn('Logout API call failed:', error);
    } finally {
      // Clear local storage
      tokenStorage.clearTokens();
    }
  },

  // Refresh access token
  async refreshToken(): Promise<RefreshTokenResponse | null> {
    const refreshToken = tokenStorage.getRefreshToken();
    if (!refreshToken) {
      return null;
    }

    try {
      const response = await fetch(`${API_BASE_URL}/api/v1/auth/refresh`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ refreshToken }),
      });

      if (!response.ok) {
        throw new Error('Token refresh failed');
      }

      const data = await response.json();

      if (!data.success) {
        throw new Error(data.message || 'Token refresh failed');
      }

      const refreshData: RefreshTokenResponse = data.data;
      tokenStorage.setAccessToken(refreshData.access_token);

      return refreshData;
    } catch {
      // Refresh failed, clear tokens
      tokenStorage.clearTokens();
      return null;
    }
  },

  // Check if user is authenticated
  isAuthenticated(): boolean {
    const token = tokenStorage.getAccessToken();
    const session = tokenStorage.getUserSession();

    if (!token || !session) {
      return false;
    }

    return !tokenUtils.isTokenExpired(token);
  },

  // Get current user session
  getCurrentUser(): UserSession | null {
    return tokenStorage.getUserSession();
  },
};

export default authApi;