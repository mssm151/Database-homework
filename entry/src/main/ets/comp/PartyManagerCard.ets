
import { PartyModel } from '../model/PartyModel';

@Component
export struct PartyManagerCard {
  @Prop party: PartyModel;
  private showActionButton: boolean = false;
  private actionButtonText: string = '';
  private onActionClick?: () => void;
  private onActionClickCard?: () => void;
  private onActionDel?: () => void;
  private showActionDelButton?: boolean = false;

  build() {
    Column() {
      Row() {
        Column() {
          Text(this.party.name)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
          Text(`开始时间: ${this.party.startTime}`)
          Text(`结束时间: ${this.party.endTime}`)
          Text(`地点: ${this.party.place}`)
          Text(`标签: ${this.party.tag}`)
          Text(`名额: ${this.party.applied}/${this.party.total}`)
          Text(`招新状态: ${this.party.isRecruiting ? '招新中' : '停止招新'}`)
            .fontColor(this.party.isRecruiting ? '#00aa00' : '#ff0000')
        }
        .layoutWeight(1)

        if (this.showActionButton) {
          Button(this.actionButtonText)
            .onClick(() => {
              // 只有在招新中的情况下才允许点击
              if (this.party.isRecruiting && this.onActionClick) {
                this.onActionClick();
              }
            })
            .backgroundColor(this.party.isRecruiting ? '#ff4757' : '#cccccc')
            .fontColor('#ffffff')
            .borderRadius(4)
            .width(80)
            .height(30)
            .fontSize(12)
            // 当停止招新时禁用按钮
            .enabled(this.party.isRecruiting)
        }
        if (this.showActionDelButton) {
          Button(this.actionButtonText)
            .onClick(() => {
              // 只有在招新中的情况下才允许点击
              if (this.onActionDel) {
                this.onActionDel();
              }
            })
            .backgroundColor('#ff4757')
            .fontColor('#ffffff')
            .borderRadius(4)
            .width(80)
            .height(30)
            .fontSize(12)
        }
      }
      .width('100%')
    }
    .padding(10)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .width('100%')
    .onClick(() => {
      if (this.onActionClickCard) {
        this.onActionClickCard();
      }
    })
  }
}
