import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Logger } from 'nestjs-pino';
import { AppModule } from './app.module';
import { configureApp } from './bootstrap/configure-app';
import { AppConfigService } from './config/app-config.service';

async function bootstrap(): Promise<void> {
  const app = await NestFactory.create<NestExpressApplication>(AppModule, { bufferLogs: true });
  const logger = app.get(Logger);
  app.useLogger(logger);

  const { swaggerEnabled } = configureApp(app);
  const config = app.get(AppConfigService);
  const port = config.get('API_PORT');

  await app.listen(port, config.get('API_HOST'));
  logger.log(`SOUL API listening on http://localhost:${port}/api/v1`, 'Bootstrap');
  if (swaggerEnabled) logger.log(`Swagger docs at http://localhost:${port}/docs`, 'Bootstrap');
}

void bootstrap();
