import { common } from '@kit.AbilityKit';
import { ConversionResult } from '../models/ConversionResult';
import { ErrorSummary } from '../components/ErrorSummary';
import { ShareService } from '../services/ShareService';

@Entry
@Component
struct ResultPage {
  @State results: ConversionResult[] = [];

  aboutToAppear() {
    const params = this.getUIContext().getRouter().getParams() as Record<string, Object>;
    this.results = (params?.results ?? []) as ConversionResult[];
  }

  get successCount(): number {
    return this.results.filter(r => r.success).length;
  }
  get failCount(): number {
    return this.results.filter(r => !r.success).length;
  }

  build() {
    Column() {
      Text('转换完成')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 40 })

      Row() {
        Text(`成功：${this.successCount} 张`)
          .fontSize(16)
          .fontColor('#00AA00')
        Text(`  失败：${this.failCount} 张`)
          .fontSize(16)
          .fontColor('#FF4444')
      }
      .margin({ top: 16 })

      if (this.failCount > 0) {
        ErrorSummary({ results: this.results })
      }

      Row() {
        Button('分享成功项')
          .fontSize(14)
          .onClick(() => {
            const paths = this.results.filter(r => r.success).map(r => r.outputPath);
            ShareService.shareFiles(this.getUIContext().getHostContext() as common.UIAbilityContext, paths);
          })

        Button('完成')
          .fontSize(14)
          .onClick(() => {
            this.getUIContext().getRouter().back();
          })
      }
      .margin({ top: 24 })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
