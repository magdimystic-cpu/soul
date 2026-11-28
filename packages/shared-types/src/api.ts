/**
 * Response envelope used by every SOUL API endpoint.
 * Mobile (Dart) mirrors these shapes in `lib/core/networking/api_envelope.dart`.
 */
export interface ApiSuccess<T> {
  success: true;
  data: T;
  meta?: PaginationMeta;
}

export interface ApiErrorBody {
  /** Stable, machine-readable code, e.g. `VALIDATION_FAILED`. */
  code: ApiErrorCode;
  /** Human-readable message (English). Clients translate by `code`. */
  message: string;
  /** Optional field-level details (validation errors). */
  details?: ApiFieldError[];
}

export interface ApiError {
  success: false;
  error: ApiErrorBody;
  requestId: string;
  timestamp: string;
  path: string;
}

export type ApiResponse<T> = ApiSuccess<T> | ApiError;

export interface ApiFieldError {
  field: string;
  messages: string[];
}

export interface PaginationMeta {
  page: number;
  pageSize: number;
  total: number;
}

export const API_ERROR_CODES = [
  'BAD_REQUEST',
  'VALIDATION_FAILED',
  'UNAUTHORIZED',
  'FORBIDDEN',
  'NOT_FOUND',
  'CONFLICT',
  'RATE_LIMITED',
  'SERVICE_UNAVAILABLE',
  'INTERNAL_ERROR',
] as const;

export type ApiErrorCode = (typeof API_ERROR_CODES)[number];

export type DependencyStatus = 'up' | 'down';

export interface HealthReport {
  status: 'ok' | 'degraded';
  service: 'soul-api';
  version: string;
  environment: string;
  uptimeSeconds: number;
  timestamp: string;
  checks: {
    database: DependencyStatus;
    redis: DependencyStatus;
  };
}
