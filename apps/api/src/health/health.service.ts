import { Injectable } from '@nestjs/common';
import type { HealthReport } from '@soul/shared-types';
import { AppConfigService } from '../config/app-config.service';
import { PrismaService } from '../infrastructure/database/prisma.service';
import { RedisService } from '../infrastructure/redis/redis.service';
import { APP_VERSION } from '../version';

@Injectable()
export class HealthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly redis: RedisService,
    private readonly config: AppConfigService,
  ) {}

  async check(): Promise<HealthReport> {
    const [database, redis] = await Promise.all([this.prisma.ping(), this.redis.ping()]);
    return {
      status: database && redis ? 'ok' : 'degraded',
      service: 'soul-api',
      version: APP_VERSION,
      environment: this.config.get('NODE_ENV'),
      uptimeSeconds: Math.round(process.uptime()),
      timestamp: new Date().toISOString(),
      checks: { database: database ? 'up' : 'down', redis: redis ? 'up' : 'down' },
    };
  }
}
