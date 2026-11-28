import { NextResponse, type NextRequest } from 'next/server';
import { canAccessPath } from './lib/auth/rbac';
import { SESSION_COOKIE, verifySessionToken } from './lib/auth/session';

/**
 * Route protection: every page except /login requires a valid staff session.
 * Section-level permissions are enforced here AND again in each page (defense in depth).
 */
export async function middleware(request: NextRequest) {
  const { pathname, search } = request.nextUrl;
  const session = await verifySessionToken(
    request.cookies.get(SESSION_COOKIE)?.value,
    process.env.ADMIN_SESSION_SECRET ?? '',
  ).catch(() => null);

  if (pathname === '/login') {
    return session ? NextResponse.redirect(new URL('/', request.url)) : NextResponse.next();
  }

  if (!session) {
    const login = new URL('/login', request.url);
    if (pathname !== '/') login.searchParams.set('next', `${pathname}${search}`);
    const response = NextResponse.redirect(login);
    response.cookies.delete(SESSION_COOKIE);
    return response;
  }

  if (!canAccessPath(session.role, pathname)) {
    return NextResponse.rewrite(new URL('/forbidden', request.url));
  }

  // Lets server components know the current path (used by the language switch).
  const requestHeaders = new Headers(request.headers);
  requestHeaders.set('x-soul-pathname', pathname);
  return NextResponse.next({ request: { headers: requestHeaders } });
}

export const config = {
  runtime: 'nodejs',
  matcher: ['/((?!_next/static|_next/image|favicon.ico|manifest.webmanifest|brand/|forbidden).*)'],
};
