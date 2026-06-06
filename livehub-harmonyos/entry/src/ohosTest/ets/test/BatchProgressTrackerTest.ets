import { describe, it, expect } from '@ohos/hypium';
import { BatchProgressTracker } from '../../../../main/ets/services/BatchProgressTracker';

export default class BatchProgressTrackerTest {
  static tests() {
    describe('BatchProgressTracker', () => {
      it('isPaused_shouldReturnFalse_initially', 0, () => {
        const tracker = new BatchProgressTracker();
        expect(tracker.isPaused()).assertFalse();
      });

      it('isPaused_shouldReturnTrue_afterPause', 0, () => {
        const tracker = new BatchProgressTracker();
        tracker.pause(0, 5);
        expect(tracker.isPaused()).assertTrue();
      });

      it('resume_shouldReturnPausedCheckpoints', 0, () => {
        const tracker = new BatchProgressTracker();
        tracker.pause(0, 3);
        tracker.pause(3, 6);
        const checkpoints = tracker.resume();
        expect(checkpoints.size).assertEqual(2);
        expect(checkpoints.get('0')).assertEqual(3);
        expect(checkpoints.get('3')).assertEqual(6);
      });

      it('pause_shouldTrackMultipleCheckpoints', 0, () => {
        const tracker = new BatchProgressTracker();
        tracker.pause(0, 2);
        tracker.pause(3, 5);
        tracker.pause(6, 8);
        const checkpoints = tracker.resume();
        expect(checkpoints.size).assertEqual(3);
      });

      it('hasCheckpoint_shouldReturnTrue_forPausedIndex', 0, () => {
        const tracker = new BatchProgressTracker();
        tracker.pause(3, 5);
        expect(tracker.hasCheckpoint(3)).assertTrue();
        expect(tracker.hasCheckpoint(0)).assertFalse();
      });

      it('getCheckpointCompleted_shouldReturnValue', 0, () => {
        const tracker = new BatchProgressTracker();
        tracker.pause(3, 7);
        expect(tracker.getCheckpointCompleted(3)).assertEqual(7);
      });

      it('getCheckpointCompleted_shouldReturnNegativeOne_forMissingIndex', 0, () => {
        const tracker = new BatchProgressTracker();
        expect(tracker.getCheckpointCompleted(0)).assertEqual(-1);
      });

      it('getResumeStartIndex_shouldReturnSmallestPausedIndex', 0, () => {
        const tracker = new BatchProgressTracker();
        tracker.pause(6, 8);
        tracker.pause(3, 5);
        tracker.pause(9, 10);
        expect(tracker.getResumeStartIndex()).assertEqual(3);
      });

      it('getResumeStartIndex_shouldReturnZero_whenNoCheckpoints', 0, () => {
        const tracker = new BatchProgressTracker();
        expect(tracker.getResumeStartIndex()).assertEqual(0);
      });

      it('cancel_shouldSetCancelFlag', 0, () => {
        const tracker = new BatchProgressTracker();
        expect(tracker.isCancelled()).assertFalse();
        tracker.cancel();
        expect(tracker.isCancelled()).assertTrue();
      });

      it('reset_shouldClearAllState', 0, () => {
        const tracker = new BatchProgressTracker();
        tracker.pause(0, 3);
        tracker.cancel();
        tracker.reset();
        expect(tracker.isPaused()).assertFalse();
        expect(tracker.isCancelled()).assertFalse();
        expect(tracker.getResumeStartIndex()).assertEqual(0);
      });

      it('clearCheckpoints_shouldClearOnlyCheckpoints', 0, () => {
        const tracker = new BatchProgressTracker();
        tracker.pause(0, 3);
        tracker.cancel();
        tracker.clearCheckpoints();
        expect(tracker.isPaused()).assertFalse();
        expect(tracker.isCancelled()).assertTrue();
      });
    });
  }
}
