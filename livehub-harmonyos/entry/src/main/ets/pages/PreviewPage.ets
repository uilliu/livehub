import { media } from '@kit.MediaKit';
import { fileIo } from '@kit.CoreFileKit';
import { PhotoItem } from '../models/PhotoItem';
import { Logger } from '../utils/Logger';

@Entry
@Component
struct PreviewPage {
  @State photo?: PhotoItem = undefined;
  @State isPlaying: boolean = false;
  @State videoUri: string = '';
  private videoPlayer?: media.AVPlayer = undefined;
  private longPressTimer?: number = -1;

  aboutToAppear() {
    const params = this.getUIContext().getRouter().getParams() as Record<string, Object>;
    this.photo = params?.photo as PhotoItem;
    if (this.photo && this.photo.videoPath) {
      this.videoUri = this.photo.videoPath;
    }
  }

  aboutToDisappear() {
    this.releasePlayer();
  }

  private async startPlayback() {
    if (this.isPlaying || !this.videoUri) {
      return;
    }
    try {
      if (!this.videoPlayer) {
        this.videoPlayer = await media.createAVPlayer();
        this.videoPlayer.on('stateChange', (state: string) => {
          if (state === 'completed' || state === 'stopped') {
            this.isPlaying = false;
          }
        });
        this.videoPlayer.on('error', () => {
          this.isPlaying = false;
          Logger.error('Video player error');
        });
      }
      const fd = fileIo.openSync(this.videoUri, fileIo.OpenMode.READ_ONLY);
      this.videoPlayer.fdSrc = { fd: fd.fd, offset: 0, length: -1 };
      await this.videoPlayer.prepare();
      await this.videoPlayer.play();
      this.isPlaying = true;
    } catch (e) {
      Logger.error(`Playback failed: ${e}`);
      this.isPlaying = false;
    }
  }

  private async stopPlayback() {
    if (this.videoPlayer && this.isPlaying) {
      try {
        await this.videoPlayer.stop();
      } catch (e) {
        Logger.error(`Stop playback failed: ${e}`);
      }
      this.isPlaying = false;
    }
  }

  private releasePlayer() {
    if (this.videoPlayer) {
      this.videoPlayer.release();
      this.videoPlayer = undefined;
    }
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .fontSize(16)
          .backgroundColor(Color.Transparent)
          .fontColor('#007DFF')
          .onClick(() => this.getUIContext().getRouter().back())
        Blank()
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12 })

      if (this.photo) {
        Text(this.photo!.displayName)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .margin({ top: 16 })

        Stack() {
          Image(this.photo!.imagePath || this.photo!.uri)
            .width('90%')
            .height(300)
            .objectFit(ImageFit.Contain)
            .borderRadius(8)

          if (this.isPlaying) {
            Text('播放中...')
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor('#88000000')
              .borderRadius(4)
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          }
        }
        .width('100%')
        .margin({ top: 16 })
        .gesture(
          LongPressGesture({ repeat: false, duration: 500 })
            .onAction(() => this.startPlayback())
            .onActionEnd(() => this.stopPlayback())
        )

        Text('长按播放动态效果')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 8 })
      }
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
