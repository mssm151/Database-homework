@Component
export struct Title{
  build() {
    Column() {
      Image($r("app.media.logo1"))
        .width(120)
        .height(120)
        .borderRadius(20)
        .backgroundColor('#ffffff')
        .shadow({ radius: 10, color: '#00000020' })

      Text($r("app.string.welcome_logo"))
        .fontSize(24)
        .fontWeight(500)
        .fontColor('#333333')
        .margin({ top: 20 })
    }
    .margin({ top: 50, bottom: 30 })
  }
}
