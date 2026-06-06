@Component
export struct ProgressIndicator {
  @Link completed: number;
  @Link total: number;

  build() {
    Column() {
      Progress({ value: this.completed, total: Math.max(this.total, 1), type: ProgressType.Linear })
        .width('80%')
        .height(12)
        .margin({ top: 24 })

      Text(`${this.completed} / ${this.total}`)
        .fontSize(16)
        .margin({ top: 8 })
    }
  }
}
