import { type INestApplication, VersioningType } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import helmet from 'helmet';
import { API_CONTRACT, APP_IDENTITY } from '@soul/shared-config';
import { createValidationPipe } from '../common/validation/validation-failed.exception';
import { AppConfigService } from '../config/app-config.service';
import { APP_VERSION } from '../version';

/**
 * Applies every cross-cutting HTTP concern. Shared by `main.ts` and the e2e tests,
 * so tests exercise exactly the production configuration.
 */
export function configureApp(app: NestExpressApplication): { swaggerEnabled: boolean } {
  const config = app.get(AppConfigService);

  // ---- Security middleware ----
  app.disable('x-powered-by');
  if (config.get('TRUST_PROXY')) app.set('trust proxy', 1);
  app.use(
    helmet({
      // Swagger UI needs inline scripts/styles; the JSON API itself serves no HTML.
      contentSecurityPolicy: config.isProduction ? undefined : false,
      crossOriginEmbedderPolicy: false,
    }),
  );
  app.enableCors({
    origin: config.get('CORS_ORIGINS'),
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'Accept-Language', 'X-Request-Id'],
    exposedHeaders: ['X-Request-Id'],
    maxAge: 600,
  });
  app.useBodyParser('json', { limit: config.get('BODY_LIMIT') });

  // ---- Routing: /api/v{n}/... ----
  app.setGlobalPrefix(API_CONTRACT.globalPrefix);
  app.enableVersioning({ type: VersioningType.URI, defaultVersion: API_CONTRACT.defaultVersion });

  // ---- Validation ----
  app.useGlobalPipes(createValidationPipe());
  app.enableShutdownHooks();

  // ---- API documentation ----
  const swaggerEnabled = config.get('SWAGGER_ENABLED');
  if (swaggerEnabled) setupSwagger(app);

  return { swaggerEnabled };
}

function setupSwagger(app: INestApplication): void {
  const document = SwaggerModule.createDocument(
    app,
    new DocumentBuilder()
      .setTitle(`${APP_IDENTITY.name} API`)
      .setDescription(`${APP_IDENTITY.tagline.en} — REST API. Envelope: { success, data | error }.`)
      .setVersion(APP_VERSION)
      .addBearerAuth()
      .build(),
  );
  SwaggerModule.setup(API_CONTRACT.docsPath.replace(/^\//, ''), app, document, {
    jsonDocumentUrl: 'docs/openapi.json',
  });
}
