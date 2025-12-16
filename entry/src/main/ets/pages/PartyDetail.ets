// DetailPage.ets
import { HttpService } from '../service/HttpService';
import { PartyModel } from '../model/PartyModel';
import { ActivityModel } from '../model/ActivityModel';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import router from '@ohos.router';
import { checkLoginMy, pushToPartyDetailPage, tryGetIdFromNavPathStack } from '../common/ToDetailPage';
import prompt from '@ohos.prompt';
import { OperationResult } from '../common/types';
import { Collect_LIST_KEY, Join_Party_LIST_KEY, Party_LIST_KEY } from '../common/GlobalData';
import { ActivityCard } from '../comp/ActivityCard';
import { StateSyncService } from '../common/StateSyncService';

// 定义路由参数接口


@Entry
@Component
export struct PartyDetail {
  @State party: PartyModel = new PartyModel(); // 初始化默认值
  @State activities: ActivityModel[] = [];
  @State partyId: number = 0;
  @StorageLink(Party_LIST_KEY) PartyList: PartyModel[] = [];
  @StorageLink(Collect_LIST_KEY) CollectList: number[] = [];
  @StorageLink(Join_Party_LIST_KEY) JoinPartyList: number[] = [];
  // @Prop pathStack:NavPathStack;
  aboutToAppear() {
    this.partyId=tryGetIdFromNavPathStack("PartyDetail")
    this.loadPartyData()
  }

  // 加载社团数据
  private async loadPartyData() {
    try {
      const httpService = HttpService.getInstance();
      
      // 获取社团详情
      const party = await httpService.queryPartyById(this.partyId);
      if (party) {
        this.party = party;
      }
      
      // 获取该社团的活动列表
      const activities = await httpService.queryActivitiesByPartyId(this.partyId);
      this.activities = activities;

      // 如果全局列表中没有此社团，则添加进去
      if (!this.PartyList.find(p => p.id === this.party.id)) {
        // 使用 concat 方法代替展开运算符
        this.PartyList = this.PartyList.concat([this.party]);
      }
    } catch (error) {
      console.error('加载社团详情失败:', error);
      prompt.showToast({ message: '加载社团详情失败' });
    }
  }

  // 检查用户是否登录



