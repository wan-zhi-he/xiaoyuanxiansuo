import {
  GameState,
  GameFlags,
  EndingType,
  SceneId,
  CLUE_MAP,
  createInitState,
  TOTAL_PROGRESS,
  TalkAdminResult,
  OpenDrawerResult,
  ObserveWindowResult,
  SubmitReasoningResult,
  AssociateCluesResult,
  DeductionClueId,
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
    endingType: s.endingType
  };
}

export function collectClueLogic(state: GameState, clueId: string): GameState {
  if (state.clues.includes(clueId)) {
    return cloneState(state);
  }
  const next = cloneState(state);
  next.clues.push(clueId);
  next.progress = next.progress + 1;
  return next;
}

export function talkAdminLogic(state: GameState): TalkAdminResult {
  if (state.flags.talkedAdmin) {
    return { state: cloneState(state), firstTime: false };
  }
  const next = cloneState(state);
  next.flags.talkedAdmin = true;
  next.progress = next.progress + 1;
  return { state: next, firstTime: true };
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

function matchesSelected(selected: string[], first: string, second: string, third: string): boolean {
  return selected.length === 3 && selected.includes(first) && selected.includes(second) && selected.includes(third);
}

export function associateCluesLogic(state: GameState, selected: string[]): AssociateCluesResult {
  if (selected.length !== 3) {
    return { state: cloneState(state), result: 'invalid', clueId: '' };
  }
  for (let i = 0; i < selected.length; i++) {
    if (!state.clues.includes(selected[i])) {
      return { state: cloneState(state), result: 'failed', clueId: '' };
    }
  }
  let clueId: DeductionClueId | '' = '';
  if (matchesSelected(selected, 'bookmark', 'recorder', 'tea')) {
    clueId = 'deduction_a';
  } else if (matchesSelected(selected, 'seal', 'note', 'diary')) {
    clueId = 'deduction_b';
  }
  if (clueId === '') {
    return { state: cloneState(state), result: 'failed', clueId: '' };
  }
  if (state.clues.includes(clueId)) {
    return { state: cloneState(state), result: 'already', clueId: clueId };
  }
  // 联想线索是额外发现，只加入线索板，不占用原有 7 点调查进度。
  const next = cloneState(state);
  next.clues.push(clueId);
  return { state: next, result: 'success', clueId: clueId };
}

export function goSceneLogic(state: GameState, scene: SceneId): GameState {
  const next = cloneState(state);
  next.currentScene = scene;
  return next;
}

export function autoEndingLogic(state: GameState): EndingType {
  const hasDiary = state.clues.includes('diary');
  const hasSeal = state.clues.includes('seal');
  const hasRecorder = state.clues.includes('recorder');
  if (hasRecorder) {
    return 'report';
  }
  if (hasDiary && hasSeal) {
    return 'secret';
  }
  return 'none';
}

export function chooseEndingLogic(state: GameState, type: 'secret' | 'report'): GameState {
  const next = cloneState(state);
  next.currentScene = 'ending';
  next.finished = true;
  next.endingType = type;
  return next;
}

export function submitReasoningLogic(state: GameState): SubmitReasoningResult {
  if (state.progress >= TOTAL_PROGRESS) {
    return { state: cloneState(state), action: 'choice', ending: 'none' };
  }
  const auto = autoEndingLogic(state);
  if (auto === 'none') {
    return { state: cloneState(state), action: 'insufficient', ending: 'none' };
  }
  return { state: chooseEndingLogic(state, auto), action: 'auto', ending: auto };
}

export function getClueText(clueId: string): string {
  const item = CLUE_MAP.get(clueId);
  return item ? `${item.name}：${item.desc}` : '';
}

export { createInitState };
