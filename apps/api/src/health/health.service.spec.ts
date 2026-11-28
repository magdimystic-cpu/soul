import type { AppConfigService } from '../config/app-config.service';
import type { PrismaService } from '../infrastructure/database/prisma.service';
import type { RedisService } from '../infrastructure/redis/redis.service';
import { HealthService } from './health.service';

function build(database: boolean, redis: boolean): HealthService {
  return new HealthService(
    { ping: () => Promise.resolve(database) } as unknown as PrismaService,
    { ping: () => Promise.resolve(redis) } as unknown as RedisService,
    { get: () => 'test' } as unknown as AppConfigService,
  );
}

describe('HealthService', () => {
  it('reports ok when every dependency is up', async () => {
    const report = await build(true, true).check();
    expect(report).toMatchObject({
      status: 'ok',
      service: 'soul-api',
      environment: 'test',
      checks: { database: 'up', redis: 'up' },
    });
  });

  it('reports degraded with the failing dependency', async () => {
    const report = await build(true, false).check();
    expect(report.status).toBe('degraded');
    expect(report.checks).toEqual({ database: 'up', redis: 'down' });
  });
});
