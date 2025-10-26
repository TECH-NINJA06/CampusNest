// middleware.ts
import { NextResponse } from 'next/server'
import type { NextRequest } from 'next/server'

// 1. Define the public and protected routes
const protectedRoutes = ['/admin/:path*', '/'] // Protects all routes under /admin
const publicRoutes = ['/login'] // Public routes
const loginPageUrl = '/login'

export function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl
  
  // 2. Get the authentication token from the user's cookies
  const token = request.cookies.get('auth_token')?.value

  // 3. Check if the user is trying to access a protected route
  const isProtectedRoute = protectedRoutes.some(route => 
    new RegExp(`^${route.replace(':path*', '.*')}$`).test(pathname)
  );

  if (isProtectedRoute) {
    // 4. If they are on a protected route and have no token, redirect to login
    if (!token) {
      // Add the 'from' query param to redirect back after login
      const url = request.nextUrl.clone()
      url.pathname = loginPageUrl
      url.searchParams.set('from', pathname)
      return NextResponse.redirect(url)
    }
  }

  // 5. If the user is authenticated and tries to visit login, redirect them to the dashboard
  if (token && publicRoutes.includes(pathname)) {
    const url = request.nextUrl.clone()
    url.pathname = '/admin/dashboard'
    return NextResponse.redirect(url)
  }

  // 6. If none of the above, let the request continue
  return NextResponse.next()
}

// 7. Configure the matcher to run the middleware
export const config = {
  matcher: [
    '/((?!api|_next/static|_next/image|favicon.ico).*)',
  ],
}