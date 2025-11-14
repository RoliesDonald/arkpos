import { NextResponse } from 'next/server';
import { authApi } from '@/lib/auth';

export async function POST() {
  try {
    // Call logout through auth API
    await authApi.logout();

    return NextResponse.json({
      success: true,
      message: 'Logout successful',
    });

  } catch (error: unknown) {
    console.error('Logout API error:', error);

    // Even if logout fails on server, we want to return success
    // because the client-side logout will clear local storage anyway
    const errorMessage = error instanceof Error ? error.message : 'Logout completed with warnings';
    return NextResponse.json({
      success: true,
      message: 'Logout completed',
      warning: errorMessage,
    });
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