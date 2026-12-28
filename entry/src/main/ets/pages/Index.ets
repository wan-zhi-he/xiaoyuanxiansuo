import common from '@ohos.app.ability.common';
import {
  GameState,
  createInitState,
  TOTAL_PROGRESS,
  EndingChoice,
  ADMIN_TESTIMONY_TEXT,
  ADMIN_CONFESSION_TEXT
} from '../model/GameTypes';
import {
  collectClueLogic,
  talkAdminLogic,
  openDrawerLogic,
  observeWindowLogic,
  goSceneLogic,
  chooseEndingLogic,
  submitReasoningLogic,
  associateCluesLogic,
  getAvailableEndings,
  hasAllKeyClues,
  hasCollectedAllClues,
  hasAvailableAssociation,
  acceptInvestigationLogic
} from '../model/GameLogic';
import { GameStorage } from '../model/GameStorage';
import { MessageDialog, EndingChoiceDialog, PasswordDialog, ConfirmDialog } from '../commponent/Dialogs';
import { ClueBoard } from '../commponent/ClueBoard';
import { ClueReveal } from '../commponent/ClueReveal';

@Entry
@Component
struct Index {
  @State gameState: GameState = createInitState();
  @State showStartScreen: boolean = true;
  @State showIntro: boolean = false;
  @State showAssociationHint: boolean = false;
  @State showClueBoard: boolean = false;
  @State showClueReveal: boolean = false;
  @State revealClueId: string = '';
  @State showMsgDialog: boolean = false;
  @State showSubmitConfirm: boolean = false;
  @State showDeleteConfirm: boolean = false;
  @State showEndingChoice: boolean = false;
  @State showPasswordDialog: boolean = false;
  @State msgTitle: string = '';
  @State msgContent: string = '';

  private storage: GameStorage | null = null;
  private associationHintTimer: number = -1;
  private lastAssociationAvailable: boolean = false;
  private pendingAssociationHint: boolean = false;

  aboutToAppear(): void {
    const ctx = getContext(this) as common.UIAbilityContext;
    this.storage = new GameStorage(ctx);
  }

  aboutToDisappear(): void {
    this.hideAssociationHint();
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
    this.refreshAssociationHint();
    this.persist();
  }

  private hideAssociationHint(): void {
    if (this.associationHintTimer !== -1) {
      clearTimeout(this.associationHintTimer);
      this.associationHintTimer = -1;
    }
    this.showAssociationHint = false;
  }

  private showAssociationHintTemporarily(): void {
    this.hideAssociationHint();
    this.showAssociationHint = true;
    this.associationHintTimer = setTimeout(() => {
      this.showAssociationHint = false;
      this.associationHintTimer = -1;
    }, 5000);
  }

  private refreshAssociationHint(): void {
    const available: boolean = hasAvailableAssociation(this.gameState);
    if (!available) {
      this.pendingAssociationHint = false;
      this.hideAssociationHint();
    } else if (!this.lastAssociationAvailable) {
      if (this.showClueReveal) {
        // 线索展示层还盖在画面上，等展示层关闭后再开始 5 秒计时。
        this.pendingAssociationHint = true;
      } else {
        this.pendingAssociationHint = false;
        this.showAssociationHintTemporarily();
      }
    }
    this.lastAssociationAvailable = available;
  }

  private flushPendingAssociationHint(): void {
    if (!this.pendingAssociationHint) {
      return;
    }
    this.pendingAssociationHint = false;
    if (hasAvailableAssociation(this.gameState)) {
      this.showAssociationHintTemporarily();
    }
  }

  private revealClue(clueId: string): void {
    this.revealClueId = clueId;
    this.showClueReveal = true;
  }

  private showNoClueMessage(): void {
    if (hasCollectedAllClues(this.gameState)) {
      this.showMessage('提示', '线索已经全部收集完了');
      return;
    }
    this.showMessage('提示', '这里没有线索了，去别的地方找找吧');
  }

  private onCollectClue(clueId: string): void {
    if (this.gameState.clues.includes(clueId)) {
      this.showNoClueMessage();
      return;
    }
    const next = collectClueLogic(this.gameState, clueId);
    if (next.clues.length === this.gameState.clues.length) {
      this.showNoClueMessage();
      return;
    }
    this.revealClue(clueId);
    this.applyState(next);
  }

