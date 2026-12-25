import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

interface ClueItem {
  name: string;
  desc: string;
}

class GameFlags {
  talkedAdmin: boolean = false;
  drawerOpen: boolean = false;
}

interface GameState {
  currentScene: 'hall' | 'stack' | 'restroom' | 'ending';
  progress: number;
  clues: string[];
  flags: GameFlags;
  finished: boolean;
  endingType: 'none' | 'secret' | 'report';
}

function createClueMap(): Map<string, ClueItem> {
  const m = new Map<string, ClueItem>();
  m.set('note', { name: '褪色便签', desc: '写着：抽屉密码藏在熟悉的句子里' });
  m.set('bookmark', { name: '破损书签', desc: '老馆员自制书签，上面有窗口标记' });
  m.set('tea', { name: '半杯凉茶', desc: '茶水还微凉，离开时间不长' });
  m.set('diary', { name: '抽屉日记', desc: '记录他不想手稿被商业出版' });
  m.set('recorder', { name: '窗边录音笔', desc: '录下临时工转移手稿的对话' });
  m.set('seal', { name: '藏书印章', desc: '只属于老馆员的私章' });
  return m;
}
const CLUE_MAP: Map<string, ClueItem> = createClueMap();

const TOTAL_PROGRESS: number = 7;

function createInitState(): GameState {
  return {
    currentScene: 'hall',
    progress: 0,
    clues: [],
    flags: new GameFlags(),
    finished: false,
    endingType: 'none'
  };
}

@Entry
@Component
struct Index {
  @State gameState: GameState = createInitState();
  @State showClueBoard: boolean = false;
  @State showMsgDialog: boolean = false;
  @State showEndingChoice: boolean = false;
  @State msgTitle: string = '';
  @State msgContent: string = '';

  private readonly prefName: string = 'detective_save';
  private context: common.UIAbilityContext | null = null;

  async loadSave(): Promise<void> {
    if (!this.context) {
      return;
    }
    try {
      const pref = await preferences.getPreferences(this.context, this.prefName);
      const raw: string = (await pref.getSync('state', '')) as string;
      if (raw) {
        const parsed = JSON.parse(raw) as GameState;
        const f = new GameFlags();
        f.talkedAdmin = parsed.flags?.talkedAdmin ?? false;
        f.drawerOpen = parsed.flags?.drawerOpen ?? false;
        const state: GameState = {
          currentScene: parsed.currentScene,
          progress: parsed.progress,
          clues: parsed.clues,
          flags: f,
          finished: parsed.finished,
          endingType: parsed.endingType ?? 'none'
        };
        this.gameState = state;
      } else {
        this.gameState = createInitState();
      }
    } catch {
      this.gameState = createInitState();
    }
  }

  async saveState(): Promise<void> {
    if (!this.context) {
      return;
    }
    const pref = await preferences.getPreferences(this.context, this.prefName);
    await pref.putSync('state', JSON.stringify(this.gameState));
    await pref.flush();
  }

  async resetGame(): Promise<void> {
    if (this.context) {
      const pref = await preferences.getPreferences(this.context, this.prefName);
      await pref.deleteSync('state');
    }
    this.gameState = createInitState();
    this.showMessage('提示', '你重新开始调查。');
  }

  showMessage(title: string, content: string): void {
    this.msgTitle = title;
    this.msgContent = content;
    this.showMsgDialog = true;
  }

  collectClue(clueId: string): void {
    if (this.gameState.clues.includes(clueId)) {
      return;
    }
    const item = CLUE_MAP.get(clueId);
    const newClues: string[] = [...this.gameState.clues, clueId];
    const newState: GameState = {
      currentScene: this.gameState.currentScene,
      progress: this.gameState.progress + 1,
      clues: newClues,
      flags: this.gameState.flags,
      finished: this.gameState.finished,
      endingType: this.gameState.endingType
    };
    this.gameState = newState;
    if (item) {
      this.showMessage('获得线索', item.name);
    }
    this.saveState();
  }

  getEnding(): 'none' | 'secret' | 'report' {
    if (this.gameState.endingType !== 'none') {
      return this.gameState.endingType;
    }
    return 'none';
  }

