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
export struct EndingChoiceDialog {
  onChoose: (type: 'secret' | 'report') => void = () => {};
  onCancel: () => void = () => {};

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column({ space: 14 }) {
        Text('做出你的判断')
          .fontSize(23)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE0A6')
          .letterSpacing(2);
        Text('线索已集齐，你选择如何处置这份遗稿？')
          .fontSize(15)
          .fontColor('#E5D0BC')
          .lineHeight(24)
          .textAlign(TextAlign.Center);

        Button('善意隐瞒：尊重老人意愿，保守秘密')
          .width('100%')
          .height(46)
          .fontSize(15)
          .fontColor('#FFE7C2')
          .backgroundColor('#4D2A1A22')
          .border({ width: 1, color: '#66D8A86B' })
          .borderRadius(16)
          .onClick(() => this.onChoose('secret'));
        Button('公开真相：上报馆方，找回遗稿')
          .width('100%')
          .height(46)
          .fontSize(15)
          .fontColor('#FFE7C2')
          .backgroundColor('#4D2A1A22')
          .border({ width: 1, color: '#66D8A86B' })
          .borderRadius(16)
          .onClick(() => this.onChoose('report'));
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
