'use client';

import React, { createContext, useContext, useEffect, useState, ReactNode } from 'react';
import { UserSession, LoginRequest, AuthContextState } from '@/types/auth';
import { authApi, tokenStorage, tokenUtils } from '@/lib/auth';

// Create the authentication context
const AuthContext = createContext<AuthContextState | undefined>(undefined);

// Auth provider props
interface AuthProviderProps {
  children: ReactNode;
}

// Authentication provider component
export function AuthProvider({ children }: AuthProviderProps) {
  const [user, setUser] = useState<UserSession | null>(null);
  const [isLoading, setIsLoading] = useState(true);

  // Initialize authentication state
  useEffect(() => {
    const initAuth = async () => {
      try {
        const session = tokenStorage.getUserSession();
        if (session) {
          setUser(session);
          // Ensure cookies are set for middleware compatibility
          const token = tokenStorage.getAccessToken();
          const refreshToken = tokenStorage.getRefreshToken();
          if (token) {
            document.cookie = `arkpos_token=${token}; path=/; max-age=${7 * 24 * 60 * 60}; samesite=strict`;
          }
          if (refreshToken) {
            document.cookie = `arkpos_refresh_token=${refreshToken}; path=/; max-age=${7 * 24 * 60 * 60}; samesite=strict`;
          }
        }
      } catch (error) {
        console.error('Failed to initialize auth:', error);
        // Clear any invalid session data
        tokenStorage.clearTokens();
      } finally {
        setIsLoading(false);
      }
    };

    initAuth();
  }, []);

  // Login function
  const login = async (credentials: LoginRequest): Promise<void> => {
    setIsLoading(true);
    try {
      console.log('AuthContext - Attempting login with credentials:', { email: credentials.email, password: '***' });
      await authApi.login(credentials);
      console.log('AuthContext - Login API call completed');

      const userSession = tokenStorage.getUserSession();
      console.log('AuthContext - User session from storage:', userSession);

      if (userSession) {
        console.log('AuthContext - Setting user in state:', userSession);
        setUser(userSession);
      } else {
        console.error('AuthContext - Failed to create user session after login');
        throw new Error('Failed to create user session after login');
      }
    } catch (error) {
      console.error('AuthContext - Login failed:', error);
      // Clear any partial session data
      tokenStorage.clearTokens();
      setUser(null);
      throw error;
    } finally {
      setIsLoading(false);
    }
  };

  // Logout function
  const logout = async (): Promise<void> => {
    setIsLoading(true);
    try {
      await authApi.logout();
    } catch (error) {
      console.warn('Logout API call failed:', error);
    } finally {
      setUser(null);
      setIsLoading(false);
    }
  };

  // Refresh token function
  const refreshToken = async (): Promise<void> => {
    try {
      const refreshResponse = await authApi.refreshToken();
      if (refreshResponse) {
        const userSession = tokenStorage.getUserSession();
        if (userSession) {
          setUser(userSession);
        }
      } else {
        // Refresh failed, logout user
        await logout();
      }
    } catch (error) {
      console.error('Token refresh failed:', error);
      await logout();
    }
  };

  // Check if user has specific permission
  const hasPermission = (permission: string): boolean => {
    if (!user) return false;

    // Super admins have all permissions
    if (user.role?.name === 'super_admin' || user.role === 'super_admin') return true;

    return user.permissions.includes(permission);
  };

  // Check if user has access to specific branch
  const hasBranchAccess = (branchId: string): boolean => {
    if (!user) return false;

    // Super admins have access to all branches
    if (user.role?.name === 'super_admin' || user.role === 'super_admin') return true;

    // Check if branch is assigned to user
    return user.branchAssignments.includes(branchId) || user.branchId === branchId;
  };

  // Auto-refresh token before expiry
  useEffect(() => {
    if (!user) return;

    const token = tokenStorage.getAccessToken();
    if (!token) return;

    const checkTokenExpiry = () => {
      const expiryTime = tokenUtils.getTokenExpiryTime(token);
      if (expiryTime && expiryTime <= 5 * 60 * 1000) { // 5 minutes
        refreshToken();
      }
    };

    // Check token expiry every minute
    const interval = setInterval(checkTokenExpiry, 60 * 1000);

    return () => clearInterval(interval);
  }, [user, refreshToken]);

  // Handle visibility change (when user returns to tab)
  useEffect(() => {
    const handleVisibilityChange = () => {
      if (!document.hidden && user) {
        const token = tokenStorage.getAccessToken();
        if (token && tokenUtils.isTokenExpired(token)) {
          refreshToken();
        }
      }
    };

    document.addEventListener('visibilitychange', handleVisibilityChange);
    return () => document.removeEventListener('visibilitychange', handleVisibilityChange);
  }, [user, refreshToken]);

  const value: AuthContextState = {
    user,
    isAuthenticated: !!user,
    isLoading,
    login,
    logout,
    refreshToken,
    hasPermission,
    hasBranchAccess,
  };

  return (
    <AuthContext.Provider value={value}>
      {children}
    </AuthContext.Provider>
  );
}

// Hook to use authentication context
export function useAuth(): AuthContextState {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
}

// HOC to protect routes that require authentication
export function withAuth<P extends object>(Component: React.ComponentType<P>) {
  return function AuthenticatedComponent(props: P) {
    const { isAuthenticated, isLoading } = useAuth();

    if (isLoading) {
      return (
        <div className="min-h-screen flex items-center justify-center">
          <div className="text-center">
            <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary mx-auto"></div>
            <p className="mt-2 text-muted-foreground">Loading...</p>
          </div>
        </div>
      );
    }

    if (!isAuthenticated) {
      // Redirect to login page will be handled by middleware
      return (
        <div className="min-h-screen flex items-center justify-center">
          <div className="text-center">
            <p className="text-muted-foreground">Redirecting to login...</p>
          </div>
        </div>
      );
    }

    return <Component {...props} />;
  };
}

export default AuthProvider;