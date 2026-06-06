import { common } from '@kit.AbilityKit';
import { ConversionService } from '../services/ConversionService';
import { FilePermissionService } from '../services/FilePermissionService';
import { VideoAssociationService } from '../services/VideoAssociationService';
import { PhotoItem } from '../models/PhotoItem';
import { PhotoGrid } from '../components/PhotoGrid';
import { FormatSelector } from '../components/FormatSelector';
import { Logger } from '../utils/Logger';
import { Constants } from '../utils/Constants';
import { MotionPhotoFormat } from '../native/LiveHubNative';

@Entry
@Component
struct Index {
  @State selectedPhotos: PhotoItem[] = [];
  @State outputFormat: string = Constants.DEFAULT_OUTPUT_FORMAT;
  @State isLoading: boolean = false;
  @State permissionGranted: boolean = false;
  private conversionService?: ConversionService;

  private getAbilityContext(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  async aboutToAppear() {
    this.conversionService = new ConversionService(this.getAbilityContext());
    this.permissionGranted = await FilePermissionService.checkAndRequestPermissions(this.getAbilityContext());
    if (!this.permissionGranted) {
      Logger.error('Required permissions not granted');
    }
  }

  async selectPhotos() {
    if (!this.permissionGranted) {
      this.permissionGranted = await FilePermissionService.checkAndRequestPermissions(this.getAbilityContext());
      if (!this.permissionGranted) {
        Logger.error('Cannot select photos without permissions');
        return;
      }
    }

    this.isLoading = true;
    try {
      const items = await this.conversionService!.selectPhotos();
      const filtered = await this.conversionService!.detectAndFilter(items);

      for (const item of filtered) {
        if (item.format === MotionPhotoFormat.HUAWEI_SINGLE && !item.videoPath) {
          const videoPath = await VideoAssociationService.findAssociatedVideo(
            this.getAbilityContext(), item.uri);
          if (videoPath) {
            item.videoPath = videoPath;
          }
        }
      }

      this.selectedPhotos = filtered;
    } catch (e) {
      Logger.error(`Select photos failed: ${e}`);
    }
    this.isLoading = false;
  }

  build() {
    Column() {
      Text('LiveHub')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20, bottom: 16 })

      Text('动态照片转换工具')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ bottom: 24 })

      Button('选择照片')
        .width('80%')
        .height(48)
        .fontSize(18)
        .enabled(!this.isLoading)
        .onClick(() => this.selectPhotos())

      if (this.selectedPhotos.length > 0) {
        Text(`已选择 ${this.selectedPhotos.length} 张动态照片`)
          .fontSize(14)
          .margin({ top: 16 })

        PhotoGrid({ photos: this.selectedPhotos })

        FormatSelector({ format: $outputFormat })

        Button('开始转换')
          .width('80%')
          .height(48)
          .fontSize(18)
          .backgroundColor('#007DFF')
          .margin({ top: 16 })
          .onClick(() => {
            this.getUIContext().getRouter().pushUrl({
              url: 'pages/ProgressPage',
              params: { photos: this.selectedPhotos, format: this.outputFormat }
            });
          })
      }
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
