import { deviceInfo } from '@kit.BasicServicesKit';
import { PhotoItem } from '../models/PhotoItem';
import { MotionPhotoFormat } from '../native/LiveHubNative';
import { Logger } from './Logger';

export class MockDataProvider {
  static isEmulator(): boolean {
    return deviceInfo.deviceType === 'emulator' || deviceInfo.deviceType === 'default';
  }

  static createMockPhotoAssets(count: number): PhotoItem[] {
    const items: PhotoItem[] = [];
    for (let i = 0; i < count; i++) {
      const item = new PhotoItem();
      item.uri = `mock://photo/${i}`;
      item.displayName = `IMG_${String(i).padStart(4, '0')}.jpg`;
      item.format = i < count * 0.7
        ? MotionPhotoFormat.HUAWEI_DUAL
        : (i < count * 0.9 ? MotionPhotoFormat.HUAWEI_SINGLE : MotionPhotoFormat.STATIC_IMAGE);
      items.push(item);
    }
    Logger.info(`Created ${count} mock photo assets`);
    return items;
  }
}
