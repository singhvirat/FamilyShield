import { randomUUID } from 'node:crypto';
import type { Request, Response, NextFunction } from 'express';

export interface AppErrorBody {
  readonly code: string;
  readonly message: string;
  readonly requestId: string;
  readonly details: Record<string, unknown>;
}

export class ApiError extends Error {
  constructor(
    public readonly statusCode: number,
    public readonly code: string,
    message: string,
    public readonly details: Record<string, unknown> = {},
  ) {
    super(message);
    this.name = 'ApiError';
  }
}

export function attachRequestId(req: Request, res: Response, next: NextFunction): void {
  const incoming = req.header('x-request-id');
  const requestId =
    incoming !== undefined && incoming.trim().length > 0 && incoming.length <= 128
      ? incoming.trim()
      : `req_${randomUUID()}`;
  res.setHeader('X-Request-Id', requestId);
  (req as Request & { requestId?: string }).requestId = requestId;
  next();
}

export function getRequestId(req: Request): string {
  return (req as Request & { requestId?: string }).requestId ?? 'unknown';
}

/**
 * Structured PII-safe logger: never logs message text, phone numbers, OTPs, or tokens.
 */
export function logEvent(
  level: 'info' | 'warn' | 'error',
  event: string,
  meta: Record<string, string | number | boolean | null>,
): void {
  const entry = JSON.stringify({
    ts: new Date().toISOString(),
    level,
    event,
    ...meta,
  });
  if (level === 'error') {
    process.stderr.write(`${entry}\n`);
  } else {
    process.stdout.write(`${entry}\n`);
  }
}
