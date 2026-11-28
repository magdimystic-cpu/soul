import { BadRequestException, ValidationPipe, type ValidationError } from '@nestjs/common';
import type { ApiFieldError } from '@soul/shared-types';

export class ValidationFailedException extends BadRequestException {
  constructor(public readonly fieldErrors: ApiFieldError[]) {
    super('Request validation failed');
  }
}

/** Flattens nested class-validator errors into `field.path` → messages. */
export function flattenValidationErrors(errors: ValidationError[], parent = ''): ApiFieldError[] {
  return errors.flatMap((error) => {
    const field = parent ? `${parent}.${error.property}` : error.property;
    const own = error.constraints ? [{ field, messages: Object.values(error.constraints) }] : [];
    const nested = error.children?.length ? flattenValidationErrors(error.children, field) : [];
    return [...own, ...nested];
  });
}

/** Global validation: strips unknown fields, rejects forbidden ones, transforms types. */
export function createValidationPipe(): ValidationPipe {
  return new ValidationPipe({
    whitelist: true,
    forbidNonWhitelisted: true,
    transform: true,
    transformOptions: { enableImplicitConversion: false },
    stopAtFirstError: false,
    exceptionFactory: (errors) => new ValidationFailedException(flattenValidationErrors(errors)),
  });
}
