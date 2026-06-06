import { PhotoItem } from './PhotoItem';

export class ConversionTask {
  items: PhotoItem[] = [];
  outputFormat: string = 'google';
  completedCount: number = 0;
  failedCount: number = 0;
  skippedCount: number = 0;
  isCancelled: boolean = false;
  isPaused: boolean = false;
}
