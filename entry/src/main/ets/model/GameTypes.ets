export interface ClueItem {
  name: string;
  desc: string;
}

export interface GameFlags {
  talkedAdmin: boolean;
  drawerOpen: boolean;
}

export function createGameFlags(): GameFlags {
  return { talkedAdmin: false, drawerOpen: false };
}

export type SceneId = 'hall' | 'stack' | 'restroom' | 'ending';
export type EndingType = 'none' | 'secret' | 'report';

export interface GameState {
  currentScene: SceneId;
  progress: number;
  clues: string[];
  flags: GameFlags;
  finished: boolean;
  endingType: EndingType;
}

export const TOTAL_PROGRESS: number = 7;
export const DRAWER_PASSWORD: string = '1234';

export function createClueMap(): Map<string, ClueItem> {
  const m = new Map<string, ClueItem>();
  m.set('note', { name: '褪色便签', desc: `抽#的##${DRAWER_PASSWORD}` });
  m.set('bookmark', { name: '破损书签', desc: '老馆员自制书签，上面有窗口标记' });
  m.set('tea', { name: '半杯凉茶', desc: '茶水还微凉，离开时间不长' });
  m.set('diary', { name: '抽屉日记', desc: '记录他不想手稿被商业出版' });
  m.set('recorder', { name: '窗边录音笔', desc: '录下临时工转移手稿的对话' });
  m.set('seal', { name: '藏书印章', desc: '只属于老馆员的私章' });
  return m;
}

export const CLUE_MAP: Map<string, ClueItem> = createClueMap();

export function createInitState(): GameState {
  return {
    currentScene: 'hall',
    progress: 0,
    clues: [],
    flags: createGameFlags(),
    finished: false,
    endingType: 'none'
  };
}

// 新增：函数返回结果接口
export interface TalkAdminResult {
  state: GameState;
  firstTime: boolean;
}

export interface OpenDrawerResult {
  state: GameState;
  result: 'already' | 'noNote' | 'wrongPassword' | 'opened';
}

export interface ObserveWindowResult {
  state: GameState;
  result: 'noBookmark' | 'found';
}

export interface SubmitReasoningResult {
  state: GameState;
  action: 'choice' | 'auto' | 'insufficient';
  ending: EndingType;
}
