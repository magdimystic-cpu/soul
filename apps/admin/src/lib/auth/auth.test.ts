import { SignJWT } from 'jose';
import { describe, expect, it } from 'vitest';
import { hashPassword, verifyPassword } from './password';
import { clearFailures, isRateLimited, recordFailure } from './rate-limit';
import { canAccessPath, navFor, permissionForPath } from './rbac';
import { createSessionToken, verifySessionToken } from './session';

const SECRET = 'test-secret-that-is-at-least-32-characters-long';

describe('password hashing', () => {
  it('verifies the right password and rejects the wrong one', async () => {
    const hash = await hashPassword('correct horse battery');
    expect(hash.startsWith('scrypt:')).toBe(true);
    expect(await verifyPassword('correct horse battery', hash)).toBe(true);
    expect(await verifyPassword('wrong horse battery', hash)).toBe(false);
  });

  it('rejects short passwords and malformed hashes', async () => {
    await expect(hashPassword('short')).rejects.toThrow();
    expect(await verifyPassword('anything', 'not-a-hash')).toBe(false);
    expect(await verifyPassword('anything', '')).toBe(false);
  });
});

describe('staff session', () => {
  it('round-trips a valid session', async () => {
    const token = await createSessionToken(
      { sub: 'u1', email: 'a@soul.local', role: 'MODERATOR' },
      SECRET,
      1,
    );
    expect(await verifySessionToken(token, SECRET)).toEqual({
      sub: 'u1',
      email: 'a@soul.local',
      role: 'MODERATOR',
    });
  });

  it('rejects tampered tokens, wrong secrets and missing tokens', async () => {
    const token = await createSessionToken(
      { sub: 'u1', email: 'a@soul.local', role: 'ADMIN' },
      SECRET,
      1,
    );
    const tampered = token.slice(0, -2) + (token.endsWith('aa') ? 'bb' : 'aa');
    expect(await verifySessionToken(tampered, SECRET)).toBeNull();
    expect(await verifySessionToken(token, `${SECRET}-other`)).toBeNull();
    expect(await verifySessionToken(undefined, SECRET)).toBeNull();
  });

  it('rejects expired tokens', async () => {
    const expired = await new SignJWT({ email: 'a@soul.local', role: 'ADMIN' })
      .setProtectedHeader({ alg: 'HS256' })
      .setSubject('u1')
      .setIssuer('soul-admin')
      .setAudience('soul-admin-dashboard')
      .setIssuedAt(Math.floor(Date.now() / 1000) - 7200)
      .setExpirationTime(Math.floor(Date.now() / 1000) - 3600)
      .sign(new TextEncoder().encode(SECRET));
    expect(await verifySessionToken(expired, SECRET)).toBeNull();
  });

  it('rejects non-staff roles even with a valid signature', async () => {
    const token = await createSessionToken(
      { sub: 'u2', email: 'user@soul.local', role: 'USER' },
      SECRET,
      1,
    );
    expect(await verifySessionToken(token, SECRET)).toBeNull();
  });

  it('refuses weak secrets', async () => {
    await expect(
      createSessionToken({ sub: 'u', email: 'e', role: 'ADMIN' }, 'short', 1),
    ).rejects.toThrow();
  });
});

describe('role-based navigation', () => {
  it('SUPER_ADMIN sees every section, SUPPORT cannot open settings', () => {
    expect(navFor('SUPER_ADMIN').map((i) => i.href)).toEqual([
      '/',
      '/users',
      '/rooms',
      '/reports',
      '/settings',
    ]);
    expect(navFor('SUPPORT').map((i) => i.href)).not.toContain('/settings');
    expect(canAccessPath('SUPPORT', '/settings')).toBe(false);
    expect(canAccessPath('SUPPORT', '/users')).toBe(true);
  });

  it('maps nested paths to their section permission', () => {
    expect(permissionForPath('/users/abc')).toBe('users:read');
    expect(permissionForPath('/')).toBe('dashboard:view');
    expect(permissionForPath('/unknown')).toBeNull();
  });
});

describe('login throttle', () => {
  it('locks after 5 failures and resets on success', () => {
    const key = 'test-ip';
    clearFailures(key);
    for (let i = 0; i < 5; i += 1) recordFailure(key);
    expect(isRateLimited(key)).toBe(true);
    clearFailures(key);
    expect(isRateLimited(key)).toBe(false);
  });
});
