import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import helmet from 'helmet';
import { AppModule } from './app.module.js';
import { attachRequestId, logEvent } from './common/http-utils.js';
import { UnifiedExceptionFilter } from './common/unified-exception.filter.js';

async function bootstrap(): Promise<void> {
  const app = await NestFactory.create(AppModule, { logger: false });
  app.use(helmet());
  app.use(attachRequestId);
  app.useGlobalFilters(new UnifiedExceptionFilter());

  const origin = process.env['CORS_ORIGIN'];
  if (origin !== undefined && origin.length > 0) {
    app.enableCors({ origin: origin.split(',').map((s) => s.trim()) });
  }

  const port = Number(process.env['PORT'] ?? '3000');
  await app.listen(port);
  logEvent('info', 'server_started', { port });
}

void bootstrap();
