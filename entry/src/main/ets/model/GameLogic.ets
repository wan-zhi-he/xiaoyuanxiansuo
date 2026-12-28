import {
  GameState,
  GameFlags,
  EndingChoice,
  SceneId,
  CLUE_MAP,
  createInitState,
  TalkAdminResult,
  OpenDrawerResult,
  ObserveWindowResult,
  SubmitReasoningResult,
  AssociateCluesResult,
  DeductionClueId,
  ChooseEndingResult,
  DRAWER_PASSWORD
} from './GameTypes';

export function cloneState(s: GameState): GameState {
  const flags: GameFlags = {
    talkedAdmin: s.flags.talkedAdmin,
    drawerOpen: s.flags.drawerOpen
  };
  return {
    currentScene: s.currentScene,
    progress: s.progress,
    clues: [...s.clues],
    flags: flags,
    finished: s.finished,
    endingType: s.endingType,
    acceptedInvestigation: s.acceptedInvestigation
  };
}

export function acceptInvestigationLogic(state: GameState): GameState {
  if (state.acceptedInvestigation) {
    return cloneState(state);
  }
  const next = cloneState(state);
  next.acceptedInvestigation = true;
  return next;
}

function syncProgress(state: GameState): GameState {
  state.progress = state.clues.length + (state.flags.talkedAdmin ? 1 : 0);
  return state;
}

export function collectClueLogic(state: GameState, clueId: string): GameState {
  if (state.clues.includes(clueId)) {
    return cloneState(state);
  }
  const next = cloneState(state);
  next.clues.push(clueId);
  // 调查进度按已获得线索数量计算，首次管理员对话额外计入一次。
  return syncProgress(next);
}

export function hasAllKeyClues(state: GameState): boolean {
  return state.clues.includes('deduction_a') &&
    state.clues.includes('deduction_b') &&
    state.clues.includes('deduction_c');
}

export function hasCollectedAllClues(state: GameState): boolean {
  return state.clues.length >= CLUE_MAP.size;
}

export function talkAdminLogic(state: GameState): TalkAdminResult {
  if (state.clues.includes('deduction_a') && !state.clues.includes('deduction_c')) {
    const next = cloneState(state);
    next.flags.talkedAdmin = true;
    // 对话本身不进入线索板；管理员的坦白只用于获得线索C。
    return { state: collectClueLogic(next, 'deduction_c'), event: 'confession' };
  }
  if (state.clues.includes('deduction_c')) {
    return { state: cloneState(state), event: 'afterConfession' };
  }
  if (state.flags.talkedAdmin) {
    return { state: cloneState(state), event: 'again' };
  }
  const next = cloneState(state);
  next.flags.talkedAdmin = true;
  // 对话内容不记入线索板；首次对话并使“查看地面”出现会计入一次进度。
  return { state: syncProgress(next), event: 'first' };
}

export function openDrawerLogic(state: GameState, password: string = ''): OpenDrawerResult {
  if (state.flags.drawerOpen) {
    return { state: cloneState(state), result: 'already' };
  }
  if (!state.clues.includes('note')) {
    return { state: cloneState(state), result: 'noNote' };
  }
  if (password !== DRAWER_PASSWORD) {
    return { state: cloneState(state), result: 'wrongPassword' };
  }
  let next = cloneState(state);
  next.flags.drawerOpen = true;
  next = collectClueLogic(next, 'diary');
  return { state: next, result: 'opened' };
}

export function observeWindowLogic(state: GameState): ObserveWindowResult {
  if (!state.clues.includes('bookmark')) {
    return { state: cloneState(state), result: 'noBookmark' };
  }
  return { state: collectClueLogic(state, 'recorder'), result: 'found' };
}

const DEDUCTION_A_CLUES: string[] = ['bookmark', 'recorder', 'tea'];
const DEDUCTION_B_CLUES: string[] = ['seal', 'note', 'diary'];

function containsAllClues(selected: string[], required: string[]): boolean {
  for (let i = 0; i < required.length; i++) {
    if (!selected.includes(required[i])) {
      return false;
    }
  }
  return true;
}

export function hasAvailableAssociation(state: GameState): boolean {
  if (!state.clues.includes('deduction_a') && containsAllClues(state.clues, DEDUCTION_A_CLUES)) {
    return true;
  }
  if (!state.clues.includes('deduction_b') && containsAllClues(state.clues, DEDUCTION_B_CLUES)) {
    return true;
  }
  return false;
}

export function associateCluesLogic(state: GameState, selected: string[]): AssociateCluesResult {
  if (selected.length < 2) {
    return { state: cloneState(state), result: 'invalid', clueId: '' };
  }
  for (let i = 0; i < selected.length; i++) {
    if (!state.clues.includes(selected[i])) {
      return { state: cloneState(state), result: 'failed', clueId: '' };
    }
  }
  let clueId: DeductionClueId | '' = '';
  if (containsAllClues(selected, DEDUCTION_A_CLUES)) {
    clueId = 'deduction_a';
  } else if (containsAllClues(selected, DEDUCTION_B_CLUES)) {
    clueId = 'deduction_b';
  }
  if (clueId === '') {
    return { state: cloneState(state), result: 'failed', clueId: '' };
  }
  if (state.clues.includes(clueId)) {
    return { state: cloneState(state), result: 'already', clueId: clueId };
  }
  // 联想出的线索同样计入线索板和调查进度。
  return { state: collectClueLogic(state, clueId), result: 'success', clueId: clueId };
}

export function goSceneLogic(state: GameState, scene: SceneId): GameState {
  const next = cloneState(state);
  next.currentScene = scene;
  return next;
}

export function getAvailableEndings(state: GameState): EndingChoice[] {
  const endings: EndingChoice[] = [];
  if (state.clues.includes('deduction_a')) {
    endings.push('report');
  }
  if (state.clues.includes('deduction_b')) {
    endings.push('secret');
  }
  if (state.clues.includes('deduction_c')) {
    endings.push('surrender');
  }
  return endings;
}

export function chooseEndingLogic(state: GameState, type: EndingChoice): ChooseEndingResult {
  if (!getAvailableEndings(state).includes(type)) {
    return { state: cloneState(state), result: 'locked' };
  }
  const next = cloneState(state);
  next.currentScene = 'ending';
  next.finished = true;
  next.endingType = type;
  return { state: next, result: 'chosen' };
}

export function submitReasoningLogic(state: GameState): SubmitReasoningResult {
  const endings: EndingChoice[] = getAvailableEndings(state);
  if (endings.length === 0) {
    return { state: cloneState(state), action: 'insufficient', availableEndings: endings };
  }
  return { state: cloneState(state), action: 'choice', availableEndings: endings };
}

export function getClueText(clueId: string): string {
  const item = CLUE_MAP.get(clueId);
  return item ? `${item.name}：${item.desc}` : '';
}

export { createInitState };
