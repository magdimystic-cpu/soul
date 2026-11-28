'use server';

import { cookies, headers } from 'next/headers';
import { redirect } from 'next/navigation';
import { isSupportedLocale } from '@soul/shared-config';
import { verifyPassword } from '@/lib/auth/password';
import { clearFailures, isRateLimited, recordFailure } from '@/lib/auth/rate-limit';
import { createSessionToken, SESSION_COOKIE } from '@/lib/auth/session';
import { adminEnv } from '@/lib/env';
import { LOCALE_COOKIE } from '@/lib/i18n/server';

export type LoginState = {
  error: 'invalid' | 'notConfigured' | 'rateLimited' | null;
  /** Echoed back so the email field is not cleared after a failed attempt. */
  email?: string;
};

function safeNext(value: FormDataEntryValue | null): string {
  const next = typeof value === 'string' ? value : '/';
  return next.startsWith('/') && !next.startsWith('//') && !next.startsWith('/\\') ? next : '/';
}

export async function loginAction(_prev: LoginState, formData: FormData): Promise<LoginState> {
  const env = adminEnv();
  if (!env.bootstrapPasswordHash || env.sessionSecret.length < 32 || !env.bootstrapEmail) {
    return { error: 'notConfigured', email: String(formData.get('email') ?? '') };
  }

  const email = String(formData.get('email') ?? '')
    .trim()
    .toLowerCase();
  // Throttle per client IP + account, so one noisy client cannot lock everyone out.
  const ip = (await headers()).get('x-forwarded-for')?.split(',')[0]?.trim() || 'direct';
  const throttleKey = `${ip}|${email}`;
  if (isRateLimited(throttleKey)) return { error: 'rateLimited', email };

  const password = String(formData.get('password') ?? '');
  const passwordOk = await verifyPassword(password, env.bootstrapPasswordHash);

  if (!passwordOk || email !== env.bootstrapEmail) {
    recordFailure(throttleKey);
    return { error: 'invalid', email };
  }

  clearFailures(throttleKey);
  const token = await createSessionToken(
    { sub: 'bootstrap-admin', email, role: env.bootstrapRole },
    env.sessionSecret,
    env.sessionTtlHours,
  );
  (await cookies()).set(SESSION_COOKIE, token, {
    httpOnly: true,
    secure: env.secureCookies,
    sameSite: 'lax',
    path: '/',
    maxAge: env.sessionTtlHours * 3600,
  });
  redirect(safeNext(formData.get('next')));
}

export async function logoutAction(): Promise<void> {
  (await cookies()).delete(SESSION_COOKIE);
  redirect('/login');
}

export async function setLocaleAction(formData: FormData): Promise<void> {
  const locale = formData.get('locale');
  if (isSupportedLocale(locale)) {
    (await cookies()).set(LOCALE_COOKIE, locale, {
      path: '/',
      maxAge: 60 * 60 * 24 * 365,
      sameSite: 'lax',
    });
  }
  const back = formData.get('back');
  redirect(safeNext(back));
}
