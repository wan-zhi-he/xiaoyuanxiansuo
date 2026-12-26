import { CLUE_MAP, ClueItem } from '../model/GameTypes';
import { getClueArt } from '../model/ClueArt';

/**
 * 线索板：深色手记风格的全屏面板。
 * 每条线索陈列缩小的插画缩略图、名字和具体信息，和获得线索时的展示风格统一。
 */
@Component
export struct ClueBoard {
  @Prop clues: string[];
  onClose: () => void = () => {};

  private clueName(id: string): string {
    const item: ClueItem | undefined = CLUE_MAP.get(id);
    return item ? item.name : '';
  }

  private clueDesc(id: string): string {
    const item: ClueItem | undefined = CLUE_MAP.get(id);
    return item ? item.desc : '';
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        Row() {
          Column({ space: 4 }) {
            Text('线索板')
              .fontSize(27)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFE6B8')
              .letterSpacing(4);
            Text('旧图书馆 · 调查手记')
              .fontSize(12)
              .fontColor('#C9AD8B')
              .letterSpacing(1);
          }
          .alignItems(HorizontalAlign.Start);

          Blank();

          Text(`已收集 ${this.clues.length} 条`)
            .fontSize(13)
            .fontColor('#E4AE6D')
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor('#332A1820')
            .border({ width: 1, color: '#40D8A86B' })
            .borderRadius(14);
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);

        Divider()
          .color('#33D8A86B')
          .margin({ top: 14, bottom: 14 });

        if (this.clues.length === 0) {
          Column({ space: 10 }) {
            Text('◇')
              .fontSize(34)
              .fontColor('#99D8A86B');
            Text('线索板还是空的')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFE3B2');
            Text('在场景里仔细搜查，获得的新线索会陈列在这里。')
              .fontSize(14)
              .fontColor('#C8B09A')
              .textAlign(TextAlign.Center)
              .lineHeight(22);
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center);
        } else {
          List({ space: 12 }) {
            ForEach(this.clues, (id: string) => {
              ListItem() {
                Row({ space: 12 }) {
                  Image(getClueArt(id))
                    .width(68)
                    .height(68)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(12)
                    .border({ width: 1, color: '#66D8A86B' });
                  Column({ space: 5 }) {
                    Text(this.clueName(id))
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#FFE3B2')
                      .letterSpacing(1);
                    Text(this.clueDesc(id))
                      .fontSize(14)
                      .fontColor('#D8C4B3')
                      .lineHeight(22)
                      .maxLines(3)
                      .textOverflow({ overflow: TextOverflow.Ellipsis });
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1);
                }
                .width('100%')
                .padding(11)
                .alignItems(VerticalAlign.Center)
                .backgroundColor('#99241620')
                .border({ width: 1, color: '#26D8A86B' })
                .borderRadius(16);
              }
            }, (id: string) => id);
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Auto)
          .edgeEffect(EdgeEffect.Spring);
        }

        Button('收起线索板')
          .width('100%')
          .height(44)
          .fontSize(16)
          .fontColor('#FFE9C9')
          .backgroundColor('#D92B141F')
          .border({ width: 1, color: '#66D8A86B' })
          .borderRadius(22)
          .margin({ top: 16 })
          .onClick(() => this.onClose());
      }
      .width('94%')
      .height('86%')
      .padding({ left: 18, right: 18, top: 22, bottom: 20 })
      .backgroundColor('#F51B0E16')
      .border({ width: 1, color: '#66D8A86B' })
      .borderRadius(26)
      .shadow({ radius: 32, color: '#99000000', offsetX: 0, offsetY: 10 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#C70B060B');
  }
}
