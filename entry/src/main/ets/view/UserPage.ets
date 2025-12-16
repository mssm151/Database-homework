
import router from '@ohos.router'
import { GlobalUserInfo } from '../common/GlobalUserInfo'
import { UserModel } from '../model/UserModel'
import { pushToPage } from '../common/ToDetailPage';
import { HttpService } from '../service/HttpService';

@Component
export struct UserPage {
  @State nickname: string = "未登录";
  @State currentUser: UserModel | undefined = undefined;
  @State isAdmin: boolean = false;

  aboutToAppear(): void {
    this.updateUserInfo();
    this.checkAdminStatus();
  }

  private updateUserInfo(): void {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (currentUser && currentUser.nickname) {
      this.nickname = currentUser.nickname;
    } else {
      this.nickname = '请登录';
    }

    // 检查是否是管理员
    if (currentUser && currentUser.username) {
      try {
        const httpService = HttpService.getInstance();
        httpService.checkUserRole(currentUser.username).then(userRole => {
          this.isAdmin = userRole === 'admin';
        })
      } catch (error) {
        console.error('检查管理员状态失败:', error);
        this.isAdmin = false;
      }
    }
  }

  // 检查用户是否为管理员
  private async checkAdminStatus() {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (currentUser && currentUser.username) {
      try {
        const httpService = HttpService.getInstance();
        const userRole = await httpService.checkUserRole(currentUser.username);
        this.isAdmin = userRole === 'admin';
      } catch (error) {
        console.error('检查管理员状态失败:', error);
        this.isAdmin = false;
      }
    }
  }

  build() {
    Column({ space: 20 }) {
      /* 用户头像和昵称区域 */
      Row() {
        Image($r("app.media.user_icon"))
          .width(80)
          .height(80)
          .borderRadius(40)
          .backgroundColor('#007AFF')
      }
      .margin({ top: 40 })
      .justifyContent(FlexAlign.Center)

      Text(this.nickname)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 10 })

      /* 功能菜单区域 */
      Column({ space: 15 }) {
        this.MenuItem("我的报名", $r('app.media.application_icon'))
        this.MenuItem("我的收藏", $r('app.media.collection'))
        this.MenuItem("修改信息", $r('app.media.edit_icon'))


        // 只有管理员才显示管理社团菜单
        if (this.isAdmin) {
          this.MenuItem("管理社团", $r('app.media.manage_icon'))
          this.MenuItem("创建社团", $r('app.media.create_icon'))
        }

        this.MenuItem("退出登录", $r('app.media.logout_icon'))
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20 })
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#F2F2F7')
  }

  @Builder
  MenuItem(text: string, icon: Resource) {
    Row() {
      Image(icon)
        .width(24)
        .height(24)
        .margin({ right: 15 })

      Text(text)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Start)

      Image($r('app.media.right_arrow'))
        .width(20)
        .height(20)
    }
    .width('100%')
    .height(50)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .padding({ left: 15, right: 15 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      switch (text) {
        case "我的报名":
          this.navigateToMyApplicationsPage();
          break;
        case "我的收藏":
          this.navigateToMyCollectionsPage();
          break;
        case "修改信息":
          this.navigateToEditUserInfoPage();
          break;
        case "创建社团":
          this.navigateToCreatePartyPage();
          break;
        case "管理社团":
          this.navigateToManagePartiesPage();
          break;
        case "退出登录":
          this.logout();
          break;
        default:
          break;
      }
    })
  }

  private navigateToCreatePartyPage() {
    try {
      pushToPage('CreatePartyPage')
    } catch (error) {
      console.error('跳转到创建社团页面失败:', error);
    }
  }

  private navigateToManagePartiesPage() {
    try {
      pushToPage('ManagePartiesPage')
    } catch (error) {
      console.error('跳转到管理社团页面失败:', error);
    }
  }

  private navigateToMyApplicationsPage() {
    try {
      pushToPage('MyApplicationsPage')
    } catch (error) {
      console.error('跳转到我的报名页面失败:', error);
    }
  }

  private navigateToMyCollectionsPage() {
    try {
      pushToPage('MyCollectionsPage')
    } catch (error) {
      console.error('跳转到我的收藏页面失败:', error);
    }
  }

  private logout(): void {
    // 清除当前用户信息
    GlobalUserInfo.clearCurrentUser();
    // 更新显示状态
    this.updateUserInfo();
    // 跳转到登录页面
    router.clear();
    router.push({
      url: 'pages/Index'
    });
    // pushToPage('Index')
  }
  private navigateToEditUserInfoPage() {
    try {
      pushToPage('EditUserInfoPage')
    } catch (error) {
      console.error('跳转到修改信息页面失败:', error);
    }
  }
}
