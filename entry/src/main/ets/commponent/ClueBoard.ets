import { CLUE_MAP, ClueItem } from '../model/GameTypes';
import { getClueArt } from '../model/ClueArt';

/**
 * 线索板：深色手记风格的全屏面板。
 * 每条线索陈列缩小的插画缩略图、名字和具体信息，和获得线索时的展示风格统一。
 */
@Component
export struct ClueBoard {
  @Prop clues: string[];
  @State associating: boolean = false;
  @State selectedClues: string[] = [];
  @State associationNotice: string = '';
  onClose: () => void = () => {};
  onAssociate: (clueIds: string[]) => void = () => {};

  private clueName(id: string): string {
    const item: ClueItem | undefined = CLUE_MAP.get(id);
    return item ? item.name : '';
  }

  private clueDesc(id: string): string {
    const item: ClueItem | undefined = CLUE_MAP.get(id);
    return item ? item.desc : '';
  }

  private isSelected(id: string): boolean {
    return this.selectedClues.includes(id);
  }

  private stopAssociation(): void {
    this.associating = false;
    this.selectedClues = [];
    this.associationNotice = '';
  }

  private toggleClue(id: string): void {
    if (!this.associating) {
      return;
    }
    this.associationNotice = '';
    if (this.selectedClues.includes(id)) {
      this.selectedClues = this.selectedClues.filter((item: string) => item !== id);
      return;
    }
    if (this.selectedClues.length >= 3) {
      this.associationNotice = '最多选择 3 条线索，请先取消一条';
      return;
    }
    this.selectedClues = [...this.selectedClues, id];
  }

  private associationTip(): string {
    if (this.associationNotice.length > 0) {
      return this.associationNotice;
    }
    const count: number = this.selectedClues.length;
    if (count === 0) {
      return '请选择 3 条线索，选好后再次点击「联想」';
    }
    if (count < 3) {
      return `已选择 ${count}/3 条线索`;
    }
    return '已选满 3 条，再次点击「联想」确认';
  }

  private handleAssociationTap(): void {
    if (!this.associating) {
      this.associating = true;
      this.selectedClues = [];
      this.associationNotice = '';
      return;
    }
    if (this.selectedClues.length !== 3) {
      this.associationNotice = '请选择 3 条线索';
      return;
    }
    const selected: string[] = [...this.selectedClues];
    this.selectedClues = [];
    this.associationNotice = '';
    this.onAssociate(selected);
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
            Text(`已收集 ${this.clues.length} 条`)
              .fontSize(13)
              .fontColor('#E4AE6D')
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .backgroundColor('#332A1820')
              .border({ width: 1, color: '#40D8A86B' })
              .borderRadius(14);
          }
          .alignItems(HorizontalAlign.Start);

          Blank();

          Button('联想')
            .height(36)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.associating ? '#2A1620' : '#FFE6B8')
            .backgroundColor(this.associating ? '#E4B06B' : '#592A1820')
            .border({ width: 1, color: this.associating ? '#FFE9C9' : '#66D8A86B' })
            .borderRadius(18)
            .padding({ left: 18, right: 18 })
            .onClick(() => this.handleAssociationTap());
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);

        Divider()
          .color('#33D8A86B')
          .margin({ top: 14, bottom: 14 });

        if (this.associating) {
          Row({ space: 8 }) {
            Text(this.associationTip())
              .fontSize(13)
              .fontColor(this.associationNotice.length > 0 ? '#FFB4A4' : '#E4AE6D')
              .lineHeight(20)
              .layoutWeight(1);
            Button('退出')
              .height(28)
              .fontSize(12)
              .fontColor('#E4AE6D')
              .backgroundColor('#33140C12')
              .border({ width: 1, color: '#40D8A86B' })
              .borderRadius(14)
              .onClick(() => this.stopAssociation());
          }
          .width('100%')
          .padding({ left: 12, right: 8, top: 8, bottom: 8 })
          .alignItems(VerticalAlign.Center)
          .backgroundColor('#332A1820')
          .border({ width: 1, color: '#40D8A86B' })
          .borderRadius(14)
          .margin({ bottom: 10 });
        }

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
                Row({ space: 10 }) {
                  Image(getClueArt(id))
                    .width(68)
                    .height(68)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(12)
                    .border({
                      width: 1,
                      color: this.isSelected(id) ? '#F2D49A' : '#66D8A86B'
                    });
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
                  if (this.associating) {
                    Text(this.isSelected(id) ? '✓' : '')
                      .width(26)
                      .height(26)
                      .lineHeight(26)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#2A1620')
                      .textAlign(TextAlign.Center)
                      .backgroundColor(this.isSelected(id) ? '#E4B06B' : '#33140C12')
                      .border({ width: 1, color: this.isSelected(id) ? '#FFE9C9' : '#66D8A86B' })
                      .borderRadius(13);
                  }
                }
                .width('100%')
                .padding(11)
                .alignItems(VerticalAlign.Center)
                .backgroundColor(this.isSelected(id) ? '#CC3C202B' : '#99241620')
                .border({
                  width: this.isSelected(id) ? 2 : 1,
                  color: this.isSelected(id) ? '#F2D49A' : '#26D8A86B'
                })
                .borderRadius(16)
                .onClick(() => this.toggleClue(id));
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
