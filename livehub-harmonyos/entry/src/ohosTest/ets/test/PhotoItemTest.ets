import { describe, it, expect } from '@ohos/hypium';
import { PhotoItem } from '../../../../main/ets/models/PhotoItem';
import { MotionPhotoFormat } from '../../../../main/ets/native/LiveHubNative';

export default class PhotoItemTest {
  static tests() {
    describe('PhotoItem', () => {
      it('shouldHaveDefaultValues_whenCreated', 0, () => {
        const item: PhotoItem = new PhotoItem();
        expect(item.uri).assertEqual('');
        expect(item.displayName).assertEqual('');
        expect(item.imagePath).assertEqual('');
        expect(item.videoPath).assertEqual('');
        expect(item.format).assertEqual(MotionPhotoFormat.UNKNOWN);
        expect(item.isSelected).assertTrue();
        expect(item.thumbnail).assertUndefined();
      });

      it('shouldAllowSettingProperties', 0, () => {
        const item: PhotoItem = new PhotoItem();
        item.uri = 'file://test/photo.jpg';
        item.displayName = 'test_photo';
        item.imagePath = '/data/test/photo.jpg';
        item.videoPath = '/data/test/video.mp4';
        item.format = MotionPhotoFormat.GOOGLE_MOTION_PHOTO;
        item.isSelected = false;

        expect(item.uri).assertEqual('file://test/photo.jpg');
        expect(item.displayName).assertEqual('test_photo');
        expect(item.imagePath).assertEqual('/data/test/photo.jpg');
        expect(item.videoPath).assertEqual('/data/test/video.mp4');
        expect(item.format).assertEqual(MotionPhotoFormat.GOOGLE_MOTION_PHOTO);
        expect(item.isSelected).assertFalse();
      });
    });
  }
}
