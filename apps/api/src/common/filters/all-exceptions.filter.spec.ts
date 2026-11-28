import { type ArgumentsHost, ForbiddenException, Logger, NotFoundException } from '@nestjs/common';
import { ThrottlerException } from '@nestjs/throttler';
import type { ApiError } from '@soul/shared-types';
import { ValidationFailedException } from '../validation/validation-failed.exception';
import { AllExceptionsFilter } from './all-exceptions.filter';

function run(exception: unknown): { status: number; body: ApiError } {
  let status = 0;
  let body: ApiError | undefined;
  const response = {
    status(code: number) {
      status = code;
      return this;
    },
    json(payload: ApiError) {
      body = payload;
    },
  };
  const request = { id: 'req-12345678', url: '/api/v1/x', originalUrl: '/api/v1/x' };
  const host = {
    switchToHttp: () => ({ getRequest: () => request, getResponse: () => response }),
  } as unknown as ArgumentsHost;

  new AllExceptionsFilter().catch(exception, host);
  return { status, body: body! };
}

describe('AllExceptionsFilter', () => {
  beforeAll(() => jest.spyOn(Logger.prototype, 'error').mockImplementation(() => undefined));

  it('maps HttpExceptions to the shared envelope', () => {
    const { status, body } = run(new NotFoundException('Room not found'));
    expect(status).toBe(404);
    expect(body).toMatchObject({
      success: false,
      error: { code: 'NOT_FOUND', message: 'Room not found' },
      requestId: 'req-12345678',
      path: '/api/v1/x',
    });
    expect(() => new Date(body.timestamp).toISOString()).not.toThrow();
  });

  it('exposes field details for validation failures', () => {
    const { status, body } = run(
      new ValidationFailedException([{ field: 'email', messages: ['email must be an email'] }]),
    );
    expect(status).toBe(400);
    expect(body.error.code).toBe('VALIDATION_FAILED');
    expect(body.error.details).toEqual([{ field: 'email', messages: ['email must be an email'] }]);
  });

  it('maps throttling to RATE_LIMITED', () => {
    const { status, body } = run(new ThrottlerException());
    expect(status).toBe(429);
    expect(body.error.code).toBe('RATE_LIMITED');
  });

  it('maps 403 to FORBIDDEN', () => {
    expect(run(new ForbiddenException()).body.error.code).toBe('FORBIDDEN');
  });

  it('never leaks internal error messages', () => {
    const { status, body } = run(new Error('connection string postgres://secret@db'));
    expect(status).toBe(500);
    expect(body.error).toEqual({ code: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  });
});
