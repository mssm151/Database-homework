import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { PartyModel } from '../model/PartyModel';
import { Party_LIST_KEY,Collect_LIST_KEY,Join_Party_LIST_KEY } from '../common/GlobalData';
import { HttpService } from '../service/HttpService';
import {UserModel} from '../model/UserModel'
import {GlobalUserInfo} from '../common/GlobalUserInfo'
const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {

    this.initAppData();
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');

  }
// 社团默认数据已移至HttpService中处理


  private async initAppData() {
    const httpService = HttpService.getInstance();
    const serviceResult = await httpService.initService();

    if (!serviceResult) {
      console.error('HTTP服务初始化失败，将使用默认数据');
    }

    // 加载社团数据
    let initList: PartyModel[] = [];
    try {
      console.log('开始加载社团数据...');
      initList = await httpService.queryAllParties();
      console.log('社团数据加载完成，数量:', initList.length, '数据:', JSON.stringify(initList));
    } catch (error) {
      console.error('加载社团数据失败:', error);
      // 如果查询失败，使用空数组
      initList = [];
    }

    // 创建默认管理员账号（此功能在HTTP服务端实现，客户端不需要处理）

    // 初始化用户相关数据
    let collectList: number[] = [];
    let joinPartyList: number[] = [];

    // 检查当前是否有登录用户（不要覆盖已登录的用户）
    const currentUser: UserModel | undefined = GlobalUserInfo.getCurrentUser();
    console.log('应用启动时检查用户登录状态:', currentUser ? '已登录' : '未登录');
    if (currentUser && currentUser.id !== undefined && currentUser.username) {
      try {
        if (serviceResult) {
          // 获取用户收藏列表
          const collectResult = await httpService.queryUserCollects(currentUser.id);
          // 获取用户报名列表
          const joinResult = await httpService.queryUserJoinParties(currentUser.id);

          // 检查返回结果是否为数组（因为新方法可能返回OperationResult）
          if (Array.isArray(collectResult)) {
            collectList = collectResult;
          }

          if (Array.isArray(joinResult)) {
            joinPartyList = joinResult;
          }
        }
      } catch (error) {
        console.error('加载用户数据失败:', error);
        collectList = [];
        joinPartyList = [];
      }
    }

    console.log('初始化应用数据:', {
      partyListCount: initList.length,
      collectListCount: collectList.length,
      joinPartyListCount: joinPartyList.length
    });

    AppStorage.setOrCreate(Party_LIST_KEY, initList);
    AppStorage.setOrCreate(Collect_LIST_KEY, collectList);
    AppStorage.setOrCreate(Join_Party_LIST_KEY, joinPartyList);
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }


}