@Component
export struct MessageDialog {
  @Prop title: string;
  @Prop content: string;
  onClose: () => void = () => {};

  build() {
    Column() {
      Text(this.title)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 10 });
      Text(this.content)
        .fontSize(16);
      Button('关闭')
        .margin({ top: 16 })
        .onClick(() => this.onClose());
    }
    .width('80%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 8 });
  }
}

@Component
export struct EndingChoiceDialog {
  onChoose: (type: 'secret' | 'report') => void = () => {};
  onCancel: () => void = () => {};

  build() {
    Column({ space: 16 }) {
      Text('做出你的判断')
        .fontSize(20)
        .fontWeight(FontWeight.Bold);
      Text('线索已集齐，你选择如何处置这份遗稿？')
        .fontSize(16);
      Button('善意隐瞒：尊重老人意愿，保守秘密')
        .onClick(() => this.onChoose('secret'));
      Button('公开真相：上报馆方，找回遗稿')
        .onClick(() => this.onChoose('report'));
      Button('再想想')
        .margin({ top: 8 })
        .onClick(() => this.onCancel());
    }
    .width('85%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 8 });
  }
}
