// OperationService.ets
import { HttpService } from '../service/HttpService';
import { Party_LIST_KEY, Join_Party_LIST_KEY, Collect_LIST_KEY } from '../common/GlobalData';
import { PartyModel } from '../model/PartyModel';
import { GlobalUserInfo } from '../common/GlobalUserInfo';

export class OperationService {
  // 删除社团操作
  static async deleteParty(partyId: number) {
    // 从服务器删除社团
    const httpService = HttpService.getInstance();
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (currentUser && currentUser.id !== undefined) {
      await httpService.deleteParty(partyId);
    }

    // 更新AppStorage中的社团列表
    const allParties: PartyModel[] = AppStorage.Get<PartyModel[]>(Party_LIST_KEY) || [];
    const updatedParties = allParties.filter(party => party.id !== partyId);
    AppStorage.Set<PartyModel[]>(Party_LIST_KEY, updatedParties);

    // 同时更新相关的收藏和报名信息
    const collectedIds: number[] = AppStorage.Get<number[]>(Collect_LIST_KEY) || [];
    const joinedIds: number[] = AppStorage.Get<number[]>(Join_Party_LIST_KEY) || [];

    const updatedCollectedIds = collectedIds.filter(id => id !== partyId);
    const updatedJoinedIds = joinedIds.filter(id => id !== partyId);

    AppStorage.Set<number[]>(Collect_LIST_KEY, updatedCollectedIds);
    AppStorage.Set<number[]>(Join_Party_LIST_KEY, updatedJoinedIds);
  }

  // 获取用户的收藏列表
  static async getUserCollections(userId: number): Promise<number[]> {
    const httpService = HttpService.getInstance();
    return await httpService.queryUserCollects(userId);
  }

  // 获取用户的报名列表
  static async getUserJoinParties(userId: number): Promise<number[]> {
    const httpService = HttpService.getInstance();
    return await httpService.queryUserJoinParties(userId);
  }

  // 移除收藏（带用户ID）
  static async removeCollection(partyId: number, userId: number): Promise<void> {
    const httpService = HttpService.getInstance();
    await httpService.removeCollect(partyId, userId);
  }

  // 移除报名（带用户ID）
  static async removeJoinParty(partyId: number, userId: number): Promise<void> {
    const httpService = HttpService.getInstance();
    await httpService.removeJoinParty(partyId, userId);
  }

  // 添加收藏
  static async addCollection(partyId: number, userId: number): Promise<void> {
    const httpService = HttpService.getInstance();
    await httpService.addCollect(partyId, userId);
  }

  // 添加报名
  static async addJoinParty(partyId: number, userId: number): Promise<void> {
    const httpService = HttpService.getInstance();
    await httpService.addJoinParty(partyId, userId);
  }
}