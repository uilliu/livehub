import { ConversionResult } from '../models/ConversionResult';
import { ErrorHandler } from '../utils/ErrorHandler';

@Component
export struct ErrorSummary {
  @Prop results: ConversionResult[] = [];

  build() {
    Column() {
      Text('失败详情：')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 8 })

      List() {
        ForEach(this.results.filter(r => !r.success), (item: ConversionResult) => {
          ListItem() {
            Text(`${item.displayName} - ${ErrorHandler.getUserMessage(item.errorCode)}`)
              .fontSize(12)
              .fontColor('#FF4444')
              .margin({ bottom: 4 })
          }
        })
      }
      .width('80%')
      .height(120)
    }
  }
}
