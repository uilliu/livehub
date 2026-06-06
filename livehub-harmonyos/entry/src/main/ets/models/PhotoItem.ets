import { MotionPhotoFormat } from '../native/LiveHubNative';

export class PhotoItem {
  uri: string = '';
  displayName: string = '';
  imagePath: string = '';
  videoPath: string = '';
  format: MotionPhotoFormat = MotionPhotoFormat.UNKNOWN;
  isSelected: boolean = true;
  thumbnail?: PixelMap = undefined;
}
