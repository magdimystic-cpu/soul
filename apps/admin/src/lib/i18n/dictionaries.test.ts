import { describe, expect, it } from 'vitest';
import { dictionaries } from './dictionaries';

describe('admin dictionaries', () => {
  it('Arabic and English define exactly the same keys', () => {
    expect(Object.keys(dictionaries.en).sort()).toEqual(Object.keys(dictionaries.ar).sort());
  });

  it('no translation is empty', () => {
    for (const dict of Object.values(dictionaries)) {
      for (const [key, value] of Object.entries(dict)) expect(value.trim(), key).not.toBe('');
    }
  });
});
