import tokens from '../tokens/soul.tokens.json';

/** Official product identity — shared by every SOUL application. */
export const APP_IDENTITY = {
  name: 'SOUL',
  tagline: { en: 'Your Voice. Your World.', ar: 'صوتك. عالمك.' },
  category: 'Social Networking / Voice Chat / Community',
  bundleId: 'app.soul.mobile',
} as const;

export const SUPPORTED_LOCALES = ['ar', 'en'] as const;
export type SupportedLocale = (typeof SUPPORTED_LOCALES)[number];
export const DEFAULT_LOCALE: SupportedLocale = 'ar';
export const RTL_LOCALES: readonly SupportedLocale[] = ['ar'];

export function isSupportedLocale(value: unknown): value is SupportedLocale {
  return typeof value === 'string' && (SUPPORTED_LOCALES as readonly string[]).includes(value);
}

export function directionFor(locale: SupportedLocale): 'rtl' | 'ltr' {
  return RTL_LOCALES.includes(locale) ? 'rtl' : 'ltr';
}

/** Mic seats on a voice-room stage (product decision: 16 by default, up to 20). */
export const ROOM_MIC_SEATS = { default: 16, min: 16, max: 20 } as const;

/** REST contract between the mobile app, the admin dashboard and the API. */
export const API_CONTRACT = {
  globalPrefix: 'api',
  defaultVersion: '1',
  healthPath: '/api/v1/health',
  docsPath: '/docs',
} as const;

export const designTokens = tokens;
export type DesignTokens = typeof tokens;
