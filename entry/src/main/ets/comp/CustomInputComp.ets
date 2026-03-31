@Component
export struct CustomInputComp {
  @Prop text: string = ''
  @Prop placeholder: string = ''
  @Prop inputType: InputType = InputType.Normal
  onChange: (val: string) => void = () => {}

  build() {
    TextInput({ placeholder: this.placeholder, text: this.text })
      .type(this.inputType)          // ← 放这里
      .onChange((val: string) => this.onChange(val))
      .width('80%')
      .height(this.height)
      .backgroundColor('#ffffff')
      .borderRadius(25)
      .border({ width: 1, color: '#e0e0e0' })
      .padding({ left: 20 })
  }
}