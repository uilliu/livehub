import { describe, it, expect } from '@ohos/hypium';
import { MotionPhotoFormat, FileMode } from '../../../../main/ets/native/LiveHubNative';

export default class LiveHubNativeEnumTest {
  static tests() {
    describe('MotionPhotoFormat', () => {
      it('UNKNOWN_shouldBe0', 0, () => {
        expect(MotionPhotoFormat.UNKNOWN).assertEqual(0);
      });

      it('STATIC_IMAGE_shouldBe1', 0, () => {
        expect(MotionPhotoFormat.STATIC_IMAGE).assertEqual(1);
      });

      it('HUAWEI_SINGLE_shouldBe2', 0, () => {
        expect(MotionPhotoFormat.HUAWEI_SINGLE).assertEqual(2);
      });

      it('HUAWEI_DUAL_shouldBe3', 0, () => {
        expect(MotionPhotoFormat.HUAWEI_DUAL).assertEqual(3);
      });

      it('GOOGLE_MOTION_PHOTO_shouldBe4', 0, () => {
        expect(MotionPhotoFormat.GOOGLE_MOTION_PHOTO).assertEqual(4);
      });
    });

    describe('FileMode', () => {
      it('SEPARATE_shouldBe0', 0, () => {
        expect(FileMode.SEPARATE).assertEqual(0);
      });

      it('EMBEDDED_shouldBe1', 0, () => {
        expect(FileMode.EMBEDDED).assertEqual(1);
      });
    });
  }
}
