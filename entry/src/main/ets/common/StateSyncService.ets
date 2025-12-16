import { HttpService } from '../service/HttpService';
import { PartyModel } from '../model/PartyModel';
import { GlobalUserInfo } from './GlobalUserInfo';
import { Party_LIST_KEY } from '../common/GlobalData';

export class StateSyncService {
  static async syncCollectState(partyId: number, isCollected: boolean) {
    const httpService = HttpService.getInstance();
    const currentUser = GlobalUserInfo.getCurrentUser();

    if (!currentUser || currentUser.id === undefined) {
      console.log('用户未登录');
      return;
    }

    if (isCollected) {
      // 同步收藏状态到服务器
      await httpService.addCollect(partyId, currentUser.id);
    } else {
      // 从服务器移除收藏
      await httpService.removeCollect(partyId, currentUser.id);
    }
  }

  static async syncJoinPartyState(partyId: number, isJoined: boolean, partyList: PartyModel[]) {
    const httpService = HttpService.getInstance();
    const currentUser = GlobalUserInfo.getCurrentUser();

    if (!currentUser || currentUser.id === undefined) {
      console.log('用户未登录');
      return;
    }

    if (isJoined) {
      // 同步报名状态到服务器
      await httpService.addJoinParty(partyId, currentUser.id);
      // 更新社团报名人数
      const party = partyList.find((p: PartyModel) => p.id === partyId);
      if (party) {
        party.applied += 1;
        // 更新全局状态中的PartyList
        StateSyncService.updateGlobalPartyList(partyList);
      }
    } else {
      // 从服务器移除报名
      await httpService.removeJoinParty(partyId, currentUser.id);
      // 更新社团报名人数
      const party = partyList.find((p: PartyModel) => p.id === partyId);
      if (party) {
        party.applied = Math.max(0, party.applied - 1);
        // 更新全局状态中的PartyList
        StateSyncService.updateGlobalPartyList(partyList);
      }
    }
  }

  // 更新全局PartyList状态
  private static updateGlobalPartyList(partyList: PartyModel[]): void {
    // 更新全局状态
    AppStorage.Set<PartyModel[]>(Party_LIST_KEY, partyList);
  }
}