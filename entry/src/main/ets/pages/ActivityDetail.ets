import { HttpService } from '../service/HttpService';
import { ActivityModel } from '../model/ActivityModel';
import { PartyModel } from '../model/PartyModel';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import router from '@ohos.router';
import { pushToPartyDetailPage, tryGetIdFromNavPathStack } from '../common/ToDetailPage';

// 定义路由参数接口
interface RouterParams {
  activityId?: number | string;
}

@Entry
@Component
export struct ActivityDetail {
  @State activity: ActivityModel = {} as ActivityModel;
  @State party: PartyModel = {} as PartyModel;
  @State isCollected: boolean = false;
  @State isJoined: boolean = false;
  @State activityId: number = 0;

  aboutToAppear() {
    // 获取传入的活动ID
    this.activityId=tryGetIdFromNavPathStack("ActivityDetail")
    this.loadActivityData();
  }

  // 加载活动数据
  private async loadActivityData() {
    try {
      const httpService = HttpService.getInstance();
      
      // 获取活动详情
      const activity = await httpService.queryActivityById(this.activityId);
      if (activity) {
        this.activity = activity;
        if (activity.partyId !== undefined) {
          console.warn(activity.partyId.toString());
        } else {
          console.warn('partyId is undefined');
        }
        
        // 获取所属社团信息
        const party = await httpService.queryPartyById(activity.partyId);
        if (party) {
          this.party = party;
        }
        
        // 检查用户是否已收藏或报名
        const currentUser = GlobalUserInfo.getCurrentUser();
        if (currentUser && currentUser.id !== undefined) {
          // 检查是否收藏
          const collectActivities = await httpService.queryUserCollectActivities(currentUser.id);
          this.isCollected = collectActivities.includes(this.activityId);
          
          // 检查是否报名
          const joinActivities = await httpService.queryUserJoinActivities(currentUser.id);
          this.isJoined = joinActivities.includes(this.activityId);
        }
      }
    } catch (error) {
      console.error('加载活动详情失败:', error);
    }
  }

  // 收藏/取消收藏活动
  private async toggleCollect() {
    try {
      const currentUser = GlobalUserInfo.getCurrentUser();
      if (!currentUser || currentUser.id === undefined) {
        router.push({ url: 'pages/Index' });
        return;
      }

      const httpService = HttpService.getInstance();
      if (this.isCollected) {
        // 取消收藏
        await httpService.removeActivityCollect(this.activityId, currentUser.id);
      } else {
        // 添加收藏
        await httpService.addActivityCollect(this.activityId, currentUser.id);
      }
      
      // 更新状态
      this.isCollected = !this.isCollected;
    } catch (error) {
      console.error('操作失败:', error);
    }
  }

  // 报名/取消报名活动
  private async toggleJoin() {
    try {
      const currentUser = GlobalUserInfo.getCurrentUser();
      if (!currentUser || currentUser.id === undefined) {
        router.push({ url: 'pages/Index' });
        return;
      }

      const httpService = HttpService.getInstance();
      if (this.isJoined) {
        // 取消报名
        await httpService.removeActivityJoin(this.activityId, currentUser.id);
      } else {
        // 添加报名
        await httpService.addActivityJoin(this.activityId, currentUser.id);
      }
      
      // 更新状态
      this.isJoined = !this.isJoined;
      
      // 更新活动报名人数
      if (this.isJoined) {
        this.activity.applied += 1;
      } else {
        this.activity.applied = Math.max(0, this.activity.applied - 1);
      }
    } catch (error) {
      console.error('操作失败:', error);
    }
  }

  build() {
    NavDestination() {


      Column() {


        Scroll() {
          Column({ space: 15 }) {
            // 活动基本信息
            Column({ space: 10 }) {
              Text(this.activity.description)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#191919')
                .textAlign(TextAlign.Start)
                .width('100%')

              Row() {
                Text(`${this.activity.startTime} - ${this.activity.endTime}`)
                  .fontSize(14)
                  .fontColor('#8E8E93')

                Blank()

                if (this.activity.isRecruiting) {
                  Text('报名中')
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
                  Text('已结束')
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
                Text(this.activity.place)
                  .fontSize(14)
                  .fontColor('#8E8E93')

                Blank()

                Text(`已报名: ${this.activity.applied}/${this.activity.total}`)
                  .fontSize(14)
                  .fontColor('#8E8E93')
              }
              .width('100%')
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

            // 所属社团信息
            Column({ space: 10 }) {
              Text('所属社团')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#191919')
                .textAlign(TextAlign.Start)
                .width('100%')

              Column({ space: 10 }) {
                Text(this.party.name)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#191919')
                  .textAlign(TextAlign.Start)
                  .width('100%')

                Text(this.party.description)
                  .fontSize(14)
                  .fontColor('#8E8E93')
                  .textAlign(TextAlign.Start)
                  .width('100%')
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
              .onClick(() => {
                pushToPartyDetailPage(this.party.id);
              })
            }
            .width('100%')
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

        // 底部操作按钮
        Row() {
          // 收藏按钮
          Row() {
            if (this.isCollected) {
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
            this.toggleCollect();
          })

          Blank()

          // 报名按钮
          Button(this.isJoined ? '取消报名' : '立即报名')
            .width('60%')
            .height(40)
            .backgroundColor(this.isJoined ? '#FF3B30' : '#007AFF')
            .fontColor('#FFFFFF')
            .borderRadius(20)
            .onClick(() => {
              this.toggleJoin();
            })
            .enabled(this.activity.isRecruiting)
        }
        .padding(16)
        .width('100%')

        // .backgroundColor('#FFFFFF')
      }
      .padding(20)
      .backgroundColor('#F2F2F7')
      .height('100%')
    }.title('活动详情')
  }
}