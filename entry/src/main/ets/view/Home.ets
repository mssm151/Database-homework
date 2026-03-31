import { HttpService } from '../service/HttpService';
import { Party_LIST_KEY, Collect_LIST_KEY, Join_Party_LIST_KEY } from '../common/GlobalData';
import { PartyModel } from '../model/PartyModel';
import { ActivityModel } from '../model/ActivityModel';
import { CustomInputComp } from '../comp/CustomInputComp';
import router from '@ohos.router';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import { checkLoginMy, pushToSearchDetailPage } from '../common/ToDetailPage';
import { ActivityCard } from '../comp/ActivityCard';

@Component
struct HomePage {
  @State message: string = '欢迎登陆'
  @State username: string = ''
  @State searchInfo: string = ''
  @State swiperImages: Resource[] = [
    $r('app.media.swiper1'),
    $r('app.media.swiper2'),
    $r('app.media.swiper3'),
    $r('app.media.swiper4'),
    $r('app.media.swiper5'),
    $r('app.media.swiper6')
  ]
  @StorageLink(Party_LIST_KEY) PartyList: PartyModel[] = [];
  @State activityList: ActivityModel[] = [];
  @StorageLink(Collect_LIST_KEY) CollectList: number[] = [];
  @StorageLink(Join_Party_LIST_KEY) JoinPartyList: number[] = [];

  // 刷新用户相关数据
  private async refreshUserData() {
    // 检查登录状态
    if (!checkLoginMy()) return;

    const currentUser = GlobalUserInfo.getCurrentUser();
    if (currentUser && currentUser.id !== undefined && currentUser.username) {
      try {
        const httpService = HttpService.getInstance();
        // 获取用户收藏列表
        const collectResult = await httpService.queryUserCollects(currentUser.id);
        // 获取用户报名列表
        const joinResult = await httpService.queryUserJoinParties(currentUser.id);

        // 检查返回结果是否为数组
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

  // 刷新活动列表数据
  private async refreshActivityList() {
    try {
      const httpService = HttpService.getInstance();
      httpService.queryAllActivities().then((activities) => {
        console.log('所有活动:', activities);
        this.activityList = activities;
      });

    } catch (error) {
      console.error('获取活动列表失败:', error);
    }
  }

  // 页面加载时执行
  aboutToAppear() {
    // 刷新用户相关数据
    this.refreshUserData();
    // 刷新活动列表数据
    this.refreshActivityList();

  }

  build() {
    Column({ space: 15 }) {
      Row() {
        CustomInputComp({
          placeholder: '综合搜索...',
          text: this.searchInfo,
          onChange: val => this.searchInfo = val
        })
          .layoutWeight(1)

        Image($r('app.media.search'))
          .width(24)
          .height(24)
          .margin({ left: 8 })
          .onClick(() => {
            // 点击搜索图标时跳转到综合搜索结果页面
            if (this.searchInfo.trim() !== '') {
              pushToSearchDetailPage(this.searchInfo)
            }
          })
      }
      .padding({ left: 16, right: 16, top: 8, bottom: 10 })
      .backgroundColor('#F8F9FA')
      .borderRadius(12)

      // 轮播图
      Swiper() {
        ForEach(this.swiperImages, (img: Resource) => {
          Image(img).width("95%").borderRadius(8)
        })
      }.autoPlay(true).interval(3000).loop(true)

      Text('活动推荐')
        .width("98%")
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#000000')

      List() {
        ForEach(this.activityList, (activity: ActivityModel) => {
          ListItem() {
            ActivityCard({
              activity: activity
            })
              .margin({ bottom: 10, right: 10, left: 10 })
          }
          .sticky(Sticky.None)
        }, (activity: ActivityModel) => activity.id.toString())
      }.layoutWeight(1)
    }
    .backgroundColor('#F2F2F7')
    .height('100%')
    .width('100%')
  }
}

export { HomePage };
