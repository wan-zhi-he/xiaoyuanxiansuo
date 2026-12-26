import common from '@ohos.app.ability.common';
import { GameState, createInitState, EndingChoice } from './GameTypes';

export class GameStorage {
  private context: common.UIAbilityContext;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  async load(): Promise<GameState> {
    // 简单的内存存储实现
    return createInitState();
  }

  save(gameState: GameState): void {
    // 简单的内存存储实现
    console.log('Game state saved:', gameState);
  }

  reset(): void {
    // 重置存储数据
    console.log('Game storage reset');
  }
}

// 新增：函数返回结果接口
export interface TalkAdminResult {
  state: GameState;
  event: 'first' | 'again' | 'confession' | 'afterConfession';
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
  action: 'choice' | 'insufficient';
  availableEndings: EndingChoice[];
}
