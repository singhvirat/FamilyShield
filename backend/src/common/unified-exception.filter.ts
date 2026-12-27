import {
  type ArgumentsHost,
  Catch,
  type ExceptionFilter,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import type { Request, Response } from 'express';
import { ApiError, getRequestId, logEvent } from './http-utils.js';

/**
 * Enforces the single unified error envelope across all endpoints:
 * { code, message, requestId, details }
 */
@Catch()
export class UnifiedExceptionFilter implements ExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost): void {
    const ctx = host.switchToHttp();
    const res = ctx.getResponse<Response>();
    const req = ctx.getRequest<Request>();
    const requestId = getRequestId(req);

    if (exception instanceof ApiError) {
      res.status(exception.statusCode).json({
        code: exception.code,
        message: exception.message,
        requestId,
        details: exception.details,
      });
      return;
    }

    if (exception instanceof HttpException) {
      const status = exception.getStatus();
      res.status(status).json({
        code: status === HttpStatus.TOO_MANY_REQUESTS ? 'RATE_LIMITED' : 'HTTP_ERROR',
        message: exception.message,
        requestId,
        details: {},
      });
      return;
    }

    logEvent('error', 'unhandled_exception', { requestId });
    res.status(HttpStatus.INTERNAL_SERVER_ERROR).json({
      code: 'INTERNAL_ERROR',
      message: 'Something went wrong. Please try again carefully.',
      requestId,
      details: {},
    });
  }
}
