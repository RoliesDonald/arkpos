import { AuthError, AuthErrorCode } from '@/types/auth';

// AuthError class implementation
export class AuthErrorImplementation extends Error {
  constructor(
    public code: AuthErrorCode,
    message: string,
    public details?: Record<string, any>
  ) {
    super(message);
    this.name = 'AuthError';
  }
}

// Create a function to generate AuthError instances
export function createAuthError(
  code: AuthErrorCode,
  message: string,
  details?: Record<string, any>
): AuthError {
  return new AuthErrorImplementation(code, message, details) as AuthError;
}