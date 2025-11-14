import { NextRequest, NextResponse } from 'next/server';
import { authApi } from '@/lib/auth';
import { LoginRequest } from '@/types/auth';

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const { email, password, rememberMe } = body as LoginRequest;

    console.log('Login API attempt:', { email, password: '***', rememberMe });

    // Validate required fields
    if (!email || !password) {
      return NextResponse.json(
        {
          success: false,
          error: 'VALIDATION_ERROR',
          message: 'Email and password are required',
        },
        { status: 400 }
      );
    }

    // Attempt login through backend API
    console.log('Calling authApi.login...');
    const loginResponse = await authApi.login({ email, password, rememberMe });

    console.log('Login response received:', loginResponse ? 'success' : 'failed');

    return NextResponse.json({
      success: true,
      data: loginResponse,
      message: 'Login successful',
    });

  } catch (error: unknown) {
    console.error('Login API error:', error);

    // Create a type guard for error objects
    const isErrorWithCode = (err: unknown): err is { code: string; message?: string } => {
      return typeof err === 'object' && err !== null && 'code' in err;
    };

    // Handle specific error cases
    if (isErrorWithCode(error)) {
      if (error.code === 'INVALID_CREDENTIALS') {
        return NextResponse.json(
          {
            success: false,
            error: 'INVALID_CREDENTIALS',
            message: 'Invalid email or password',
          },
          { status: 401 }
        );
      }

      if (error.code === 'NETWORK_ERROR') {
        return NextResponse.json(
          {
            success: false,
            error: 'NETWORK_ERROR',
            message: 'Network connection failed',
          },
          { status: 503 }
        );
      }
    }

    // Generic error response
    const errorMessage = error instanceof Error ? error.message : 'Login failed. Please try again.';
    return NextResponse.json(
      {
        success: false,
        error: 'LOGIN_FAILED',
        message: errorMessage,
      },
      { status: 500 }
    );
  }
}

// Handle other HTTP methods
export async function GET() {
  return NextResponse.json(
    {
      success: false,
      error: 'METHOD_NOT_ALLOWED',
      message: 'Only POST method is allowed',
    },
    { status: 405 }
  );
}