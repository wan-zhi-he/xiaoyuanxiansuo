import { CLUE_MAP, ClueItem } from '../model/GameTypes';
import { getClueArt } from '../model/ClueArt';

/**
 * 获得新线索时的全屏展示。
 * 画面中央只保留两样东西：统一重绘后的线索图和线索名字。
 * 轻触屏幕任意位置即可收起，线索会自动出现在线索板中。
 */
@Component
export struct ClueReveal {
  @Prop clueId: string;
  onDismiss: () => void = () => {};

  private clueName(): string {
    const item: ClueItem | undefined = CLUE_MAP.get(this.clueId);
    return item ? item.name : '';
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        Image(getClueArt(this.clueId))
          .width('80%')
          .aspectRatio(1)
          .objectFit(ImageFit.Contain)
          .borderRadius(18)
          .shadow({ radius: 36, color: '#80E6A866', offsetX: 0, offsetY: 10 });
        Text(this.clueName())
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE6B8')
          .letterSpacing(5)
          .margin({ top: 24 })
          .textShadow({ radius: 16, color: '#99E0A45C', offsetX: 0, offsetY: 2 });
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF12090F')
    .onClick(() => this.onDismiss());
  }
}
