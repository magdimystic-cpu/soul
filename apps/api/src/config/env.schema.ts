import { z } from 'zod';

const booleanFromString = z
  .enum(['true', 'false', '1', '0'])
  .transform((value) => value === 'true' || value === '1');

const PLACEHOLDER_SECRET = 'change-me';

/**
 * Validated environment for the API. The process refuses to start when a value is
 * missing or malformed, so misconfiguration fails fast instead of at first request.
 */
export const envSchema = z
  .object({
    NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
    API_HOST: z.string().default('0.0.0.0'),
    // Hosting platforms (Railway, Render, Heroku…) inject PORT; API_PORT wins when both are set.
    API_PORT: z.coerce.number().int().min(1).max(65535).default(3000),
    PORT: z.coerce.number().int().min(1).max(65535).optional(),
    API_PUBLIC_URL: z.string().url().default('http://localhost:3000'),
    LOG_LEVEL: z
      .enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent'])
      .default('info'),
    LOG_PRETTY: booleanFromString.default('false'),
    CORS_ORIGINS: z
      .string()
      .default('http://localhost:3001')
      .transform((value) =>
        value
          .split(',')
          .map((origin) => origin.trim())
          .filter(Boolean),
      ),
    TRUST_PROXY: booleanFromString.default('false'),
    SWAGGER_ENABLED: booleanFromString.optional(),
    DATABASE_URL: z
      .string()
      .min(1, 'DATABASE_URL is required')
      .refine((v) => v.startsWith('postgresql://') || v.startsWith('postgres://'), {
        message: 'DATABASE_URL must be a PostgreSQL connection string',
      }),
    DATABASE_POOL_MAX: z.coerce.number().int().min(1).max(100).default(10),
    REDIS_URL: z
      .string()
      .min(1, 'REDIS_URL is required')
      .refine((v) => v.startsWith('redis://') || v.startsWith('rediss://'), {
        message: 'REDIS_URL must start with redis:// or rediss://',
      }),
    THROTTLE_TTL_MS: z.coerce.number().int().positive().default(60_000),
    THROTTLE_LIMIT: z.coerce.number().int().positive().default(120),
    BODY_LIMIT: z.string().default('1mb'),
    /** Reserved for Phase 02 (authentication). Optional now, mandatory in production later. */
    JWT_ACCESS_SECRET: z.string().min(32).optional(),
  })
  .superRefine((env, ctx) => {
    if (env.NODE_ENV === 'production') {
      if (env.JWT_ACCESS_SECRET?.includes(PLACEHOLDER_SECRET)) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ['JWT_ACCESS_SECRET'],
          message: 'Placeholder secret is not allowed in production',
        });
      }
      if (env.CORS_ORIGINS.includes('*')) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ['CORS_ORIGINS'],
          message: 'Wildcard CORS is not allowed in production',
        });
      }
    }
  })
  .transform((env) => ({
    ...env,
    // Swagger is on by default outside production, off by default in production.
    SWAGGER_ENABLED: env.SWAGGER_ENABLED ?? env.NODE_ENV !== 'production',
  }));

export type Env = z.infer<typeof envSchema>;

/** Used by ConfigModule.validate — throws a readable aggregated error. */
export function validateEnv(raw: Record<string, unknown>): Env {
  const input =
    raw.API_PORT === undefined && raw.PORT !== undefined ? { ...raw, API_PORT: raw.PORT } : raw;
  const result = envSchema.safeParse(input);
  if (!result.success) {
    const issues = result.error.issues
      .map((issue) => `  • ${issue.path.join('.') || '(root)'}: ${issue.message}`)
      .join('\n');
    throw new Error(`Invalid environment configuration:\n${issues}`);
  }
  return result.data;
}