  autoEnding(): 'none' | 'secret' | 'report' {
    const s = this.gameState;
    const hasDiary = s.clues.includes('diary');
    const hasSeal = s.clues.includes('seal');
    const hasRecorder = s.clues.includes('recorder');
    if (hasRecorder) {
      return 'report';
    }
    if (hasDiary && hasSeal) {
      return 'secret';
    }
    return 'none';
  }

  chooseEnding(type: 'secret' | 'report'): void {
    const newState: GameState = {
      currentScene: 'ending',
      progress: this.gameState.progress,
      clues: this.gameState.clues,
      flags: this.gameState.flags,
      finished: true,
      endingType: type
    };
    this.gameState = newState;
    this.showEndingChoice = false;
    this.saveState();
  }

  goScene(scene: 'hall' | 'stack' | 'restroom' | 'ending'): void {
    const newState: GameState = {
      currentScene: scene,
      progress: this.gameState.progress,
      clues: this.gameState.clues,
      flags: this.gameState.flags,
      finished: this.gameState.finished,
      endingType: this.gameState.endingType
    };
    this.gameState = newState;
    this.saveState();
  }

  aboutToAppear(): void {
    this.context = getContext(this) as common.UIAbilityContext;
    this.loadSave();
  }

  build() {
    Column() {
      Row() {
        Text(`调查进度：${this.gameState.progress}/${TOTAL_PROGRESS}`)
          .fontSize(16);
        Progress({ value: this.gameState.progress, total: TOTAL_PROGRESS })
          .width('60%');
      }
      .width('100%')
      .padding(10);

      Stack() {
        if (this.gameState.currentScene === 'hall') {
          this.HallView();
        } else if (this.gameState.currentScene === 'stack') {
          this.StackView();
        } else if (this.gameState.currentScene === 'restroom') {
          this.RestroomView();
        } else if (this.gameState.currentScene === 'ending') {
          this.EndingView();
        }
      }
      .width('100%')
      .layoutWeight(1)
      .animation({ duration: 300, curve: Curve.EaseInOut });

      Row() {
        Button('查看线索板')
          .onClick(() => { this.showClueBoard = true; });
        Button('重新调查')
          .onClick(() => { this.resetGame(); });
      }
      .padding(10);

      if (this.showMsgDialog) {
        this.MessageDialog();
      }
      if (this.showClueBoard) {
        this.ClueBoard();
      }
      if (this.showEndingChoice) {
        this.EndingChoiceDialog();
      }
    }
    .width('100%')
    .height('100%');
  }

