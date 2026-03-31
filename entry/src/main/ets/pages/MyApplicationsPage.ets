import { PartyModel } from '../model/PartyModel';
import { ActivityModel } from '../model/ActivityModel';
import { Party_LIST_KEY } from '../common/GlobalData';
import { OperationService } from '../common/OperationService';
import { ActivityCard } from '../comp/ActivityCard';
import prompt from '@ohos.prompt';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import { PartyAsActivityCard } from '../comp/PartyAsActivityCard';
import { checkLoginMy } from '../common/ToDetailPage';
import { HttpService } from '../service/HttpService';

@Entry
@Component
export struct MyApplicationsPage {
  @State applications: PartyModel[] = [];
  @State activities: ActivityModel[] = [];
  @State showType: 'party' | 'activity' = 'party'; // 'party' 表示显示社团，'activity' 表示显示活动

  aboutToAppear(): void {
    this.loadUserApplications();
    this.loadUserJoinActivities();
  }

  private async loadUserApplications() {
    try {
      const currentUser = GlobalUserInfo.getCurrentUser();
      if (!currentUser || currentUser.id === undefined) {
        console.log('用户未登录');
        prompt.showToast({ message: '请先登录', duration: 2000 });
        checkLoginMy()
        return;
      }

      // 从服务获取当前用户的报名列表
      const joinedIds = await OperationService.getUserJoinParties(currentUser.id);
      const allParties: PartyModel[] = AppStorage.Get<PartyModel[]>(Party_LIST_KEY) || [];
      this.applications = allParties.filter(party => joinedIds.includes(party.id));
    } catch (error) {
      console.error('加载报名列表失败:', error);
      prompt.showToast({ message: '加载报名列表失败', duration: 2000 });
    }
  }

  private async loadUserJoinActivities() {
    try {
      const currentUser = GlobalUserInfo.getCurrentUser();
      if (!currentUser || currentUser.id === undefined) {
        console.log('用户未登录');
        prompt.showToast({ message: '请先登录', duration: 2000 });
        return;
      }

      const httpService = HttpService.getInstance();
      // 获取用户报名的活动ID列表
      const joinedActivityIds: number[] = await httpService.queryUserJoinActivities(currentUser.id);

      // 获取所有活动并筛选出已报名的
      const allActivities: ActivityModel[] = await httpService.queryAllActivities();
      this.activities = allActivities.filter(activity => joinedActivityIds.includes(activity.id));
    } catch (error) {
      console.error('加载报名活动列表失败:', error);
      prompt.showToast({ message: '加载报名活动列表失败', duration: 2000 });
    }
  }

  private async deleteParty(partyId: number) {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || currentUser.id === undefined) {
      prompt.showToast({ message: '请先登录', duration: 2000 });
      return;
    }

    try {
      // 使用带权限检查的方法取消报名
      await OperationService.removeJoinParty(partyId, currentUser.id);
      this.applications = this.applications.filter(application => application.id !== partyId);
      prompt.showToast({ message: '取消报名成功', duration: 2000 });
    } catch (error) {
      console.error('取消报名失败:', error);
      prompt.showToast({ message: '取消报名失败', duration: 2000 });
    }
  }

  private async deleteActivity(activityId: number) {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || currentUser.id === undefined) {
      prompt.showToast({ message: '请先登录', duration: 2000 });
      return;
    }

    try {
      const httpService = HttpService.getInstance();
      // 取消报名活动
      await httpService.removeActivityJoin(activityId, currentUser.id);

      // 更新本地列表
      this.activities = this.activities.filter(activity => activity.id !== activityId);
      prompt.showToast({ message: '取消报名成功', duration: 2000 });
    } catch (error) {
      console.error('取消活动报名失败:', error);
      prompt.showToast({ message: '取消活动报名失败', duration: 2000 });
    }
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Button('社团')
            .backgroundColor(this.showType === 'party' ? '#007AFF' : '#F2F2F7')
            .fontColor(this.showType === 'party' ? '#FFFFFF' : '#000000')
            .borderRadius(20)
            .layoutWeight(1)
            .margin({ right: 5 })
            .onClick(() => {
              this.showType = 'party';
            })

          Button('活动')
            .backgroundColor(this.showType === 'activity' ? '#007AFF' : '#F2F2F7')
            .fontColor(this.showType === 'activity' ? '#FFFFFF' : '#000000')
            .borderRadius(20)
            .layoutWeight(1)
            .margin({ left: 5 })
            .onClick(() => {
              this.showType = 'activity';
            })
        }
        .padding({
          left: 20,
          right: 20,
          top: 10,
          bottom: 10
        })
        .width('100%')

        // 根据类型显示不同的列表
        if (this.showType === 'party') {
          List({ space: 10 }) {
            ForEach(this.applications, (item: PartyModel) => {
              ListItem() {
                PartyAsActivityCard({
                  party: item,
                  actionButtonText: '取消报名',
                  showActionButton: true,
                  onActionClick: async () => {
                    this.deleteParty(item.id)
                  }
                })
                  .width('100%')
                  .margin({ bottom: 10 })
              }
            }, (item: PartyModel) => item.id.toString())
          }
          .layoutWeight(1)
        } else {
          List({ space: 10 }) {
            ForEach(this.activities, (item: ActivityModel) => {
              ListItem() {
                ActivityCard({
                  activity: item,
                  actionButtonText: '取消报名',
                  showActionButton: true,
                  onActionClick: async () => {
                    this.deleteActivity(item.id)
                  }
                })
                  .width('100%')
                  .margin({ bottom: 10 })
              }
            }, (item: ActivityModel) => item.id.toString())
          }
          .layoutWeight(1)
        }

        // 空状态提示
        if (this.showType === 'party' && this.applications.length === 0) {
          Column() {
            Text('暂无报名的社团')
              .fontSize(16)
              .fontColor('#888888')
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.showType === 'activity' && this.activities.length === 0) {
          Column() {
            Text('暂无报名的活动')
              .fontSize(16)
              .fontColor('#888888')
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        }
      }
      .padding(20)
      .width('100%')
      .height('100%')
      .backgroundColor('#F2F2F7')
    }.title('我的报名')
  }
}