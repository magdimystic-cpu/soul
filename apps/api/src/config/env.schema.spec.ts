import { validateEnv } from './env.schema';

const base = {
  DATABASE_URL: 'postgresql://soul:soul@localhost:5432/soul',
  REDIS_URL: 'redis://localhost:6379',
};

describe('validateEnv', () => {
  it('applies safe defaults', () => {
    const env = validateEnv(base);
    expect(env.NODE_ENV).toBe('development');
    expect(env.API_PORT).toBe(3000);
    expect(env.CORS_ORIGINS).toEqual(['http://localhost:3001']);
    expect(env.SWAGGER_ENABLED).toBe(true);
  });

  it('parses comma-separated CORS origins and booleans', () => {
    const env = validateEnv({
      ...base,
      CORS_ORIGINS: 'https://admin.soul.app, https://soul.app',
      SWAGGER_ENABLED: 'false',
      TRUST_PROXY: '1',
    });
    expect(env.CORS_ORIGINS).toEqual(['https://admin.soul.app', 'https://soul.app']);
    expect(env.SWAGGER_ENABLED).toBe(false);
    expect(env.TRUST_PROXY).toBe(true);
  });

  it('disables Swagger by default in production', () => {
    const env = validateEnv({ ...base, NODE_ENV: 'production', CORS_ORIGINS: 'https://a.b' });
    expect(env.SWAGGER_ENABLED).toBe(false);
  });

  it('rejects a missing database URL with a readable message', () => {
    expect(() => validateEnv({ REDIS_URL: base.REDIS_URL })).toThrow(/DATABASE_URL/);
  });

  it('rejects non-postgres and non-redis URLs', () => {
    expect(() => validateEnv({ ...base, DATABASE_URL: 'mysql://x' })).toThrow(/PostgreSQL/);
    expect(() => validateEnv({ ...base, REDIS_URL: 'http://x' })).toThrow(/redis:\/\//);
  });

  it('rejects wildcard CORS and placeholder secrets in production', () => {
    expect(() =>
      validateEnv({
        ...base,
        NODE_ENV: 'production',
        CORS_ORIGINS: '*',
        JWT_ACCESS_SECRET: 'change-me-change-me-change-me-change-me',
      }),
    ).toThrow(/Wildcard CORS[\s\S]*|Placeholder secret/);
  });

  it('uses the platform PORT when API_PORT is not set', () => {
    expect(validateEnv({ ...base, PORT: '8080' }).API_PORT).toBe(8080);
    expect(validateEnv({ ...base, PORT: '8080', API_PORT: '3000' }).API_PORT).toBe(3000);
  });

  it('rejects an out-of-range port', () => {
    expect(() => validateEnv({ ...base, API_PORT: '70000' })).toThrow(/API_PORT/);
  });
});
