import { PartyModel } from '../model/PartyModel';
import { ActivityModel } from '../model/ActivityModel';
import { Party_LIST_KEY, Collect_LIST_KEY, Join_Party_LIST_KEY } from '../common/GlobalData';
import { OperationService } from '../common/OperationService';
import { ActivityCard } from '../comp/ActivityCard';
import prompt from '@ohos.prompt';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import { HttpService } from '../service/HttpService';
import { PartyAsActivityCard } from '../comp/PartyAsActivityCard';
import { checkLoginMy } from '../common/ToDetailPage';

@Entry
@Component
export struct MyCollectionsPage {
  @State collections: PartyModel[] = [];
  @State activities: ActivityModel[] = [];
  @State showType: 'party' | 'activity' = 'party'; // 'party' 表示显示社团，'activity' 表示显示活动
  @StorageLink(Collect_LIST_KEY) CollectList: number[] = [];
  @StorageLink(Join_Party_LIST_KEY) JoinPartyList: number[] = [];
  @StorageLink(Party_LIST_KEY) PartyList: PartyModel[] = [];

  aboutToAppear(): void {
    // 页面加载时刷新用户相关数据
    this.refreshUserData();
    this.loadUserCollections();
    this.loadUserCollectActivities();
  }

  // 添加用户检查和数据刷新方法
  private async refreshUserData() {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (currentUser && currentUser.id !== undefined && currentUser.username) {
      try {
        const httpService = HttpService.getInstance();
        // 获取用户收藏列表
        const collectResult = await httpService.queryUserCollects(currentUser.id);
        // 获取用户报名列表
        const joinResult = await httpService.queryUserJoinParties(currentUser.id);

        // 检查返回结果是否为数组（因为新方法可能返回OperationResult）
        if (Array.isArray(collectResult)) {
          // 更新存储中的用户收藏数据
          AppStorage.Set<number[]>(Collect_LIST_KEY, collectResult);
        }

        if (Array.isArray(joinResult)) {
          // 更新存储中的用户报名数据
          AppStorage.Set<number[]>(Join_Party_LIST_KEY, joinResult);
        }
      } catch (error) {
        console.error('刷新用户数据失败:', error);
      }
    }
  }

  private async loadUserCollections() {
    try {
      const currentUser = GlobalUserInfo.getCurrentUser();
      if (!currentUser || currentUser.id === undefined) {
        console.log('用户未登录或用户ID不存在');
        prompt.showToast({ message: '请先登录' });
        return;
      }

      // 从数据库获取当前用户的收藏列表（使用带权限检查的方法）
      const collectedIds: number[] = await OperationService.getUserCollections(currentUser.id);
      const allParties: PartyModel[] = AppStorage.Get<PartyModel[]>(Party_LIST_KEY) || [];
      this.collections = allParties.filter(party => collectedIds.includes(party.id));
    } catch (error) {
      console.error('加载收藏列表失败:', error);
      prompt.showToast({ message: '加载收藏列表失败' });
    }
  }

  private async loadUserCollectActivities() {
    try {
      const currentUser = GlobalUserInfo.getCurrentUser();
      if (!currentUser || currentUser.id === undefined) {
        console.log('用户未登录或用户ID不存在');
        prompt.showToast({ message: '请先登录' });
        return;
      }

      const httpService = HttpService.getInstance();
      // 获取用户收藏的活动ID列表
      const collectedActivityIds: number[] = await httpService.queryUserCollectActivities(currentUser.id);

      // 获取所有活动并筛选出被收藏的
      const allActivities: ActivityModel[] = await httpService.queryAllActivities();
      this.activities = allActivities.filter(activity => collectedActivityIds.includes(activity.id));
    } catch (error) {
      console.error('加载收藏活动列表失败:', error);
      prompt.showToast({ message: '加载收藏活动列表失败' });
    }
  }

  private async deleteParty(partyId: number) {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || currentUser.id === undefined) {
      prompt.showToast({ message: '请先登录' });
      return;
    }

    try {
      // 使用带权限检查的方法取消收藏
      await OperationService.removeCollection(partyId, currentUser.id);
      this.collections = this.collections.filter(collection => collection.id !== partyId);
      prompt.showToast({ message: '取消收藏成功' });
    } catch (error) {
      console.error('取消收藏失败:', error);
      prompt.showToast({ message: '取消收藏失败' });
    }
  }


  private async deleteActivity(activityId: number) {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || currentUser.id === undefined) {
      prompt.showToast({ message: '请先登录' });
      return;
    }

    try {
      const httpService = HttpService.getInstance();
      // 取消收藏活动
      await httpService.removeActivityCollect(activityId, currentUser.id);

      // 更新本地列表
      this.activities = this.activities.filter(activity => activity.id !== activityId);
      prompt.showToast({ message: '取消收藏成功' });
    } catch (error) {
      console.error('取消活动收藏失败:', error);
      prompt.showToast({ message: '取消活动收藏失败' });
    }
  }

  build() {
    NavDestination() {
      Column() {

        // 切换按钮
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
            ForEach(this.collections, (item: PartyModel) => {
              ListItem() {
                PartyAsActivityCard({
                  party: item,
                  actionButtonText: '取消收藏',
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
                  actionButtonText: '取消收藏',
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
        if (this.showType === 'party' && this.collections.length === 0) {
          Column() {
            Text('暂无收藏的社团')
              .fontSize(16)
              .fontColor('#888888')
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.showType === 'activity' && this.activities.length === 0) {
          Column() {
            Text('暂无收藏的活动')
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
    }.title('我的收藏')
  }
}
