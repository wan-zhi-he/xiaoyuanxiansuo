import { EndingChoice } from '../model/GameTypes';

@Component
export struct MessageDialog {
  @Prop title: string;
  @Prop content: string;
  onClose: () => void = () => {};

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        Text(this.title)
          .fontSize(21)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE0A6')
          .letterSpacing(2)
          .margin({ bottom: 14 });
        Text(this.content)
          .fontSize(16)
          .fontColor('#EAD5C2')
          .lineHeight(27)
          .textAlign(TextAlign.Center);
        Button('关闭')
          .width('58%')
          .height(42)
          .fontSize(16)
          .fontColor('#2A1620')
          .backgroundColor('#E4B06B')
          .borderRadius(22)
          .margin({ top: 22 })
          .onClick(() => this.onClose());
      }
      .width('84%')
      .padding({ left: 24, right: 24, top: 26, bottom: 22 })
      .backgroundColor('#F51B0F17')
      .border({ width: 1, color: '#66D8A86B' })
      .borderRadius(24)
      .shadow({ radius: 30, color: '#99000000', offsetX: 0, offsetY: 8 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#B30B060B');
  }
}

@Component
export struct ConfirmDialog {
  @Prop title: string;
  @Prop content: string;
  @Prop confirmText: string;
  @Prop cancelText: string;
  onConfirm: () => void = () => {};
  onCancel: () => void = () => {};

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        Text(this.title)
          .fontSize(21)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE0A6')
          .letterSpacing(2)
          .margin({ bottom: 14 });
        Text(this.content)
          .fontSize(16)
          .fontColor('#EAD5C2')
          .lineHeight(27)
          .textAlign(TextAlign.Center);
        Row({ space: 12 }) {
          Button(this.cancelText)
            .layoutWeight(1)
            .height(42)
            .fontSize(15)
            .fontColor('#E4AE6D')
            .backgroundColor('#33140C12')
            .border({ width: 1, color: '#40D8A86B' })
            .borderRadius(22)
            .onClick(() => this.onCancel());
          Button(this.confirmText)
            .layoutWeight(1)
            .height(42)
            .fontSize(16)
            .fontColor('#2A1620')
            .backgroundColor('#E4B06B')
            .borderRadius(22)
            .onClick(() => this.onConfirm());
        }
        .width('100%')
        .margin({ top: 22 });
      }
      .width('84%')
      .padding({ left: 24, right: 24, top: 26, bottom: 22 })
      .backgroundColor('#F51B0F17')
      .border({ width: 1, color: '#66D8A86B' })
      .borderRadius(24)
      .shadow({ radius: 30, color: '#99000000', offsetX: 0, offsetY: 8 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#B30B060B');
  }
}

@Component
export struct PasswordDialog {
  onSubmit: (password: string) => boolean = () => false;
  onCancel: () => void = () => {};
  @State password: string = '';
  @State errorMessage: string = '';

  private submitPassword(): void {
    if (this.onSubmit(this.password)) {
      return;
    }
    this.errorMessage = '密码错误';
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        Text('输入抽屉密码')
          .fontSize(23)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE0A6')
          .letterSpacing(2);
        Text('请输入便签上的四位密码')
          .fontSize(15)
          .fontColor('#E5D0BC')
          .lineHeight(24)
          .textAlign(TextAlign.Center)
          .margin({ top: 10 });
        TextInput({ placeholder: '请输入密码', text: this.password })
          .type(InputType.Password)
          .maxLength(4)
          .width('100%')
          .height(48)
          .fontSize(20)
          .fontColor('#FFF3E2')
          .placeholderColor('#9F897B')
          .backgroundColor('#33140C12')
          .border({ width: 1, color: '#66D8A86B' })
          .borderRadius(14)
          .margin({ top: 18 })
          .onChange((value: string) => {
            this.password = value;
            if (this.errorMessage.length > 0) {
              this.errorMessage = '';
            }
          })
          .onSubmit(() => {
            this.submitPassword();
          });
        if (this.errorMessage.length > 0) {
          Text(this.errorMessage)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF9B8A')
            .margin({ top: 10 });
        }
        Row({ space: 12 }) {
          Button('取消')
            .layoutWeight(1)
            .height(42)
            .fontSize(15)
            .fontColor('#E4AE6D')
            .backgroundColor('#33140C12')
            .border({ width: 1, color: '#40D8A86B' })
            .borderRadius(22)
            .onClick(() => this.onCancel());
          Button('确认')
            .layoutWeight(1)
            .height(42)
            .fontSize(16)
            .fontColor('#2A1620')
            .backgroundColor('#E4B06B')
            .borderRadius(22)
            .onClick(() => this.submitPassword());
        }
        .width('100%')
        .margin({ top: 20 });
      }
      .width('86%')
      .padding({ left: 22, right: 22, top: 26, bottom: 22 })
      .backgroundColor('#F51B0F17')
      .border({ width: 1, color: '#66D8A86B' })
      .borderRadius(24)
      .shadow({ radius: 30, color: '#99000000', offsetX: 0, offsetY: 8 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#B30B060B');
  }
}

@Component
export struct EndingChoiceDialog {
  @Prop canReport: boolean;
  @Prop canSecret: boolean;
  @Prop canSurrender: boolean;
  onChoose: (type: EndingChoice) => void = () => {};
  onCancel: () => void = () => {};

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column({ space: 14 }) {
        Text('做出你的判断')
          .fontSize(23)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE0A6')
          .letterSpacing(2);
        Text('根据你已掌握的线索，选择最终的处置方式。')
          .fontSize(15)
          .fontColor('#E5D0BC')
          .lineHeight(24)
          .textAlign(TextAlign.Center);

        if (this.canReport) {
          Button('公开真相：上报馆方，找回遗稿')
            .width('100%')
            .height(46)
            .fontSize(15)
            .fontColor('#FFE7C2')
            .backgroundColor('#4D2A1A22')
            .border({ width: 1, color: '#66D8A86B' })
            .borderRadius(16)
            .onClick(() => { this.onChoose('report'); });
        }
        if (this.canSecret) {
          Button('善意隐瞒：尊重老人意愿，保守秘密')
            .width('100%')
            .height(46)
            .fontSize(15)
            .fontColor('#FFE7C2')
            .backgroundColor('#4D2A1A22')
            .border({ width: 1, color: '#66D8A86B' })
            .borderRadius(16)
            .onClick(() => { this.onChoose('secret'); });
        }
        if (this.canSurrender) {
          Button('自首：让管理员面对自己的罪责')
            .width('100%')
            .height(46)
            .fontSize(15)
            .fontColor('#FFE7C2')
            .backgroundColor('#4D2A1A22')
            .border({ width: 1, color: '#66D8A86B' })
            .borderRadius(16)
            .onClick(() => { this.onChoose('surrender'); });
        }
        Button('再想想')
          .width('58%')
          .height(42)
          .fontSize(15)
          .fontColor('#E4AE6D')
          .backgroundColor('#33140C12')
          .border({ width: 1, color: '#40D8A86B' })
          .borderRadius(22)
          .margin({ top: 6 })
          .onClick(() => this.onCancel());
      }
      .width('86%')
      .padding({ left: 22, right: 22, top: 26, bottom: 22 })
      .backgroundColor('#F51B0F17')
      .border({ width: 1, color: '#66D8A86B' })
      .borderRadius(24)
      .shadow({ radius: 30, color: '#99000000', offsetX: 0, offsetY: 8 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#B30B060B');
  }
}
