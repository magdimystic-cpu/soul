import 'server-only';
import { isRole, isStaffRole, type Role } from '@soul/shared-types';

/** Server-side admin configuration, read lazily so `next build` works without secrets. */
export function adminEnv() {
  const role = process.env.ADMIN_BOOTSTRAP_ROLE ?? 'SUPER_ADMIN';
  const ttl = Number(process.env.ADMIN_SESSION_TTL_HOURS ?? 8);
  return {
    sessionSecret: process.env.ADMIN_SESSION_SECRET ?? '',
    sessionTtlHours: Number.isFinite(ttl) && ttl > 0 && ttl <= 24 ? ttl : 8,
    bootstrapEmail: (process.env.ADMIN_BOOTSTRAP_EMAIL ?? '').trim().toLowerCase(),
    bootstrapPasswordHash: process.env.ADMIN_BOOTSTRAP_PASSWORD_HASH ?? '',
    bootstrapRole: (isRole(role) && isStaffRole(role) ? role : 'SUPPORT') as Role,
    apiUrl: process.env.NEXT_PUBLIC_API_URL ?? 'http://localhost:3000',
    secureCookies: process.env.NODE_ENV === 'production',
  };
}
