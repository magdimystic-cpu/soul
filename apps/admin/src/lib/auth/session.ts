/**
 * Signed staff session (JWT HS256 in an httpOnly cookie).
 * Edge-safe: only `jose` + Web Crypto, so it also runs inside middleware.
 */
import { jwtVerify, SignJWT } from 'jose';
import { isRole, isStaffRole, type Role } from '@soul/shared-types';

export const SESSION_COOKIE = 'soul_admin_session';
const ISSUER = 'soul-admin';
const AUDIENCE = 'soul-admin-dashboard';

export interface StaffSession {
  sub: string;
  email: string;
  role: Role;
}

function key(secret: string): Uint8Array {
  if (!secret || secret.length < 32) {
    throw new Error('ADMIN_SESSION_SECRET must be set and at least 32 characters long');
  }
  return new TextEncoder().encode(secret);
}

export async function createSessionToken(
  session: StaffSession,
  secret: string,
  ttlHours: number,
): Promise<string> {
  return new SignJWT({ email: session.email, role: session.role })
    .setProtectedHeader({ alg: 'HS256' })
    .setSubject(session.sub)
    .setIssuer(ISSUER)
    .setAudience(AUDIENCE)
    .setIssuedAt()
    .setExpirationTime(`${ttlHours}h`)
    .sign(key(secret));
}

/** Returns the session, or null for any missing / expired / tampered / non-staff token. */
export async function verifySessionToken(
  token: string | undefined,
  secret: string,
): Promise<StaffSession | null> {
  if (!token) return null;
  try {
    const { payload } = await jwtVerify(token, key(secret), {
      issuer: ISSUER,
      audience: AUDIENCE,
      algorithms: ['HS256'],
    });
    const role = payload.role;
    if (typeof payload.sub !== 'string' || typeof payload.email !== 'string') return null;
    if (!isRole(role) || !isStaffRole(role)) return null;
    return { sub: payload.sub, email: payload.email, role };
  } catch {
    return null;
  }
}
