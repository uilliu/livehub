import { describe, it, expect } from '@ohos/hypium';
import { ConversionResult } from '../../../../main/ets/models/ConversionResult';

export default class ConversionResultTest {
  static tests() {
    describe('ConversionResult', () => {
      it('shouldHaveDefaultValues_whenCreated', 0, () => {
        const result: ConversionResult = new ConversionResult();
        expect(result.photoUri).assertEqual('');
        expect(result.displayName).assertEqual('');
        expect(result.success).assertFalse();
        expect(result.errorCode).assertEqual(0);
        expect(result.errorMessage).assertEqual('');
        expect(result.outputPath).assertEqual('');
      });

      it('shouldAllowSettingProperties', 0, () => {
        const result: ConversionResult = new ConversionResult();
        result.photoUri = 'file://test/photo.jpg';
        result.displayName = 'test_photo';
        result.success = true;
        result.errorCode = 0;
        result.errorMessage = '';
        result.outputPath = '/output/test_photo.mp4';

        expect(result.photoUri).assertEqual('file://test/photo.jpg');
        expect(result.displayName).assertEqual('test_photo');
        expect(result.success).assertTrue();
        expect(result.errorCode).assertEqual(0);
        expect(result.errorMessage).assertEqual('');
        expect(result.outputPath).assertEqual('/output/test_photo.mp4');
      });

      it('shouldRepresentFailedConversion', 0, () => {
        const result: ConversionResult = new ConversionResult();
        result.photoUri = 'file://test/photo.jpg';
        result.success = false;
        result.errorCode = 3002;
        result.errorMessage = '转换失败';

        expect(result.success).assertFalse();
        expect(result.errorCode).assertEqual(3002);
        expect(result.errorMessage).assertEqual('转换失败');
      });
    });
  }
}
