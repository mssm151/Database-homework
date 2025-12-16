import { PartyModel } from '../model/PartyModel';
import { StateSyncService } from '../common/StateSyncService';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import prompt from '@ohos.prompt';
import { pushToPartyDetailPage,checkLoginMy } from '../common/ToDetailPage';

@Component
export struct PartyCard {
  @Prop party: PartyModel = new PartyModel();
  @Link PartyList: PartyModel[];
  @Link CollectList: number[];
  @Link JoinPartyList: number[];

  build() {
    Column() {
      Row({ space: 5 }) {
        Image(this.getLatestPartyData().imageUrl && this.getLatestPartyData().imageUrl !== "" ? this.getLatestPartyData().imageUrl : $r('app.media.default_image'))
          .height(160)
          .aspectRatio(0.666)
          .objectFit(ImageFit.Cover)
          .borderRadius(8)
          .backgroundColor(Color.Gray)

        Column() {
          Text(this.getLatestPartyData().name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(this.getLatestPartyData().description)
            .fontSize(14)
            .fontColor('#666666')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
            .width(80)
          
          // 显示报名人数，使用从全局PartyList中获取的最新数据
          Text(`报名人数: ${this.getLatestPartyData().applied}/${this.getLatestPartyData().total}`)
            .fontSize(10)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

        }
        .height(160)
        .layoutWeight(1)
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ left: 10, right: 0 })

        Column() {
          Image(this.CollectList.includes(this.getLatestPartyData().id) ? $r('app.media.collection_select') : $r('app.media.collection'))
            .onClick(() => {
              // 检查登录状态
              if (!checkLoginMy()) return;

              const currentUser = GlobalUserInfo.getCurrentUser();
              if (!currentUser || currentUser.id === undefined) {
                prompt.showToast({ message: '用户信息不完整' });
                return;
              }

              if (this.CollectList.includes(this.getLatestPartyData().id)) {
                // 取消收藏
                this.CollectList = this.CollectList.filter(id => id !== this.getLatestPartyData().id);
              } else {
                // 添加收藏
                this.CollectList.push(this.getLatestPartyData().id);
              }
              // 使用StateSyncService同步收藏状态
              StateSyncService.syncCollectState(this.getLatestPartyData().id, this.CollectList.includes(this.getLatestPartyData().id));
            })
            .width(30)
            .height(30)

          Text(this.getLatestPartyData().tag)
            .fontSize(12)
            .fontColor('#ffffff')
            .backgroundColor('#4CAF50')
            .borderRadius(4)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 5 })

          // 添加一个占位的空间
          Blank()
            .layoutWeight(1)

          Button(this.getButtonText(this.getLatestPartyData()))
            .onClick(() => {
              // 检查登录状态
              if (!checkLoginMy()) return;

              // 检查是否正在招新
              if (!this.getLatestPartyData().isRecruiting) {
                prompt.showToast({ message: '该社团已停止招新' });
                return;
              }

              const currentUser = GlobalUserInfo.getCurrentUser();
              if (!currentUser || currentUser.id === undefined) {
                prompt.showToast({ message: '用户信息不完整' });
                return;
              }

              if (this.JoinPartyList.includes(this.getLatestPartyData().id)) {
                // 取消报名
                this.JoinPartyList = this.JoinPartyList.filter(id => id !== this.getLatestPartyData().id);
              } else {
                // 添加报名
                const party = this.PartyList.find((p: PartyModel) => p.id === this.getLatestPartyData().id);
                if (party && party.applied < party.total) {
                  this.JoinPartyList.push(this.getLatestPartyData().id);
                } else {
                  prompt.showToast({ message: '名额已满' });
                  return;
                }
              }
              // 使用StateSyncService同步报名状态
              StateSyncService.syncJoinPartyState(this.getLatestPartyData().id, this.JoinPartyList.includes(this.getLatestPartyData().id), this.PartyList);
            })
            .width(60)
            .borderRadius(6)
            .enabled(this.getLatestPartyData().isRecruiting)
            .backgroundColor(this.getLatestPartyData().isRecruiting ? '#007DFF' : '#cccccc')
            .fontColor('#ffffff')
            .fontSize(10)

        }
        .height(160)
        .width(100)
        .alignItems(HorizontalAlign.End)
        .justifyContent(FlexAlign.Start)
        .layoutWeight(1)

      }
      .width('100%')
    }
    .backgroundColor('#FFFFFF')
    .padding(10)
    .borderRadius(8)
    .shadow({ radius: 6, color: '#00000010', offsetX: 0, offsetY: 2 })
    .onClick(() => {
      pushToPartyDetailPage(this.getLatestPartyData().id);
    })
  }

  // 获取最新的社团数据
  private getLatestPartyData(): PartyModel {
    const latestParty = this.PartyList.find((p: PartyModel) => p.id === this.party.id);
    return latestParty ? latestParty : this.party;
  }
  
  // 添加辅助方法
  private getButtonText(party: PartyModel): string {
    if (!party.isRecruiting) {
      return '停止招新';
    } else if (this.JoinPartyList.includes(party.id)) {
      return '已报名';
    } else {
      return '报名';
    }
  }
}


