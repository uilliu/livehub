@Component
export struct FormatSelector {
  @Link format: string;

  build() {
    Row() {
      Text('输出格式：')
        .fontSize(16)
      Radio({ value: 'google', group: 'format' })
        .checked(this.format === 'google')
        .onChange(() => { this.format = 'google'; })
      Text('Google 动态照片')
        .fontSize(14)
        .margin({ left: 4, right: 16 })
    }
    .margin({ top: 16 })
  }
}
