import 'server-only';
import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import { hasPermission, type Permission } from '@soul/shared-types';
import { adminEnv } from '../env';
import { SESSION_COOKIE, verifySessionToken, type StaffSession } from './session';

export async function getSession(): Promise<StaffSession | null> {
  const token = (await cookies()).get(SESSION_COOKIE)?.value;
  return verifySessionToken(token, adminEnv().sessionSecret).catch(() => null);
}

/** For server components: redirects to /login when signed out. */
export async function requireSession(): Promise<StaffSession> {
  const session = await getSession();
  if (!session) redirect('/login');
  return session;
}

/** Returns the session when the permission is held, otherwise redirects to /forbidden. */
export async function requirePermission(permission: Permission): Promise<StaffSession> {
  const session = await requireSession();
  if (!hasPermission(session.role, permission)) redirect('/forbidden');
  return session;
}
