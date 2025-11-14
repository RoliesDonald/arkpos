import { NextRequest, NextResponse } from 'next/server';
import { authApi } from '@/lib/auth';

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const { refreshToken } = body;

    if (!refreshToken) {
      return NextResponse.json(
        {
          success: false,
          error: 'VALIDATION_ERROR',
          message: 'Refresh token is required',
        },
        { status: 400 }
      );
    }

    // Attempt to refresh the token
    const refreshResponse = await authApi.refreshToken();

    if (!refreshResponse) {
      return NextResponse.json(
        {
          success: false,
          error: 'REFRESH_FAILED',
          message: 'Token refresh failed',
        },
        { status: 401 }
      );
    }

    return NextResponse.json({
      success: true,
      data: refreshResponse,
      message: 'Token refreshed successfully',
    });

  } catch (error: unknown) {
    console.error('Refresh token API error:', error);

    const errorMessage = error instanceof Error ? error.message : 'Token refresh failed';
    return NextResponse.json(
      {
        success: false,
        error: 'REFRESH_FAILED',
        message: errorMessage,
      },
      { status: 401 }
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