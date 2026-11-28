import type { ValidationError } from '@nestjs/common';
import { flattenValidationErrors } from './validation-failed.exception';

describe('flattenValidationErrors', () => {
  it('flattens nested errors into dotted field paths', () => {
    const errors: ValidationError[] = [
      { property: 'email', constraints: { isEmail: 'email must be an email' }, children: [] },
      {
        property: 'profile',
        children: [
          {
            property: 'displayName',
            constraints: { isNotEmpty: 'displayName should not be empty' },
            children: [],
          },
        ],
      },
    ];
    expect(flattenValidationErrors(errors)).toEqual([
      { field: 'email', messages: ['email must be an email'] },
      { field: 'profile.displayName', messages: ['displayName should not be empty'] },
    ]);
  });
});
