import common from '@ohos.app.ability.common';
import { preferences } from '@kit.ArkData';
import { GameState } from './GameTypes';

const STORE_NAME: string = 'library_mystery';
const STATE_KEY: string = 'game_state';

export class GameStorage {
  private context: common.UIAbilityContext;
  private store: preferences.Preferences | null = null;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  private getStore(): preferences.Preferences {
    if (this.store === null) {
      const options: preferences.Options = { name: STORE_NAME };
      this.store = preferences.getPreferencesSync(this.context, options);
    }
    return this.store;
  }

  load(): GameState | null {
    try {
      const value = this.getStore().getSync(STATE_KEY, '');
      if (typeof value !== 'string' || value.length === 0) {
        return null;
      }
      return this.parseState(value);
    } catch (err) {
      console.error(`Failed to load game state: ${err}`);
      return null;
    }
  }

  save(gameState: GameState): void {
    try {
      const store = this.getStore();
      store.putSync(STATE_KEY, JSON.stringify(gameState));
      store.flushSync();
    } catch (err) {
      console.error(`Failed to save game state: ${err}`);
    }
  }

  reset(): void {
    try {
      const store = this.getStore();
      store.deleteSync(STATE_KEY);
      store.flushSync();
    } catch (err) {
      console.error(`Failed to reset game state: ${err}`);
    }
  }

  private parseState(raw: string): GameState | null {
    try {
      const data = JSON.parse(raw) as GameState;
      if (!this.isValidState(data)) {
        return null;
      }
      // 旧版本存档没有接受调查状态，按已接受处理，避免读取后重复进入开场。
      if (typeof data.acceptedInvestigation !== 'boolean') {
        data.acceptedInvestigation = true;
      }
      return data;
    } catch (err) {
      console.error(`Failed to parse game state: ${err}`);
      return null;
    }
  }

  private isValidState(data: GameState): boolean {
    if (!data || !Array.isArray(data.clues) || !data.flags) {
      return false;
    }
    if (data.currentScene !== 'hall' && data.currentScene !== 'stack' &&
      data.currentScene !== 'restroom' && data.currentScene !== 'ending') {
      return false;
    }
    if (typeof data.progress !== 'number' || data.progress < 0) {
      return false;
    }
    if (typeof data.flags.talkedAdmin !== 'boolean' || typeof data.flags.drawerOpen !== 'boolean') {
      return false;
    }
    if (typeof data.finished !== 'boolean') {
      return false;
    }
    if (data.endingType !== 'none' && data.endingType !== 'secret' &&
      data.endingType !== 'report' && data.endingType !== 'surrender') {
      return false;
    }
    return true;
  }
}
