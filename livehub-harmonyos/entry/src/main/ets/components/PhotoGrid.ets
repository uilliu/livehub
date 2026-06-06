import { PhotoItem } from '../models/PhotoItem';

@Component
export struct PhotoGrid {
  @Prop photos: PhotoItem[] = [];

  build() {
    Grid() {
      ForEach(this.photos, (item: PhotoItem) => {
        GridItem() {
          Column() {
            Text(item.displayName)
              .fontSize(10)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .height(80)
          .backgroundColor('#F0F0F0')
          .borderRadius(8)
          .justifyContent(FlexAlign.Center)
          .padding(4)
        }
      })
    }
    .columnsTemplate('1fr 1fr 1fr')
    .rowsGap(8)
    .columnsGap(8)
    .width('90%')
    .height(200)
    .margin({ top: 12 })
  }
}
