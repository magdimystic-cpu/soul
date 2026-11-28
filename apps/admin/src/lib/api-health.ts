import 'server-only';
import type { ApiSuccess, HealthReport } from '@soul/shared-types';
import { adminEnv } from './env';

/** Live call to the SOUL API health endpoint (real data, not demo). */
export async function fetchApiHealth(): Promise<HealthReport | null> {
  try {
    const res = await fetch(`${adminEnv().apiUrl}/api/v1/health`, {
      cache: 'no-store',
      signal: AbortSignal.timeout(3000),
      headers: { Accept: 'application/json' },
    });
    const body = (await res.json()) as ApiSuccess<HealthReport>;
    return body?.data ?? null;
  } catch {
    return null;
  }
}
