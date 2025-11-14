'use client';

import { useCallback } from 'react';
import { useAuth } from '@/contexts/auth-context';
import { LoginRequest } from '@/types/auth';

// Custom hook for authentication operations
export function useAuthActions() {
  const {
    user,
    isAuthenticated,
    isLoading,
    login,
    logout,
    refreshToken,
    hasPermission,
    hasBranchAccess,
  } = useAuth();

  // Enhanced login with error handling
  const handleLogin = useCallback(async (credentials: LoginRequest) => {
    try {
      await login(credentials);
      return { success: true };
    } catch (error: any) {
      return {
        success: false,
        error: error.message || 'Login failed. Please try again.',
        code: error.code || 'LOGIN_ERROR',
      };
    }
  }, [login]);

  // Enhanced logout with error handling
  const handleLogout = useCallback(async () => {
    try {
      await logout();
      return { success: true };
    } catch (error: any) {
      // Even if logout API fails, we still want to clear local state
      return {
        success: true, // Always success from user perspective
        warning: error.message || 'Logout completed with warnings.',
      };
    }
  }, [logout]);

  // Helper to get role name from object or string
  const getRoleName = (role: any) => {
    if (typeof role === 'string') return role;
    if (typeof role === 'object' && role?.name) return role.name;
    return role;
  };

  const userRole = getRoleName(user?.role);

  // Check if user is super admin
  const isSuperAdmin = useCallback(() => {
    return userRole === 'super_admin';
  }, [userRole]);

  // Check if user has admin privileges (super admin or admin)
  const isAdmin = useCallback(() => {
    return userRole === 'super_admin' || userRole === 'admin';
  }, [userRole]);

  // Get user display name
  const getUserDisplayName = useCallback(() => {
    if (!user) return 'Unknown User';

    if (user.firstName && user.lastName) {
      return `${user.firstName} ${user.lastName}`;
    }

    return user.username;
  }, [user]);

  // Get user initials for avatar
  const getUserInitials = useCallback(() => {
    if (!user) return 'U';

    if (user.firstName && user.lastName) {
      return `${user.firstName[0]}${user.lastName[0]}`.toUpperCase();
    }

    return user.username.slice(0, 2).toUpperCase();
  }, [user]);

  // Check if user's session is about to expire
  const isSessionExpiringSoon = useCallback((withinMinutes: number = 5) => {
    if (!user?.tokenExpiresAt) return false;

    const expiryTime = new Date(user.tokenExpiresAt).getTime();
    const now = new Date().getTime();
    const withinMs = withinMinutes * 60 * 1000;

    return expiryTime - now <= withinMs;
  }, [user]);

  // Force refresh token
  const forceRefreshToken = useCallback(async () => {
    try {
      await refreshToken();
      return { success: true };
    } catch (error: any) {
      return {
        success: false,
        error: error.message || 'Token refresh failed.',
      };
    }
  }, [refreshToken]);

  return {
    // State
    user,
    isAuthenticated,
    isLoading,

    // Actions
    login: handleLogin,
    logout: handleLogout,
    refreshToken: forceRefreshToken,

    // Permission checks
    hasPermission,
    hasBranchAccess,
    isSuperAdmin,
    isAdmin,

    // User info helpers
    getUserDisplayName,
    getUserInitials,
    isSessionExpiringSoon,

    // Role check
    userRole: user?.role || null,
  };
}

export default useAuthActions;