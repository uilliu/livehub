import { common } from '@kit.AbilityKit';
import { ConversionService } from '../services/ConversionService';
import { PhotoItem } from '../models/PhotoItem';
import { ConversionResult } from '../models/ConversionResult';
import { ProgressIndicator } from '../components/ProgressIndicator';
import { Logger } from '../utils/Logger';

@Entry
@Component
struct ProgressPage {
  @State completedCount: number = 0;
  @State total: number = 0;
  @State currentName: string = '';
  @State isConverting: boolean = true;
  private conversionService?: ConversionService;
  private results: ConversionResult[] = [];

  aboutToAppear() {
    const params = this.getUIContext().getRouter().getParams() as Record<string, Object>;
    const photos = (params?.photos ?? []) as PhotoItem[];
    this.total = photos.length;
    this.conversionService = new ConversionService(this.getUIContext().getHostContext() as common.UIAbilityContext);

    this.startConversion(photos);
  }

  async startConversion(photos: PhotoItem[]) {
    try {
      this.results = await this.conversionService!.convertBatch(
        photos,
        (completed: number, total: number, name: string) => {
          this.completedCount = completed;
          this.total = total;
          this.currentName = name;
        }
      );
    } catch (e) {
      Logger.error(`Conversion batch failed: ${e}`);
    }
    this.isConverting = false;

    this.getUIContext().getRouter().replaceUrl({
      url: 'pages/ResultPage',
      params: { results: this.results }
    });
  }

  build() {
    Column() {
      Text('转换中...')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 40 })

      ProgressIndicator({ completed: $completedCount, total: $total })

      Text(`正在处理：${this.currentName}`)
        .fontSize(14)
        .fontColor('#666666')
        .margin({ top: 16 })

      if (this.isConverting) {
        Button('取消')
          .width('60%')
          .height(44)
          .fontSize(16)
          .backgroundColor('#FF4444')
          .margin({ top: 32 })
          .onClick(() => {
            this.conversionService?.cancel();
          })
      }
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
