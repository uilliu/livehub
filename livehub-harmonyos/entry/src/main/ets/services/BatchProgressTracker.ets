export class BatchProgressTracker {
  private cancelFlag: boolean = false;
  private checkpoints: Map<string, number> = new Map();

  isPaused(): boolean {
    return this.checkpoints.size > 0;
  }

  isCancelled(): boolean {
    return this.cancelFlag;
  }

  pause(batchIndex: number, completedCount: number): void {
    this.checkpoints.set(String(batchIndex), completedCount);
  }

  resume(): Map<string, number> {
    return this.checkpoints;
  }

  hasCheckpoint(batchIndex: number): boolean {
    return this.checkpoints.has(String(batchIndex));
  }

  getCheckpointCompleted(batchIndex: number): number {
    const val = this.checkpoints.get(String(batchIndex));
    return val !== undefined ? val : -1;
  }

  getResumeStartIndex(): number {
    if (this.checkpoints.size === 0) {
      return 0;
    }
    return Math.min(...Array.from(this.checkpoints.keys()).map(k => parseInt(k)));
  }

  cancel(): void {
    this.cancelFlag = true;
  }

  reset(): void {
    this.cancelFlag = false;
    this.checkpoints.clear();
  }

  clearCheckpoints(): void {
    this.checkpoints.clear();
  }
}