  private resetTransientUi(): void {
    this.pendingAssociationHint = false;
    this.showIntro = false;
    this.showClueReveal = false;
    this.showClueBoard = false;
    this.showSubmitConfirm = false;
    this.showDeleteConfirm = false;
    this.showEndingChoice = false;
    this.showPasswordDialog = false;
    this.showMsgDialog = false;
  }

  private startNewGame(accepted: boolean): void {
    if (this.storage) {
      this.storage.reset();
    }
    let freshState = createInitState();
    if (accepted) {
      freshState = acceptInvestigationLogic(freshState);
    }
    this.gameState = freshState;
    this.refreshAssociationHint();
    this.resetTransientUi();
    if (this.storage) {
      this.storage.save(this.gameState);
    }
  }

  private onNewGame(): void {
    this.startNewGame(false);
    this.showStartScreen = false;
    this.showIntro = true;
  }

  private onAcceptInvestigation(): void {
    this.applyState(acceptInvestigationLogic(this.gameState));
    this.showIntro = false;
  }

  private onContinueGame(): void {
    if (!this.storage) {
      this.showMessage('提示', '读取存档失败，请选择“新的开始”。');
      return;
    }
    const saved = this.storage.load();
    if (saved === null) {
      this.showMessage('提示', '没有找到可用的存档，请选择“新的开始”。');
      return;
    }
    this.resetTransientUi();
    this.gameState = saved;
    this.refreshAssociationHint();
    this.showStartScreen = false;
    this.showIntro = !saved.acceptedInvestigation;
  }

  private onReset(): void {
    this.startNewGame(true);
    this.showMessage('提示', '你重新开始调查。');
  }

  private onDeleteSave(): void {
    this.showDeleteConfirm = true;
  }

  private confirmDeleteSave(): void {
    if (this.storage) {
      this.storage.reset();
    }
    this.gameState = createInitState();
    this.refreshAssociationHint();
    this.resetTransientUi();
    this.showStartScreen = true;
  }

  private onDrawerTap(): void {
    const r = openDrawerLogic(this.gameState);
    if (r.result === 'already') {
      this.showNoClueMessage();
    } else if (r.result === 'noNote') {
      this.showMessage('提示', '上面有个密码锁，但我还不知道密码');
    } else {
      this.showPasswordDialog = true;
    }
  }

  private submitDrawerPassword(password: string): boolean {
    const r = openDrawerLogic(this.gameState, password);
    if (r.result === 'wrongPassword') {
      return false;
    }
    this.showPasswordDialog = false;
    if (r.result === 'opened') {
      this.revealClue('diary');
      this.applyState(r.state);
    } else if (r.result === 'already') {
      this.showNoClueMessage();
    } else {
      this.showMessage('提示', '上面有个密码锁，但我还不知道密码');
    }
    return true;
  }

  private onAssociateClues(clueIds: string[]): void {
    const r = associateCluesLogic(this.gameState, clueIds);
    if (r.result === 'success') {
      this.showClueBoard = false;
      this.revealClue(r.clueId);
      this.applyState(r.state);
    } else if (r.result === 'already') {
      this.showMessage('联想结果', '这条线索已经联想出来了。');
    } else if (r.result === 'invalid') {
      this.showMessage('提示', '请选择两条或以上的线索');
    } else {
      this.showMessage('联想失败', '什么都没得出，再想想吧');
    }
  }

  private onTalkAdmin(): void {
    const r = talkAdminLogic(this.gameState);
    if (r.event === 'first') {
      this.applyState(r.state);
      this.showMessage('提示', `管理员：${ADMIN_TESTIMONY_TEXT}`);
      return;
    }
    if (r.event === 'again') {
      this.showMessage('提示', '管理员：该说的我都说了。');
      return;
    }
    if (r.event === 'confession') {
      this.revealClue('deduction_c');
      this.applyState(r.state);
      this.showMessage('管理员', ADMIN_CONFESSION_TEXT);
      return;
    }
    this.showMessage('管理员', '我会去自首的。老馆长把图书馆交给我，我不能一错再错。');
  }

  private canChooseEnding(type: EndingChoice): boolean {
    return getAvailableEndings(this.gameState).includes(type);
  }

  private chooseEnding(type: EndingChoice): void {
    const r = chooseEndingLogic(this.gameState, type);
    this.showEndingChoice = false;
    if (r.result === 'chosen') {
      this.applyState(r.state);
    } else {
      this.showMessage('提示', '现有线索还不足以支持这个判断。');
    }
  }

