import { hasPermission, type Permission, type Role } from '@soul/shared-types';
import type { DictionaryKey } from '../i18n/dictionaries';

export type NavIcon = 'overview' | 'users' | 'rooms' | 'reports' | 'settings';

export interface NavItem {
  href: string;
  labelKey: DictionaryKey;
  icon: NavIcon;
  permission: Permission;
}

/** Single source of truth for dashboard sections and the permission each one requires. */
export const NAV_ITEMS: readonly NavItem[] = [
  { href: '/', labelKey: 'nav.overview', icon: 'overview', permission: 'dashboard:view' },
  { href: '/users', labelKey: 'nav.users', icon: 'users', permission: 'users:read' },
  { href: '/rooms', labelKey: 'nav.rooms', icon: 'rooms', permission: 'rooms:read' },
  { href: '/reports', labelKey: 'nav.reports', icon: 'reports', permission: 'reports:read' },
  { href: '/settings', labelKey: 'nav.settings', icon: 'settings', permission: 'settings:read' },
];

export function navFor(role: Role): NavItem[] {
  return NAV_ITEMS.filter((item) => hasPermission(role, item.permission));
}

export function permissionForPath(pathname: string): Permission | null {
  const match = [...NAV_ITEMS]
    .sort((a, b) => b.href.length - a.href.length)
    .find((item) => (item.href === '/' ? pathname === '/' : pathname.startsWith(item.href)));
  return match?.permission ?? null;
}

export function canAccessPath(role: Role, pathname: string): boolean {
  const permission = permissionForPath(pathname);
  return permission === null || hasPermission(role, permission);
}
