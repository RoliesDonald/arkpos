'use client';

import React, { useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { LoginForm } from '@/components/forms/LoginForm';
import { useAuth } from '@/contexts/auth-context';
import { Building2, Lock } from 'lucide-react';

export default function LoginPage() {
  const router = useRouter();
  const { isAuthenticated, isLoading } = useAuth();

  // Redirect to dashboard if already authenticated
  useEffect(() => {
    console.log('LoginPage - useEffect', { isLoading, isAuthenticated });
    if (!isLoading && isAuthenticated) {
      console.log('LoginPage - Already authenticated, redirecting to dashboard');
      router.push('/dashboard');
    }
  }, [isAuthenticated, isLoading, router]);

  // Show loading state while checking authentication
  if (isLoading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-background">
        <div className="text-center space-y-4">
          <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary mx-auto"></div>
          <p className="text-muted-foreground">Checking authentication...</p>
        </div>
      </div>
    );
  }

  // If already authenticated, show nothing (will redirect)
  if (isAuthenticated) {
    return null;
  }

  const handleLoginSuccess = () => {
    console.log('LoginPage - handleLoginSuccess called, redirecting to dashboard');
    router.push('/dashboard');
  };

  const handleLoginError = (error: string) => {
    console.error('Login failed:', error);
    // Error is already displayed in the form component
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-slate-50 to-slate-100 dark:from-slate-900 dark:to-slate-800 p-4">
      <div className="w-full max-w-md space-y-8">
        {/* Logo and Header */}
        <div className="text-center space-y-2">
          <div className="mx-auto w-16 h-16 bg-primary rounded-lg flex items-center justify-center mb-4">
            <Building2 className="h-8 w-8 text-primary-foreground" />
          </div>
          <h1 className="text-3xl font-bold text-foreground">ARKPOS</h1>
          <p className="text-lg text-muted-foreground">Admin Dashboard</p>
          <div className="flex items-center justify-center space-x-2 text-sm text-muted-foreground">
            <Lock className="h-4 w-4" />
            <span>Secure Sign In</span>
          </div>
        </div>

        {/* Login Form */}
        <LoginForm
          onSuccess={handleLoginSuccess}
          onError={handleLoginError}
          className="shadow-xl border-0 bg-background/95 backdrop-blur-sm"
        />

        {/* Footer */}
        <div className="text-center space-y-2 text-xs text-muted-foreground">
          <p>
            By signing in, you agree to our{' '}
            <a href="#" className="underline hover:text-foreground">
              Terms of Service
            </a>{' '}
            and{' '}
            <a href="#" className="underline hover:text-foreground">
              Privacy Policy
            </a>
          </p>
          <p>© 2024 ARKPOS. All rights reserved.</p>
        </div>
      </div>

      {/* Background decoration */}
      <div className="fixed inset-0 -z-10 overflow-hidden">
        <div className="absolute -top-1/2 -right-1/2 w-full h-full bg-primary/5 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-1/2 -left-1/2 w-full h-full bg-primary/5 rounded-full blur-3xl"></div>
      </div>
    </div>
  );
}
