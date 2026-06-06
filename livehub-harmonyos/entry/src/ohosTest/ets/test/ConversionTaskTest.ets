import { describe, it, expect } from '@ohos/hypium';
import { ConversionTask } from '../../../../main/ets/models/ConversionTask';
import { PhotoItem } from '../../../../main/ets/models/PhotoItem';

export default class ConversionTaskTest {
  static tests() {
    describe('ConversionTask', () => {
      it('shouldHaveDefaultValues_whenCreated', 0, () => {
        const task: ConversionTask = new ConversionTask();
        expect(task.items.length).assertEqual(0);
        expect(task.outputFormat).assertEqual('google');
        expect(task.completedCount).assertEqual(0);
        expect(task.failedCount).assertEqual(0);
        expect(task.skippedCount).assertEqual(0);
        expect(task.isCancelled).assertFalse();
        expect(task.isPaused).assertFalse();
      });

      it('shouldAllowSettingProperties', 0, () => {
        const task: ConversionTask = new ConversionTask();
        const item: PhotoItem = new PhotoItem();
        item.uri = 'file://test/photo.jpg';
        task.items = [item];
        task.outputFormat = 'huawei';
        task.completedCount = 1;
        task.failedCount = 0;
        task.skippedCount = 0;

        expect(task.items.length).assertEqual(1);
        expect(task.items[0].uri).assertEqual('file://test/photo.jpg');
        expect(task.outputFormat).assertEqual('huawei');
        expect(task.completedCount).assertEqual(1);
      });

      it('shouldSupportPausedAndCancelledStates', 0, () => {
        const task: ConversionTask = new ConversionTask();
        task.isPaused = true;
        expect(task.isPaused).assertTrue();
        expect(task.isCancelled).assertFalse();

        task.isPaused = false;
        task.isCancelled = true;
        expect(task.isPaused).assertFalse();
        expect(task.isCancelled).assertTrue();
      });
    });
  }
}
