import { LiveHubNative, MotionPhotoFormat, FormatDetectionResult } from '../native/LiveHubNative';
import { PhotoItem } from '../models/PhotoItem';
import { ConversionResult } from '../models/ConversionResult';
import { FileService } from './FileService';
import { PathConverterService } from './PathConverterService';
import { BatchProgressTracker } from './BatchProgressTracker';
import { ErrorHandler, HandlingStrategy } from '../utils/ErrorHandler';
import { Logger } from '../utils/Logger';
import { Constants } from '../utils/Constants';
import { common } from '@kit.AbilityKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';

export class ConversionService {
  private tracker: BatchProgressTracker = new BatchProgressTracker();
  private context: common.UIAbilityContext;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  async selectPhotos(): Promise<PhotoItem[]> {
    const config = new photoAccessHelper.PhotoSelectOptions();
    config.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    config.maxSelectNumber = Constants.MAX_BATCH_SIZE;

    const picker = new photoAccessHelper.PhotoViewPicker();
    const result = await picker.select(config);
    const items: PhotoItem[] = [];

    for (const uri of result.photoUris) {
      const item = new PhotoItem();
      item.uri = uri;
      item.displayName = uri.split('/').pop() ?? 'unknown.jpg';
      items.push(item);
    }

    return items;
  }

  async detectAndFilter(items: PhotoItem[]): Promise<PhotoItem[]> {
    const filtered: PhotoItem[] = [];

    for (const item of items) {
      try {
        const sandboxPath = PathConverterService.photoAssetUriToSandboxPath(this.context, item.uri, item.displayName);
        await FileService.copyToSandbox(item.uri, sandboxPath);
        item.imagePath = sandboxPath;

        const detectResult = await LiveHubNative.detectFormat(sandboxPath, item.videoPath);
        if (detectResult.code === 0 && detectResult.data) {
          item.format = detectResult.data.format;
          if (item.format !== MotionPhotoFormat.STATIC_IMAGE && item.format !== MotionPhotoFormat.UNKNOWN) {
            filtered.push(item);
          } else {
            Logger.info(`Skipping static image: ${item.displayName}`);
          }
        }
      } catch (e) {
        Logger.error(`Detection failed for ${item.displayName}: ${e}`);
      }
    }

    return filtered;
  }

  async convertBatch(
    items: PhotoItem[],
    onProgress: (completed: number, total: number, currentName: string) => void
  ): Promise<ConversionResult[]> {
    this.tracker.reset();
    const results: ConversionResult[] = [];
    const total = items.length;
    const outputDir = PathConverterService.getOutputDir(this.context);
    FileService.ensureDir(outputDir);

    const startIndex = this.tracker.getResumeStartIndex();
    if (startIndex > 0) {
      Logger.info(`Resuming from index ${startIndex}`);
    }

    for (let i = startIndex; i < items.length && !this.tracker.isCancelled(); i += Constants.BATCH_CONCURRENCY) {
      if (this.tracker.hasCheckpoint(i)) {
        Logger.info(`Skipping already processed batch at ${i}`);
        continue;
      }

      const chunk = items.slice(i, i + Constants.BATCH_CONCURRENCY);
      const chunkResults = await Promise.all(
        chunk.map(item => this.convertSingle(item, outputDir))
      );

      if (this.tracker.isCancelled()) break;

      results.push(...chunkResults);
      this.tracker.pause(i, results.length);
      const completed = results.length;
      onProgress(completed, total, chunk[chunk.length - 1]?.displayName ?? '');
    }

    this.tracker.clearCheckpoints();
    return results;
  }

  async convertSingle(item: PhotoItem, outputDir: string): Promise<ConversionResult> {
    const result = new ConversionResult();
    result.photoUri = item.uri;
    result.displayName = item.displayName;

    try {
      const detectResult = await LiveHubNative.detectFormat(item.imagePath, item.videoPath);
      if (detectResult.code !== 0 || !detectResult.data) {
        result.success = false;
        result.errorCode = detectResult.code;
        result.errorMessage = detectResult.message;
        return result;
      }

      const outputPath = `${outputDir}/${item.displayName.replace(/\.[^.]+$/, '')}_google.jpg`;
      const convertResult = await LiveHubNative.convertTo(detectResult.data, Constants.DEFAULT_OUTPUT_FORMAT, outputPath);

      if (convertResult.code === 0) {
        result.success = true;
        result.outputPath = convertResult.data ?? outputPath;
      } else {
        result.success = false;
        result.errorCode = convertResult.code;
        result.errorMessage = convertResult.message;

        const strategy = ErrorHandler.getStrategy(convertResult.code);
        if (strategy === HandlingStrategy.RETRY_ONCE) {
          const retryResult = await LiveHubNative.convertTo(detectResult.data, Constants.DEFAULT_OUTPUT_FORMAT, outputPath);
          if (retryResult.code === 0) {
            result.success = true;
            result.outputPath = retryResult.data ?? outputPath;
          }
        }
      }
    } catch (e) {
      result.success = false;
      result.errorCode = 9999;
      result.errorMessage = `${e}`;
    }

    return result;
  }

  cancel(): void {
    this.tracker.cancel();
  }

  pause(currentIndex: number, completedCount: number): void {
    this.tracker.pause(currentIndex, completedCount);
    Logger.info(`Paused at index ${currentIndex}, completed ${completedCount}`);
  }

  resume(): Map<string, number> {
    Logger.info(`Resuming with ${this.tracker.resume().size} paused checkpoints`);
    return this.tracker.resume();
  }

  isPaused(): boolean {
    return this.tracker.isPaused();
  }
}
