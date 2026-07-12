import { PROFANITY_WORDS } from './constants';

export function filterProfanity(text: string): string {
  let result = text;
  for (const word of PROFANITY_WORDS) {
    const re = new RegExp(word.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'gi');
    result = result.replace(re, '*'.repeat(Math.min(word.length, 4)));
  }
  return result;
}

export function overlapCount(a: string[], b: string[]): number {
  const setB = new Set(b);
  return a.filter((x) => setB.has(x)).length;
}
