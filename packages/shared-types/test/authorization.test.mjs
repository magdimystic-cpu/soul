import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const {
  ROLES,
  PERMISSIONS,
  ROLE_PERMISSIONS,
  hasPermission,
  isStaffRole,
} = require('../dist/index.js');

test('every role has a permission list made only of known permissions', () => {
  for (const role of ROLES) {
    for (const permission of ROLE_PERMISSIONS[role]) {
      assert.ok(PERMISSIONS.includes(permission), `${role} -> ${permission}`);
    }
  }
});

test('SUPER_ADMIN holds every permission, USER holds none', () => {
  for (const permission of PERMISSIONS) assert.ok(hasPermission('SUPER_ADMIN', permission));
  assert.equal(ROLE_PERMISSIONS.USER.length, 0);
});

test('only staff roles are staff', () => {
  assert.equal(isStaffRole('USER'), false);
  assert.equal(isStaffRole('MODERATOR'), true);
});

test('settings:update is reserved to SUPER_ADMIN', () => {
  const holders = ROLES.filter((r) => hasPermission(r, 'settings:update'));
  assert.deepEqual(holders, ['SUPER_ADMIN']);
});
