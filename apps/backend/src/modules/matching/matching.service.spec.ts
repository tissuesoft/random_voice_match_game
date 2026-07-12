import { BadRequestException } from '@nestjs/common';
import { MatchingService } from './matching.service';
import { ChatService } from '../chat/chat.service';
import { filterProfanity, overlapCount } from '../../common/utils/text.util';

describe('MatchingService (unit)', () => {
  const svc = Object.create(MatchingService.prototype) as MatchingService;

  it('scores overlapping play styles', () => {
    expect(overlapCount(['casual', 'korean'], ['casual', 'ranked'])).toBe(1);
    expect(overlapCount(['casual'], ['tryhard'])).toBe(0);
    expect(svc.scoreOverlap(['a', 'b', 'c'], ['b', 'c', 'd'])).toBe(2);
  });

  it('picks candidate with highest style overlap', () => {
    const best = svc.pickBestCandidate(
      ['casual', 'mic_ok', 'korean'],
      [
        { id: '1', playStyles: ['tryhard'] },
        { id: '2', playStyles: ['casual', 'korean'] },
        { id: '3', playStyles: ['casual'] },
      ],
      true,
    );
    expect(best?.id).toBe('2');
  });

  it('returns null when overlap required and none match', () => {
    const best = svc.pickBestCandidate(
      ['casual'],
      [{ id: '1', playStyles: ['tryhard'] }],
      true,
    );
    expect(best).toBeNull();
  });

  it('falls back to FIFO when overlap not required', () => {
    const best = svc.pickBestCandidate(
      ['casual'],
      [
        { id: '1', playStyles: ['tryhard'] },
        { id: '2', playStyles: ['ranked'] },
      ],
      false,
    );
    expect(best?.id).toBe('1');
  });
});

describe('ChatService validateContent (unit)', () => {
  const svc = Object.create(ChatService.prototype) as ChatService;

  it('rejects empty messages', () => {
    expect(() => svc.validateContent('   ')).toThrow(BadRequestException);
  });

  it('rejects oversized messages', () => {
    expect(() => svc.validateContent('x'.repeat(501), 500)).toThrow(
      BadRequestException,
    );
  });

  it('filters profanity', () => {
    const out = svc.validateContent('hello fuck world');
    expect(out.toLowerCase()).not.toContain('fuck');
    expect(filterProfanity('시발')).toMatch(/\*+/);
  });

  it('accepts normal messages', () => {
    expect(svc.validateContent('게임 시작!')).toBe('게임 시작!');
  });
});
