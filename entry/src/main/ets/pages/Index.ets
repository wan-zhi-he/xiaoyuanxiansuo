import { getClueText } from '../model/GameLogic';

@Component
export struct ClueBoard {
  @Prop clues: string[];
  onClose: () => void = () => {};

  build() {
    Column() {
      Text('线索板')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 10 });
      if (this.clues.length === 0) {
        Text('暂无收集到的线索');
      } else {
        List() {
          ForEach(this.clues, (id: string) => {
            ListItem() {
              Text(getClueText(id))
                .fontSize(15)
                .padding(8);
            }
          }, (id: string) => id);
        }
        .height('60%');
      }
      Button('关闭')
        .onClick(() => this.onClose());
    }
    .width('90%')
    .height('70%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 8 });
  }
}
