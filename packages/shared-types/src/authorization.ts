/**
 * Role-based authorization model shared by the API and the admin dashboard.
 * The database stores the same roles/permissions (see `Role`, `Permission`, `RolePermission`).
 */
export const ROLES = ['SUPER_ADMIN', 'ADMIN', 'MODERATOR', 'SUPPORT', 'USER'] as const;
export type Role = (typeof ROLES)[number];

export const PERMISSIONS = [
  'dashboard:view',
  'users:read',
  'users:update',
  'users:suspend',
  'rooms:read',
  'rooms:moderate',
  'reports:read',
  'reports:resolve',
  'settings:read',
  'settings:update',
  'audit:read',
] as const;
export type Permission = (typeof PERMISSIONS)[number];

/** Roles that may sign in to the admin dashboard. */
export const STAFF_ROLES: readonly Role[] = ['SUPER_ADMIN', 'ADMIN', 'MODERATOR', 'SUPPORT'];

export const ROLE_PERMISSIONS: Readonly<Record<Role, readonly Permission[]>> = {
  SUPER_ADMIN: PERMISSIONS,
  ADMIN: [
    'dashboard:view',
    'users:read',
    'users:update',
    'users:suspend',
    'rooms:read',
    'rooms:moderate',
    'reports:read',
    'reports:resolve',
    'settings:read',
    'audit:read',
  ],
  MODERATOR: [
    'dashboard:view',
    'users:read',
    'users:suspend',
    'rooms:read',
    'rooms:moderate',
    'reports:read',
    'reports:resolve',
  ],
  SUPPORT: ['dashboard:view', 'users:read', 'rooms:read', 'reports:read'],
  USER: [],
};

export function isRole(value: unknown): value is Role {
  return typeof value === 'string' && (ROLES as readonly string[]).includes(value);
}

export function hasPermission(role: Role, permission: Permission): boolean {
  return ROLE_PERMISSIONS[role].includes(permission);
}

export function isStaffRole(role: Role): boolean {
  return STAFF_ROLES.includes(role);
}