  @Builder MessageDialog() {
    Column() {
      Text(this.msgTitle)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 10 });
      Text(this.msgContent)
        .fontSize(16);
      Button('关闭')
        .margin({ top: 16 })
        .onClick(() => { this.showMsgDialog = false; });
    }
    .width('80%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 8 });
  }

  @Builder EndingChoiceDialog() {
    Column({ space: 16 }) {
      Text('做出你的判断')
        .fontSize(20)
        .fontWeight(FontWeight.Bold);
      Text('线索已集齐，你选择如何处置这份遗稿？')
        .fontSize(16);
      Button('善意隐瞒：尊重老人意愿，保守秘密')
        .onClick(() => { this.chooseEnding('secret'); });
      Button('公开真相：上报馆方，找回遗稿')
        .onClick(() => { this.chooseEnding('report'); });
      Button('再想想')
        .margin({ top: 8 })
        .onClick(() => { this.showEndingChoice = false; });
    }
    .width('85%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 8 });
  }

  @Builder HallView() {
    Column({ space: 16 }) {
      Text('【旧图书馆 · 借阅大厅】')
        .fontSize(20)
        .fontWeight(FontWeight.Bold);
      Button('询问管理员')
        .onClick(() => {
          if (this.gameState.flags.talkedAdmin) {
            this.showMessage('提示', '管理员：该说的我都说了。');
          } else {
            this.showMessage('提示', '管理员：老先生昨天来过，神色低落。地上好像落下一张纸。');
            const f = new GameFlags();
            f.talkedAdmin = true;
            f.drawerOpen = this.gameState.flags.drawerOpen;
            const newState: GameState = {
              currentScene: this.gameState.currentScene,
              progress: this.gameState.progress + 1,
              clues: this.gameState.clues,
              flags: f,
              finished: this.gameState.finished,
              endingType: this.gameState.endingType
            };
            this.gameState = newState;
            this.saveState();
          }
        });
      Button('查看地面')
        .onClick(() => this.collectClue('note'));
      Button('前往书库夹层')
        .onClick(() => this.goScene('stack'));
    }
  }

  @Builder StackView() {
    Column({ space: 16 }) {
      Text('【旧图书馆 · 书库夹层】')
        .fontSize(20)
        .fontWeight(FontWeight.Bold);
      Button('翻找书架')
        .onClick(() => this.collectClue('bookmark'));
      Button('查看角落木盒')
        .onClick(() => this.collectClue('seal'));
      Button('前往休息室')
        .onClick(() => this.goScene('restroom'));
      Button('返回大厅')
        .onClick(() => this.goScene('hall'));
    }
  }

  @Builder RestroomView() {
    Column({ space: 16 }) {
      Text('【旧图书馆 · 馆员休息室】')
        .fontSize(20)
        .fontWeight(FontWeight.Bold);
      Button('查看桌面')
        .onClick(() => this.collectClue('tea'));
      Button('尝试打开抽屉')
        .onClick(() => {
          if (this.gameState.flags.drawerOpen) {
            this.showMessage('提示', '抽屉已经空了。');
          } else if (this.gameState.clues.includes('note')) {
            const f = new GameFlags();
            f.talkedAdmin = this.gameState.flags.talkedAdmin;
            f.drawerOpen = true;
            const newState: GameState = {
              currentScene: this.gameState.currentScene,
              progress: this.gameState.progress,
              clues: this.gameState.clues,
              flags: f,
              finished: this.gameState.finished,
              endingType: this.gameState.endingType
            };
            this.gameState = newState;
            this.collectClue('diary');
          } else {
            this.showMessage('提示', '抽屉上锁了，需要提示才能打开。');
          }
        });
      Button('观察窗台')
        .onClick(() => {
          if (this.gameState.clues.includes('bookmark')) {
            this.collectClue('recorder');
          } else {
            this.showMessage('提示', '光线太暗，看不清窗台物品。');
          }
        });
      Button('提交推理，做出判断')
        .onClick(() => {
          if (this.gameState.progress >= TOTAL_PROGRESS) {
            this.showEndingChoice = true;
          } else {
            const res = this.autoEnding();
            if (res === 'none') {
              this.showMessage('提示', '证据不足，还不能下定论，继续搜集线索。');
            } else {
              this.chooseEnding(res);
            }
          }
        });
      Button('返回书库夹层')
        .onClick(() => this.goScene('stack'));
    }
  }

  @Builder EndingView() {
    Column({ space: 20 }) {
      Text('【推理结论】')
        .fontSize(22)
        .fontWeight(FontWeight.Bold);
      if (this.gameState.endingType === 'secret') {
        Text('结局：善意隐瞒\n你判断老人主动藏起遗稿，不愿作品被商业化。你选择尊重他的意愿，保守秘密。');
      } else {
        Text('结局：公开真相\n录音证明临时工私自转移手稿，你上报馆方，找回遗稿。');
      }
      Button('重新开始')
        .onClick(() => this.resetGame());
    }
  }

  @Builder ClueBoard() {
    Column() {
      Text('线索板')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 10 });
      if (this.gameState.clues.length === 0) {
        Text('暂无收集到的线索');
      } else {
        List() {
          ForEach(this.gameState.clues, (id: string) => {
            ListItem() {
              ClueTextItem({ clueId: id });
            }
          }, (id: string) => id);
        }
        .height('60%');
      }
      Button('关闭')
        .onClick(() => { this.showClueBoard = false; });
    }
    .width('90%')
    .height('70%')
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 8 });
  }
}

@Component
struct ClueTextItem {
  @Prop clueId: string;

  private getClueText(): string {
    const item = CLUE_MAP.get(this.clueId);
    return item ? `${item.name}：${item.desc}` : '';
  }

  build() {
    Text(this.getClueText());
  }
}