  build() {
    NavDestination() {


      Column() {

        Scroll() {
          Column({ space: 15 }) {
            // 社团图片
            Image(this.party.imageUrl && this.party.imageUrl !== "" ? this.party.imageUrl :
              $r('app.media.default_image'))
              .width('100%')
              .height(200)
              .objectFit(ImageFit.Cover)
              .clip(true)
              .borderRadius(12)
              .margin({ bottom: 10 })
              .backgroundColor(Color.Gray)

            // 社团基本信息
            Column({ space: 10 }) {
              Text(this.party.name)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#191919')
                .textAlign(TextAlign.Start)
                .width('100%')

              Text(this.party.description)
                .fontSize(14)
                .fontColor('#8E8E93')
                .textAlign(TextAlign.Start)
                .width('100%')

              // 社团标签
              if (this.party.tag) {
                Text(this.party.tag)
                  .fontSize(14)
                  .fontColor('#ffffff')
                  .backgroundColor('#4CAF50')
                  .borderRadius(4)
                  .padding({
                    left: 12,
                    right: 12,
                    top: 4,
                    bottom: 4
                  })
                  .maxLines(1)
              }

              // 时间地点信息卡片
              Column({ space: 10 }) {
                Row({ space: 8 }) {
                  Image($r('app.media.time_icon'))
                    .width(20)
                    .height(20)
                  Text(`时间: ${this.party.startTime || '待定'} - ${this.party.endTime || '待定'}`)
                    .fontSize(16)
                }
                .width('100%')
                .justifyContent(FlexAlign.Start)

                Row({ space: 8 }) {
                  Image($r('app.media.place_icon'))
                    .width(20)
                    .height(20)
                  Text(`地点: ${this.party.place || '待定'}`)
                    .fontSize(16)
                }
                .width('100%')
                .justifyContent(FlexAlign.Start)
              }
              .width('100%')
              .padding(15)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .margin({ top: 5 })

              Row() {
                Text(`${this.party.startTime} - ${this.party.endTime}`)
                  .fontSize(14)
                  .fontColor('#8E8E93')

                Blank()

                if (this.party.isRecruiting) {
                  Text('招募中')
                    .fontSize(12)
                    .fontColor('#FFFFFF')
                    .backgroundColor('#007AFF')
                    .borderRadius(4)
                    .padding({
                      left: 6,
                      right: 6,
                      top: 2,
                      bottom: 2
                    })
                } else {
                  Text('停止招募')
                    .fontSize(12)
                    .fontColor('#8E8E93')
                    .borderRadius(4)
                    .padding({
                      left: 6,
                      right: 6,
                      top: 2,
                      bottom: 2
                    })
                }
              }
              .width('100%')

              Row() {
                Text(this.party.place)
                  .fontSize(14)
                  .fontColor('#8E8E93')

                Blank()

                Text(`已报名: ${this.party.applied}/${this.party.total}`)
                  .fontSize(14)
                  .fontColor('#8E8E93')
              }
              .width('100%')

              // 名额信息
              Row() {
                Text('名额:')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                Text(`${this.party.applied}/${this.party.total}`)
                  .fontSize(16)
                  .fontColor(this.party.applied >= this.party.total ? '#ff4757' : '#2ed573')
                  .fontWeight(FontWeight.Bold)
              }
              .width('100%')
              .justifyContent(FlexAlign.Start)
              .margin({ top: 10 })
            }
            .padding({
              left: 16,
              right: 16,
              top: 12,
              bottom: 12
            })
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .width('100%')

            // 往期活动列表
            if (this.activities.length > 0) {
              Column({ space: 10 }) {
                Text('往期活动')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#191919')
                  .textAlign(TextAlign.Start)
                  .width('100%')

                ForEach(this.activities, (activity: ActivityModel) => {
                  ActivityCard({
                    activity: activity
                  })
                    .margin({ bottom: 10 })
                }, (activity: ActivityModel) => activity.id.toString())
              }
              .width('100%')
            } else {
              Column({ space: 10 }) {
                Text('暂无活动')
                  .fontSize(16)
                  .fontColor('#8E8E93')
                  .textAlign(TextAlign.Center)
                  .width('100%')
              }
              .width('100%')
              .padding({ top: 20, bottom: 20 })
            }
          }
          .padding({
            left: 16,
            right: 16,
            top: 12,
            bottom: 12
          })
          .width('100%')
        }
        .layoutWeight(1)

        // 底部操作按钮 - 使用活动详情页样式
        Row() {
          // 收藏按钮
          Row() {
            if (this.CollectList.includes(this.party.id)) {
              Image($r('app.media.collection_select'))
                .width(24)
                .height(24)
            } else {
              Image($r('app.media.collection'))
                .width(24)
                .height(24)
            }

            Text('收藏')
              .fontSize(16)
              .fontColor('#191919')
          }
          .width('30%')
          .height(40)
          .backgroundColor('#F2F2F7')
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            // 检查登录状态
            if (!checkLoginMy()) return;

            const currentUser = GlobalUserInfo.getCurrentUser();
            if (!currentUser || currentUser.id === undefined) {
              prompt.showToast({ message: '用户信息不完整', duration: 2000 });
              return;
            }

            if (this.CollectList.includes(this.party.id)) {
              this.CollectList = this.CollectList.filter(id => id !== this.party.id);
            } else {
              this.CollectList.push(this.party.id);
            }
            // 同步收藏状态
            StateSyncService.syncCollectState(this.party.id, this.CollectList.includes(this.party.id));
          })

          Blank()

          // 报名按钮
          Button(this.JoinPartyList.includes(this.party.id) ? '取消报名' : '立即报名')
            .width('60%')
            .height(40)
            .backgroundColor(this.JoinPartyList.includes(this.party.id) ? '#FF3B30' : '#007AFF')
            .fontColor('#FFFFFF')
            .borderRadius(20)
            .onClick(() => {
              // 检查登录状态
              if (!checkLoginMy()) return;

              const currentUser = GlobalUserInfo.getCurrentUser();
              if (!currentUser || currentUser.id === undefined) {
                prompt.showToast({ message: '用户信息不完整', duration: 2000 });
                return;
              }

              this.toggleJoin();
            })
            .enabled(this.party.isRecruiting)
        }
        .padding(16)
        .width('100%')
      }
      .padding(20)
      .backgroundColor('#F2F2F7')
      .height('100%')
    }.title('社团详情')
  }

  // 报名/取消报名社团
  private async toggleJoin() {
    try {
      const currentUser = GlobalUserInfo.getCurrentUser();
      if (!currentUser || currentUser.id === undefined) {
        prompt.showToast({ message: '请先登录' });
        return;
      }

      const httpService = HttpService.getInstance();
      if (this.JoinPartyList.includes(this.party.id)) {
        // 取消报名
        await httpService.removeJoinParty(this.party.id, currentUser.id);
      } else {
        // 检查名额是否已满
        if (this.party.applied >= this.party.total) {
          prompt.showToast({ message: '名额已满，无法报名' });
          return;
        }
        // 添加报名
        await httpService.addJoinParty(this.party.id, currentUser.id);
      }
      
      // 更新状态
      if (this.JoinPartyList.includes(this.party.id)) {
        // 取消报名
        this.JoinPartyList = this.JoinPartyList.filter(id => id !== this.party.id);
        if (this.party.applied > 0) {
          this.party.applied -= 1;
        }
      } else {
        // 添加报名
        this.JoinPartyList = this.JoinPartyList.concat([this.party.id]);
        this.party.applied += 1;
      }
      
      // 同步状态
      // StateSyncService.syncJoinPartyState(this.party.id, this.JoinPartyList.includes(this.party.id), this.PartyList);
    } catch (error) {
      console.error('操作失败:', error);
      prompt.showToast({ message: '操作失败，请稍后重试' });
    }
  }
}