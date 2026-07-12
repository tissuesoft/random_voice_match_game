/** MVP play-style tags used in matching */
export const PLAY_STYLE_TAGS = [
  'casual', // 즐겜
  'tryhard', // 빡겜
  'ranked', // 랭크
  'normal', // 일반
  'newbie_welcome', // 뉴비 환영
  'pro_welcome', // 고수 환영
  'mic_ok', // 마이크 가능
  'mic_required', // 마이크 필수
  'age_20_plus', // 20세 이상
  'korean', // 한국어
] as const;

export type PlayStyleTag = (typeof PLAY_STYLE_TAGS)[number];

export const PLAY_STYLE_LABELS_KO: Record<PlayStyleTag, string> = {
  casual: '즐겜',
  tryhard: '빡겜',
  ranked: '랭크',
  normal: '일반',
  newbie_welcome: '뉴비 환영',
  pro_welcome: '고수 환영',
  mic_ok: '마이크 가능',
  mic_required: '마이크 필수',
  age_20_plus: '20세 이상',
  korean: '한국어',
};

export const SEED_GAMES = [
  { slug: 'lol', name: 'League of Legends', nameKo: '리그 오브 레전드', iconKey: 'lol', sortOrder: 1 },
  { slug: 'valorant', name: 'VALORANT', nameKo: '발로란트', iconKey: 'valorant', sortOrder: 2 },
  { slug: 'pubg', name: 'PUBG', nameKo: '배틀그라운드', iconKey: 'pubg', sortOrder: 3 },
  { slug: 'lostark', name: 'Lost Ark', nameKo: '로스트아크', iconKey: 'lostark', sortOrder: 4 },
  { slug: 'maplestory', name: 'MapleStory', nameKo: '메이플스토리', iconKey: 'maple', sortOrder: 5 },
  { slug: 'brawlstars', name: 'Brawl Stars', nameKo: '브롤스타즈', iconKey: 'brawl', sortOrder: 6 },
  { slug: 'fconline', name: 'FC Online', nameKo: 'FC 온라인', iconKey: 'fc', sortOrder: 7 },
  { slug: 'pubgmobile', name: 'PUBG Mobile', nameKo: '배그 모바일', iconKey: 'pubgm', sortOrder: 8 },
  { slug: 'genshin', name: 'Genshin Impact', nameKo: '원신', iconKey: 'genshin', sortOrder: 9 },
] as const;

export const PROFANITY_WORDS = [
  '시발',
  '씨발',
  '병신',
  '개새끼',
  'fuck',
  'shit',
  'bitch',
];
