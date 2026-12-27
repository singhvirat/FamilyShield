import { Module } from '@nestjs/common';
import { HealthController } from './modules/health/health.controller.js';
import { ScansController } from './modules/scans/scans.controller.js';

@Module({
  controllers: [HealthController, ScansController],
})
export class AppModule {}
