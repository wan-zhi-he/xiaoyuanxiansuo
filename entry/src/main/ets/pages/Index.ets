import common from '@ohos.app.ability.common';
import { GameState, createInitState, TOTAL_PROGRESS } from '../model/GameTypes';
import {
  collectClueLogic,
  talkAdminLogic,
  openDrawerLogic,
  observeWindowLogic,
  goSceneLogic,
  chooseEndingLogic,
  submitReasoningLogic,
  getClueText
} from '../model/GameLogic';
import { GameStorage } from '../model/GameStorage';
import { MessageDialog, EndingChoiceDialog } from '../commponent/Dialogs';
import { ClueBoard } from '../commponent/ClueBoard';

@Entry
@Component
struct Index {
  @State gameState: GameState = createInitState();
  @State showClueBoard: boolean = false;
  @State showMsgDialog: boolean = false;
  @State showEndingChoice: boolean = false;
  @State msgTitle: string = '';
  @State msgContent: string = '';

  private storage: GameStorage | null = null;

  aboutToAppear(): void {
    const ctx = getContext(this) as common.UIAbilityContext;
    this.storage = new GameStorage(ctx);
    this.storage.load().then((s: GameState) => {
      this.gameState = s;
    });
  }

  private persist(): void {
    if (this.storage) {
      this.storage.save(this.gameState);
    }
  }

  private showMessage(title: string, content: string): void {
    this.msgTitle = title;
    this.msgContent = content;
    this.showMsgDialog = true;
  }

  private applyState(next: GameState): void {
    this.gameState = next;
    this.persist();
  }

  private onCollectClue(clueId: string): void {
    const next = collectClueLogic(this.gameState, clueId);
    if (next.clues.length === this.gameState.clues.length) {
      return;
    }
    this.applyState(next);
    this.showMessage('获得线索', getClueText(clueId));
  }

  private onReset(): void {
    if (this.storage) {
      this.storage.reset();
    }
    this.gameState = createInitState();
    this.showMessage('提示', '你重新开始调查。');
  }

  build() {
    Stack() {
      if (this.gameState.currentScene === 'hall') {
        Image($rawfile('beijing/hall.png'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover);
      } else if (this.gameState.currentScene === 'stack') {
        Image($rawfile('beijing/stack.png'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover);
      } else if (this.gameState.currentScene === 'restroom') {
        Image($rawfile('beijing/restroom.png'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover);
      }

      Column() {
        Row() {
          Text(`调查进度：${this.gameState.progress}/${TOTAL_PROGRESS}`)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFE9C9');
          Progress({ value: this.gameState.progress, total: TOTAL_PROGRESS })
            .width('60%')
            .color('#E4AE6D');
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 14, bottom: 12 })
        .backgroundColor('#B8120910');

        Stack({ alignContent: Alignment.Top }) {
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

        Row({ space: 12 }) {
          Button('查看线索板')
            .fontSize(15)
            .fontColor('#FFE9C9')
            .backgroundColor('#D92B141F')
            .border({ width: 1, color: '#66D8A86B' })
            .borderRadius(22)
            .height(42)
            .layoutWeight(1)
            .onClick(() => { this.showClueBoard = true; });
          Button('重新调查')
            .fontSize(15)
            .fontColor('#FFE9C9')
            .backgroundColor('#B323131B')
            .border({ width: 1, color: '#40D8A86B' })
            .borderRadius(22)
            .height(42)
            .layoutWeight(1)
            .onClick(() => this.onReset());
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 10, bottom: 16 });

        if (this.showMsgDialog) {
          MessageDialog({
            title: this.msgTitle,
            content: this.msgContent,
            onClose: () => { this.showMsgDialog = false; }
          });
        }
        if (this.showClueBoard) {
          ClueBoard({
            clues: this.gameState.clues,
            onClose: () => { this.showClueBoard = false; }
          });
        }
        if (this.showEndingChoice) {
          EndingChoiceDialog({
            onChoose: (type: 'secret' | 'report') => {
              this.showEndingChoice = false;
              this.applyState(chooseEndingLogic(this.gameState, type));
            },
            onCancel: () => { this.showEndingChoice = false; }
          });
        }
      }
      .width('100%')
      .height('100%');
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1A0D16');
  }

  @Builder HallView() {
    Column({ space: 12 }) {
      Text('【旧图书馆 · 借阅大厅】')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFE6B8')
        .textShadow({ radius: 10, color: '#E6110810', offsetX: 0, offsetY: 2 });
      Button('询问管理员')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => {
          const r = talkAdminLogic(this.gameState);
          if (!r.firstTime) {
            this.showMessage('提示', '管理员：该说的我都说了。');
            return;
          }
          this.applyState(r.state);
          this.showMessage('提示', '管理员：老先生昨天来过，神色低落。地上好像落下一张纸。');
        });
      Button('查看地面')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => this.onCollectClue('note'));
      Button('前往书库夹层')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => this.applyState(goSceneLogic(this.gameState, 'stack')));
    }
    .margin({ top: 16 });
  }

