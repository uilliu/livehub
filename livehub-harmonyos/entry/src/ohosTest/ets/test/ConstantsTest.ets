import { describe, it, expect } from '@ohos/hypium';
import { Constants } from '../../../../main/ets/utils/Constants';

export default class ConstantsTest {
  static tests() {
    describe('Constants', () => {
      it('BATCH_CONCURRENCY_shouldBe3', 0, () => {
        expect(Constants.BATCH_CONCURRENCY).assertEqual(3);
      });

      it('MAX_BATCH_SIZE_shouldBe50', 0, () => {
        expect(Constants.MAX_BATCH_SIZE).assertEqual(50);
      });

      it('DEFAULT_OUTPUT_FORMAT_shouldBeGoogle', 0, () => {
        expect(Constants.DEFAULT_OUTPUT_FORMAT).assertEqual('google');
      });

      it('APP_NAME_shouldBeLiveHub', 0, () => {
        expect(Constants.APP_NAME).assertEqual('LiveHub');
      });

      it('OUTPUT_DIR_NAME_shouldBeLivehubOutput', 0, () => {
        expect(Constants.OUTPUT_DIR_NAME).assertEqual('livehub_output');
      });

      it('TEST_DATA_DIR_NAME_shouldBeTestData', 0, () => {
        expect(Constants.TEST_DATA_DIR_NAME).assertEqual('test_data');
      });
    });
  }
}
