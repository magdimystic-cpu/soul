import { Controller, Get, HttpStatus, Res } from '@nestjs/common';
import { ApiOkResponse, ApiServiceUnavailableResponse, ApiTags } from '@nestjs/swagger';
import { SkipThrottle } from '@nestjs/throttler';
import type { Response } from 'express';
import type { ApiSuccess, HealthReport } from '@soul/shared-types';
import { HealthService } from './health.service';

@ApiTags('health')
@SkipThrottle()
@Controller({ path: 'health', version: '1' })
export class HealthController {
  constructor(private readonly health: HealthService) {}

  /** Readiness: 200 when PostgreSQL and Redis are reachable, 503 otherwise. */
  @Get()
  @ApiOkResponse({ description: 'All dependencies are up' })
  @ApiServiceUnavailableResponse({ description: 'At least one dependency is down' })
  async readiness(@Res({ passthrough: true }) res: Response): Promise<ApiSuccess<HealthReport>> {
    const report = await this.health.check();
    res.status(report.status === 'ok' ? HttpStatus.OK : HttpStatus.SERVICE_UNAVAILABLE);
    return { success: true, data: report };
  }

  /** Liveness: the process is up and serving HTTP (no dependency checks). */
  @Get('live')
  @ApiOkResponse({ description: 'Process is alive' })
  liveness(): ApiSuccess<{ status: 'alive' }> {
    return { success: true, data: { status: 'alive' } };
  }
}