  @Builder StackView() {
    Column({ space: 12 }) {
      Text('【旧图书馆 · 书库夹层】')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFE6B8')
        .textShadow({ radius: 10, color: '#E6110810', offsetX: 0, offsetY: 2 });
      Button('翻找书架')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => this.onCollectClue('bookmark'));
      Button('查看角落木盒')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => this.onCollectClue('seal'));
      Button('前往休息室')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => this.applyState(goSceneLogic(this.gameState, 'restroom')));
      Button('返回大厅')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => this.applyState(goSceneLogic(this.gameState, 'hall')));
    }
    .margin({ top: 16 });
  }

  @Builder RestroomView() {
    Column({ space: 12 }) {
      Text('【旧图书馆 · 馆员休息室】')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFE6B8')
        .textShadow({ radius: 10, color: '#E6110810', offsetX: 0, offsetY: 2 });
      Button('查看桌面')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => this.onCollectClue('tea'));
      Button('尝试打开抽屉')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => {
          const r = openDrawerLogic(this.gameState);
          if (r.result === 'already') {
            this.showMessage('提示', '抽屉已经空了。');
          } else if (r.result === 'noNote') {
            this.showMessage('提示', '抽屉上锁了，需要提示才能打开。');
          } else {
            this.applyState(r.state);
            this.showMessage('获得线索', getClueText('diary'));
          }
        });
      Button('观察窗台')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => {
          const r = observeWindowLogic(this.gameState);
          if (r.result === 'noBookmark') {
            this.showMessage('提示', '光线太暗，看不清窗台物品。');
          } else {
            this.applyState(r.state);
            this.showMessage('获得线索', getClueText('recorder'));
          }
        });
      Button('提交推理，做出判断')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#E08A3B36')
        .border({ width: 1, color: '#99F3C889' })
        .borderRadius(12)
        .onClick(() => {
          const r = submitReasoningLogic(this.gameState);
          if (r.action === 'choice') {
            this.showEndingChoice = true;
          } else if (r.action === 'insufficient') {
            this.showMessage('提示', '证据不足，还不能下定论，继续搜集线索。');
          } else {
            this.applyState(r.state);
          }
        });
      Button('返回书库夹层')
        .height(42)
        .fontSize(15)
        .fontColor('#FFF3DD')
        .backgroundColor('#D92A131C')
        .border({ width: 1, color: '#66E2B479' })
        .borderRadius(12)
        .onClick(() => this.applyState(goSceneLogic(this.gameState, 'stack')));
    }
    .margin({ top: 16 });
  }

  @Builder EndingView() {
    Column({ space: 20 }) {
      Text('【推理结论】')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFE0A6');
      if (this.gameState.endingType === 'secret') {
        Text('结局：善意隐瞒\n你判断老人主动藏起遗稿，不愿作品被商业化。你选择尊重他的意愿，保守秘密。')
          .fontColor('#FFF3E2');
      } else {
        Text('结局：公开真相\n录音证明临时工私自转移手稿，你上报馆方，找回遗稿。')
          .fontColor('#FFF3E2');
      }
      Button('重新开始')
        .fontColor('#2A1620')
        .backgroundColor('#E4B06B')
        .borderRadius(22)
        .onClick(() => this.onReset());
    }
    .width('88%')
    .padding({ left: 22, right: 22, top: 24, bottom: 24 })
    .margin({ top: 180 })
    .backgroundColor('#D921101A')
    .border({ width: 1, color: '#66D8A86B' })
    .borderRadius(22);
  }
}
