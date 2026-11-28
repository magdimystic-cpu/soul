import { Module } from '@nestjs/common';

/**
 * AdminModule — staff-only endpoints consumed by apps/admin (overview metrics,
 * user/room management), guarded by role permissions from @soul/shared-types.
 * Owns `roles`, `permissions`, `role_permissions`, `audit_logs`.
 */
@Module({})
export class AdminModule {}