  private onSubmitReasoning(): void {
    const r = submitReasoningLogic(this.gameState);
    if (r.action === 'insufficient') {
      this.showMessage('提示', '证据不足，还不能下定论，继续搜集线索。');
      return;
    }
    if (!hasAllKeyClues(this.gameState)) {
      this.showSubmitConfirm = true;
      return;
    }
    this.showEndingChoice = true;
  }

  private sceneTitle(): string {
    if (this.gameState.currentScene === 'hall') {
      return '借阅大厅';
    }
    if (this.gameState.currentScene === 'stack') {
      return '书库夹层';
    }
    if (this.gameState.currentScene === 'restroom') {
      return '馆员休息室';
    }
    return '旧图书馆';
  }

  private goTo(scene: 'hall' | 'stack' | 'restroom'): void {
    this.applyState(goSceneLogic(this.gameState, scene));
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      if (!this.showStartScreen) {
      // 场景舞台：保持原图 1080×1920 的宽高比并以 Cover 方式铺满屏幕高度。
      // 所有热点按钮的百分比坐标都相对这张原图，因此能准确落在图中对应物体上。
      if (this.gameState.currentScene !== 'ending') {
        Stack({ alignContent: Alignment.TopStart }) {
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

          if (this.gameState.currentScene === 'hall') {
            this.HallView();
          } else if (this.gameState.currentScene === 'stack') {
            this.StackView();
          } else if (this.gameState.currentScene === 'restroom') {
            this.RestroomView();
          }
        }
        .height('100%')
        .aspectRatio(1080 / 1920);
      }

      if (this.gameState.currentScene !== 'ending') {
        Column() {
          this.TopHud();
          if (this.showAssociationHint) {
            Text('似乎可以进行联想。')
              .fontSize(13)
              .fontColor('#FFE6B8')
              .padding({ left: 16, right: 16, top: 6, bottom: 6 })
              .backgroundColor('#D92B141F')
              .border({ width: 1, color: '#66D8A86B' })
              .borderRadius(16)
              .margin({ top: 8 })
              .hitTestBehavior(HitTestMode.None);
          }
          Blank();
          this.BottomHud();
        }
        .width('100%')
        .height('100%')
        .hitTestBehavior(HitTestMode.Transparent);
      } else {
        this.EndingView();
      }

      if (this.showClueReveal) {
        ClueReveal({
          clueId: this.revealClueId,
          onDismiss: () => {
            this.showClueReveal = false;
            this.flushPendingAssociationHint();
          }
        })
      }
      if (this.showClueBoard) {
        ClueBoard({
          clues: this.gameState.clues,
          onAssociate: (clueIds: string[]) => { this.onAssociateClues(clueIds); },
          onClose: () => { this.showClueBoard = false; }
        })
      }
      if (this.showSubmitConfirm) {
        ConfirmDialog({
          title: '提示',
          content: '似乎还有线索没有收集，确定要结案吗？',
          confirmText: '确定结案',
          cancelText: '继续调查',
          onConfirm: () => {
            this.showSubmitConfirm = false;
            this.showEndingChoice = true;
          },
          onCancel: () => { this.showSubmitConfirm = false; }
        })
      }
      if (this.showDeleteConfirm) {
        ConfirmDialog({
          title: '删除存档',
          content: '确定要删除该存档？',
          confirmText: '确定删除',
          cancelText: '取消',
          onConfirm: () => { this.confirmDeleteSave(); },
          onCancel: () => { this.showDeleteConfirm = false; }
        })
      }
      if (this.showEndingChoice) {
        EndingChoiceDialog({
          canReport: this.canChooseEnding('report'),
          canSecret: this.canChooseEnding('secret'),
          canSurrender: this.canChooseEnding('surrender'),
          onChoose: (type: EndingChoice) => { this.chooseEnding(type); },
          onCancel: () => { this.showEndingChoice = false; }
        })
      }
      if (this.showPasswordDialog) {
        PasswordDialog({
          onSubmit: (password: string): boolean => this.submitDrawerPassword(password),
          onCancel: () => { this.showPasswordDialog = false; }
        })
      }
      }

      if (this.showStartScreen) {
        this.StartView();
      }
      if (this.showIntro) {
        this.IntroView();
      }
      if (this.showMsgDialog) {
        MessageDialog({
          title: this.msgTitle,
          content: this.msgContent,
          onClose: () => { this.showMsgDialog = false; }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#140A11');
  }

  @Builder StartView() {
    Stack({ alignContent: Alignment.Center }) {
      Image($rawfile('beijing/restroom.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover);

      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#B30B060B');

      Column({ space: 14 }) {
        Text('旧图书馆谜案')
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE6B8')
          .letterSpacing(4)
          .textShadow({ radius: 16, color: '#99E0A45C', offsetX: 0, offsetY: 2 });
        Text('选择开始方式')
          .fontSize(15)
          .fontColor('#E5D0BC')
          .letterSpacing(2)
          .margin({ bottom: 18 });

        Button('新的开始')
          .width('62%')
          .height(48)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A1620')
          .backgroundColor('#E4B06B')
          .borderRadius(24)
          .onClick(() => this.onNewGame());
        Button('读取存档')
          .width('62%')
          .height(48)
          .fontSize(18)
          .fontColor('#FFE9C9')
          .backgroundColor('#CC2B141F')
          .border({ width: 1, color: '#66D8A86B' })
          .borderRadius(24)
          .onClick(() => this.onContinueGame());
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center);
    }
    .width('100%')
    .height('100%');
  }

  @Builder IntroView() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#D90B060B')
        .onClick(() => {});

      Column({ space: 18 }) {
        Text('你是一名侦探爱好者，平时喜欢读写侦探故事，希望成为一名真正的侦探去破解一些案件。\n今天你和平常一样来到你常去的一座旧图书馆去借阅一些和侦探案件相关的书籍，不过在借阅的过程中，你发现你经常翻阅的一本书不见了，询问管理员后，你得知书被借走了。出于你敏锐的直觉，你察觉到管理员在回答你问题时神色有些问题。\n似乎事情没有那么简单。')
          .fontSize(17)
          .fontColor('#F5E6D3')
          .lineHeight(30)
          .letterSpacing(0.5)
          .textAlign(TextAlign.Start)
          .padding({ left: 4, right: 4 });
        Button('开始调查')
          .width('100%')
          .height(48)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A1620')
          .backgroundColor('#E4B06B')
          .borderRadius(24)
          .onClick(() => this.onAcceptInvestigation());
      }
      .width('82%')
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .height('100%');
  }

  @Builder TopHud() {
    Row() {
      Column({ space: 3 }) {
        Text('旧图书馆')
          .fontSize(11)
          .fontColor('#D9B88F')
          .letterSpacing(4);
        Text(this.sceneTitle())
          .fontSize(21)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE6B8')
          .letterSpacing(1)
          .textShadow({ radius: 10, color: '#E6110810', offsetX: 0, offsetY: 2 });
        Button('删除存档')
          .width(88)
          .height(28)
          .fontSize(11)
          .fontColor('#FFD0BD')
          .backgroundColor('#4D3A1518')
          .border({ width: 1, color: '#66D68A7A' })
          .borderRadius(14)
          .margin({ top: 4 })
          .onClick(() => this.onDeleteSave());
      }
      .alignItems(HorizontalAlign.Start);

      Blank();

      Column({ space: 6 }) {
        Text(`进度 ${this.gameState.progress}/${TOTAL_PROGRESS}`)
          .fontSize(13)
          .fontColor('#FFE9C9');
        Progress({ value: this.gameState.progress, total: TOTAL_PROGRESS })
          .width(112)
          .height(7)
          .color('#E4AE6D')
          .backgroundColor('#59B88A5E');
      }
      .alignItems(HorizontalAlign.End);
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 12, bottom: 12 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#B8120910');
  }

  @Builder BottomHud() {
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
  }

  @Builder Hotspot(label: string, left: string, top: string, widthValue: string, onTap: () => void) {
    Button(label)
      .width(widthValue)
      .height(42)
      .fontSize(15)
      .fontWeight(FontWeight.Medium)
      .fontColor('#FFF3DD')
      .backgroundColor('#D92A131C')
      .border({ width: 1, color: '#66E2B479' })
      .borderRadius(22)
      .shadow({ radius: 12, color: '#88000000', offsetX: 0, offsetY: 4 })
      .position({ x: left, y: top })
      .onClick(onTap);
  }

  @Builder HallView() {
    // 管理员：落在左侧管理员黑影的胸口位置。
    this.Hotspot('管理员', '8%', '66.5%', '24%', () => {
      this.onTalkAdmin();
    });

    // 查看地面：初始隐藏，点击管理员对话后才显示。
    if (this.gameState.flags.talkedAdmin) {
      this.Hotspot('查看地面', '34%', '82.8%', '32%', () => {
        this.onCollectClue('note');
      });
    }

    // 前往书库夹层：贴着屏幕右侧的箭头式入口。
    this.Hotspot('书库夹层->', '56%', '47.5%', '38%', () => {
      this.goTo('stack');
    });
  }

  @Builder StackView() {
    // 左上：书架
    this.Hotspot('翻找书架', '8%', '30.5%', '29%', () => {
      this.onCollectClue('bookmark');
    });

    // 左中：通往休息室
    this.Hotspot('休息室->', '70%', '51%', '24%', () => {
      this.goTo('restroom');
    });

    // 左下：返回大厅
    this.Hotspot('<-大厅', '7%', '51%', '24%', () => {
      this.goTo('hall');
    });

    // 左下角：叠在图中木盒上
    this.Hotspot('查看角落木盒', '10%', '81.7%', '32%', () => {
      this.onCollectClue('seal');
    });
  }

  @Builder RestroomView() {
    // 提交推理：保持原来的位置（屏幕中间偏上）。
    Button('提交推理，做出判断')
      .width('42%')
      .height(42)
      .fontSize(15)
      .fontWeight(FontWeight.Medium)
      .fontColor('#FFF3DD')
      .backgroundColor('#E08A3B36')
      .border({ width: 1, color: '#99F3C889' })
      .borderRadius(22)
      .shadow({ radius: 12, color: '#88000000', offsetX: 0, offsetY: 4 })
      .position({ x: '29%', y: '33.5%' })
      .onClick(() => this.onSubmitReasoning());

    // 返回书库夹层：放在屏幕左侧。
    this.Hotspot('<-书库夹层', '7%', '51%', '30%', () => {
      this.goTo('stack');
    });

    // 三个搜查热点按“窗台 → 桌面 → 抽屉”从上到下排列，与画面中的物体对应。
    // 观察窗台位于返回书库夹层的下方，正落在窗台上。
    this.Hotspot('观察窗台', '36%', '59%', '28%', () => {
      if (this.gameState.clues.includes('recorder')) {
        this.showNoClueMessage();
        return;
      }
      const r = observeWindowLogic(this.gameState);
      if (r.result === 'noBookmark') {
        this.showMessage('提示', '光线太暗，看不清窗台物品。');
      } else {
        this.revealClue('recorder');
        this.applyState(r.state);
      }
    });

    this.Hotspot('查看桌面', '36%', '68.3%', '28%', () => {
      this.onCollectClue('tea');
    });

    this.Hotspot('尝试打开抽屉', '33%', '78.5%', '34%', () => {
      this.onDrawerTap();
    });
  }

  @Builder EndingView() {
    Column({ space: 16 }) {
      Text('推 理 结 论')
        .fontSize(14)
        .fontColor('#D8B88F')
        .letterSpacing(6);
      if (this.gameState.endingType === 'secret') {
        Text('善意隐瞒')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE0A6');
        Text('你判断老人主动藏起遗稿，\n不愿作品被商业化。\n你选择尊重他的意愿，保守秘密。')
          .fontSize(16)
          .fontColor('#FFF3E2')
          .lineHeight(28)
          .textAlign(TextAlign.Center);
      } else if (this.gameState.endingType === 'report') {
        Text('公开真相')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE0A6');
        Text('录音证明临时工私自转移手稿。\n你上报馆方，找回了遗稿。')
          .fontSize(16)
          .fontColor('#FFF3E2')
          .lineHeight(28)
          .textAlign(TextAlign.Center);
      } else {
        Text('自首')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE0A6');
        Text('管理员最终选择自首，\n承认自己指使临时工偷走了手稿。\n他和临时工一起进了监狱。')
          .fontSize(16)
          .fontColor('#FFF3E2')
          .lineHeight(28)
          .textAlign(TextAlign.Center);
      }
      Button('重新开始')
        .width('62%')
        .height(44)
        .fontSize(16)
        .fontColor('#2A1620')
        .backgroundColor('#E4B06B')
        .borderRadius(22)
        .margin({ top: 10 })
        .onClick(() => this.onReset());
    }
    .width('88%')
    .padding({ left: 24, right: 24, top: 30, bottom: 26 })
    .backgroundColor('#E61E101A')
    .border({ width: 1, color: '#66D8A86B' })
    .borderRadius(26)
    .shadow({ radius: 30, color: '#99000000', offsetX: 0, offsetY: 10 })
    .align(Alignment.Center);
  }
}
