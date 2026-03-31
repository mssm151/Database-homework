import { ActivityModel } from '../model/ActivityModel';
import { pushToActivityDetailPage } from '../common/ToDetailPage';

@Component
export struct ActivityCard {
  @Prop activity: ActivityModel;
  private showActionButton: boolean = false;
  private actionButtonText: string = '';
  private onActionClick?: () => void;

  build() {
    Column({ space: 10 }) {
      Row() {
        Column({ space: 5 }) {
          Text(this.activity.name || this.activity.description || '暂无描述')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#191919')
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(2)

          Text(`${this.activity.startTime || ''} - ${this.activity.endTime || ''}`)
            .fontSize(12)
            .fontColor('#8E8E93')
        }
        .layoutWeight(1)

        if (this.showActionButton) {
          Button(this.actionButtonText)
            .onClick(() => {
              if (this.onActionClick) {
                this.onActionClick();
              }
            })
            .backgroundColor('#ff4757')
            .fontColor('#ffffff')
            .borderRadius(4)
            .width(80)
            .height(30)
            .fontSize(12)
        } else if (this.activity.isRecruiting) {
          Text('报名中')
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('#007AFF')
            .borderRadius(4)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        }
        else {
          Text('已结束')
            .fontSize(12)
            .fontColor('#8E8E93')
            .borderRadius(4)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        }
      }
      .width('100%')

      Row() {
        Text(this.activity.place || '未指定地点')
          .fontSize(12)
          .fontColor('#8E8E93')

        Blank()

        Text(`已报名: ${this.activity.applied || 0}/${this.activity.total || 0}`)
          .fontSize(12)
          .fontColor('#8E8E93')
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 6,
      color: '#00000010',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => {
      pushToActivityDetailPage(this.activity.id)
    })
  }
}