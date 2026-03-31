import { PartyModel } from '../model/PartyModel';
import { HttpService } from '../service/HttpService';
import { Party_LIST_KEY } from '../common/GlobalData';
import router from '@ohos.router';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import prompt from '@ohos.prompt';
import { OperationResult } from '../common/types';
import { PartyManagerCard } from '../comp/PartyManagerCard';
import { pushToPartyManagePage } from '../common/ToDetailPage';

@Entry
@Component
export struct ManagePartiesPage {
  @State parties: PartyModel[] = [];
  @State isAdmin: boolean = false;

  aboutToAppear(): void {
    // 检查用户权限
    this.checkAdminPermission();
    // 获取所有社团列表
    this.parties = AppStorage.Get<PartyModel[]>(Party_LIST_KEY) || [];
  }

  // 检查用户是否为管理员
  private async checkAdminPermission() {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || !currentUser.username) {
      // 非登录用户，跳转到登录页面
      router.push({
        url: 'pages/Index'
      });
      return;
    }

    try {
      const httpService = HttpService.getInstance();
      const userRole = await httpService.checkUserRole(currentUser.username);
      this.isAdmin = userRole === 'admin';

      if (!this.isAdmin) {
        // 非管理员用户，显示提示并返回
        prompt.showToast({ message: '您没有权限访问此页面' });
        router.back();
      }
    } catch (error) {
      console.error('检查用户权限失败:', error);
      prompt.showToast({ message: '权限检查失败' });
      router.back();
    }
  }

  build() {
    NavDestination() {


      Column() {


        // 只有管理员才能看到管理内容
        if (this.isAdmin) {
          List({ space: 10 }) {
            ForEach(this.parties, (item: PartyModel) => {
              ListItem() {
                PartyManagerCard({
                  party: item,
                  actionButtonText: '删除',
                  showActionDelButton: true,
                  onActionDel: async () => {
                    this.deleteParty(item.id)
                  },
                  onActionClickCard: async () => {
                    pushToPartyManagePage(item.id)
                  }
                })
              }
            }, (item: PartyModel) => item.id.toString())
          }
          .layoutWeight(1)
        } else {
          Column() {
            Text('您没有权限访问此页面')
              .fontSize(16)
              .fontColor('#666666')
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        }
      }
      .padding(20)
      .width('100%')
      .height('100%')
      .backgroundColor('#F2F2F7')
    }.title('管理社团')
  }

  private async deleteParty(partyId: number) {
    // 再次检查权限
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || !currentUser.username) {
      prompt.showToast({ message: '请先登录' });
      return;
    }

    try {
      // 使用 OperationService 删除社团
      const httpService = HttpService.getInstance();
      const result = await httpService.deleteParty(partyId);

      if (result.success) {
        // 更新本地状态
        this.parties = this.parties.filter(party => party.id !== partyId);
        // 同时更新全局存储
        const allParties: PartyModel[] = AppStorage.Get<PartyModel[]>(Party_LIST_KEY) || [];
        const updatedParties = allParties.filter(party => party.id !== partyId);
        AppStorage.Set<PartyModel[]>(Party_LIST_KEY, updatedParties);

        prompt.showToast({ message: result.message });
      } else {
        prompt.showToast({ message: result.message });
      }
    } catch (error) {
      console.error('删除社团失败:', error);
      prompt.showToast({ message: '删除社团失败' });
    }
  }
}
