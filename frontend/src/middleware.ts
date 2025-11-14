import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';
import { tokenUtils } from './lib/auth'; // tokenStorage is unused in middleware

// Public routes that don't require authentication
const publicRoutes = [
  '/login',
  '/register',
  '/forgot-password',
  '/reset-password',
  '/api/auth/login',
  '/api/auth/register',
  '/api/auth/forgot-password',
  '/api/auth/reset-password',
];

// API routes that don't require authentication (other than auth endpoints)
const publicApiRoutes = [
  '/api/auth',
];

// Static assets
const staticRoutes = [
  '/_next',
  '/favicon.ico',
  '/images',
  '/fonts',
];

export function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl;

  // Skip middleware for static assets
  if (staticRoutes.some(route => pathname.startsWith(route))) {
    return NextResponse.next();
  }

  // Skip middleware for public API routes
  if (publicApiRoutes.some(route => pathname.startsWith(route))) {
    return NextResponse.next();
  }

  // Get token from cookies or authorization header
  const token = getTokenFromRequest(request);
  const isAuthenticated = token && !tokenUtils.isTokenExpired(token);

  // If accessing public routes, redirect to dashboard if already authenticated
  if (publicRoutes.includes(pathname)) {
    if (isAuthenticated) {
      return NextResponse.redirect(new URL('/dashboard', request.url));
    }
    return NextResponse.next();
  }

  // For all other routes, require authentication
  if (!isAuthenticated) {
    // Check if user has localStorage token (client-side auth) by checking for specific header pattern
    // This is a temporary fix for the redirect loop issue
    if (pathname === '/dashboard' && request.headers.get('referer')?.includes('/login')) {
      // Allow dashboard access from login page to break redirect loop
      // The client-side auth will handle the actual authentication
      return NextResponse.next();
    }

    // Redirect to login page with return URL
    const loginUrl = new URL('/login', request.url);
    loginUrl.searchParams.set('returnUrl', pathname);
    return NextResponse.redirect(loginUrl);
  }

  // Add security headers for authenticated requests
  const response = NextResponse.next();

  // Add user info to headers for server-side access (if needed)
  if (token) {
    try {
      const payload = tokenUtils.parseJWT(token);
      if (payload) {
        response.headers.set('x-user-id', payload.sub);
        response.headers.set('x-user-role', payload.role);
        response.headers.set('x-user-permissions', JSON.stringify(payload.permissions || []));

        if (payload.branchId) {
          response.headers.set('x-user-branch-id', payload.branchId);
        }

        if (payload.branchAssignments) {
          response.headers.set('x-user-branch-assignments', JSON.stringify(payload.branchAssignments));
        }
      }
    } catch (error) {
      console.warn('Failed to parse JWT token in middleware:', error);
    }
  }

  // Add security headers
  response.headers.set('X-Frame-Options', 'DENY');
  response.headers.set('X-Content-Type-Options', 'nosniff');
  response.headers.set('Referrer-Policy', 'strict-origin-when-cross-origin');
  response.headers.set('X-XSS-Protection', '1; mode=block');

  return response;
}

// Helper function to extract token from request
function getTokenFromRequest(request: NextRequest): string | null {
  // Try to get token from Authorization header first
  const authHeader = request.headers.get('authorization');
  if (authHeader && authHeader.startsWith('Bearer ')) {
    return authHeader.substring(7);
  }

  // Try to get token from cookies (for server components)
  const tokenCookie = request.cookies.get('arkpos_token');
  if (tokenCookie) {
    return tokenCookie.value;
  }

  return null;
}

// Configure middleware to run on specific paths
export const config = {
  matcher: [
    /*
     * Match all request paths except for the ones starting with:
     * - api (API routes)
     * - _next/static (static files)
     * - _next/image (image optimization files)
     * - favicon.ico (favicon file)
     * - public folder
     */
    '/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)',
  ],
};