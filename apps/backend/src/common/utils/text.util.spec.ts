import { overlapCount, filterProfanity } from './text.util';

describe('text.util', () => {
  it('overlapCount', () => {
    expect(overlapCount(['a', 'b'], ['b', 'c'])).toBe(1);
    expect(overlapCount([], ['a'])).toBe(0);
  });

  it('filterProfanity masks words', () => {
    expect(filterProfanity('fuck').toLowerCase()).not.toContain('fuck');
  });
});
