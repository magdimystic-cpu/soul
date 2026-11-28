/**
 * End-to-end tests against REAL PostgreSQL and Redis.
 * Requires DATABASE_URL and REDIS_URL (see .env.example). Start them with
 * `pnpm docker:up` or a local installation before running `pnpm test:e2e`.
 */
import { Controller, Get } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { App } from 'supertest/types';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/bootstrap/configure-app';

/** Test-only route: exercises the global guard chain (rate limiting) on a normal endpoint. */
@Controller({ path: 'e2e-ping', version: '1' })
class PingController {
  @Get()
  ping(): { success: true; data: 'pong' } {
    return { success: true, data: 'pong' };
  }
}

describe('SOUL API (e2e)', () => {
  let app: NestExpressApplication;
  let server: App;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
      controllers: [PingController],
    }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    server = app.getHttpServer();
  });

  afterAll(async () => {
    await app?.close();
  });

  it('GET /api/v1/health → 200 with database and redis up', async () => {
    const res = await request(server).get('/api/v1/health').expect(200);
    expect(res.body).toMatchObject({
      success: true,
      data: { status: 'ok', service: 'soul-api', checks: { database: 'up', redis: 'up' } },
    });
  });

  it('GET /api/v1/health/live → 200', async () => {
    const res = await request(server).get('/api/v1/health/live').expect(200);
    expect(res.body).toEqual({ success: true, data: { status: 'alive' } });
  });

  it('echoes a safe incoming X-Request-Id and generates one otherwise', async () => {
    const echoed = await request(server)
      .get('/api/v1/health/live')
      .set('X-Request-Id', 'client-req-0001');
    expect(echoed.headers['x-request-id']).toBe('client-req-0001');

    const generated = await request(server)
      .get('/api/v1/health/live')
      .set('X-Request-Id', '<script>');
    expect(generated.headers['x-request-id']).toMatch(/^[0-9a-f-]{36}$/);
  });

  it('unknown routes return the shared error envelope', async () => {
    const res = await request(server).get('/api/v1/does-not-exist').expect(404);
    expect(res.body).toMatchObject({
      success: false,
      error: { code: 'NOT_FOUND' },
      path: '/api/v1/does-not-exist',
    });
    expect(typeof res.body.requestId).toBe('string');
  });

  it('unversioned paths are not served', async () => {
    await request(server).get('/api/health').expect(404);
  });

  it('sets security headers and hides the framework', async () => {
    const res = await request(server).get('/api/v1/health/live');
    expect(res.headers['x-powered-by']).toBeUndefined();
    expect(res.headers['x-content-type-options']).toBe('nosniff');
    expect(res.headers['x-frame-options']).toBeDefined();
  });

  it('CORS allows configured origins only', async () => {
    const allowed = await request(server)
      .options('/api/v1/health')
      .set('Origin', 'http://localhost:3001')
      .set('Access-Control-Request-Method', 'GET');
    expect(allowed.headers['access-control-allow-origin']).toBe('http://localhost:3001');

    const denied = await request(server)
      .options('/api/v1/health')
      .set('Origin', 'https://evil.example')
      .set('Access-Control-Request-Method', 'GET');
    expect(denied.headers['access-control-allow-origin']).toBeUndefined();
  });

  it('rate-limits normal endpoints with the shared envelope (429)', async () => {
    const limit = Number(process.env.THROTTLE_LIMIT);
    for (let i = 0; i < limit; i += 1) {
      await request(server).get('/api/v1/e2e-ping').expect(200);
    }
    const res = await request(server).get('/api/v1/e2e-ping').expect(429);
    expect(res.body).toMatchObject({ success: false, error: { code: 'RATE_LIMITED' } });
  });

  it('serves the OpenAPI document', async () => {
    const res = await request(server).get('/docs/openapi.json').expect(200);
    expect(res.body.info.title).toBe('SOUL API');
    expect(Object.keys(res.body.paths as Record<string, unknown>)).toEqual(
      expect.arrayContaining(['/api/v1/health', '/api/v1/health/live']),
    );
  });
});
