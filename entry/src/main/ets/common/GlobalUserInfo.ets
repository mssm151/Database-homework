import { UserModel } from '../model/UserModel'

export class GlobalUserInfo {
  private static readonly CURRENT_USER_KEY = 'current_user';

  // 存储当前登录用户信息
  static setCurrentUser(user: UserModel): void {
    try {
      // 验证用户对象完整性
      if (!user.username) {
        console.error('用户对象缺少必要字段: username');
        return;
      }

      console.log('开始存储用户信息到 AppStorage');
      // 使用 SetOrCreate 替代 Set
      AppStorage.SetOrCreate<UserModel>(GlobalUserInfo.CURRENT_USER_KEY, user);
      console.log('用户信息存储完成:', user.username);

      // 立即验证存储是否成功
      const verifyUser = AppStorage.Get<UserModel>(GlobalUserInfo.CURRENT_USER_KEY);
      console.log('存储后立即验证:', verifyUser ? '成功' : '失败');
      if (verifyUser) {
        console.log('验证的用户信息:', JSON.stringify(verifyUser));
      }
    } catch (error) {
      console.error('存储用户信息时发生错误:', error);
    }
  }

  // 获取当前登录用户信息
  static getCurrentUser(): UserModel | undefined {
    try {
      console.log('尝试从 AppStorage 获取用户信息');
      const user = AppStorage.Get<UserModel>(GlobalUserInfo.CURRENT_USER_KEY);
      console.log('获取结果:', user ? '找到用户' : '未找到用户');
      if (user) {
        console.log('用户详细信息:', JSON.stringify(user));
      }
      return user;
    } catch (error) {
      console.error('获取用户信息时发生错误:', error);
      return undefined;
    }
  }

  // 清除当前用户信息（登出时使用）
  static clearCurrentUser(): void {
    try {
      AppStorage.Delete(GlobalUserInfo.CURRENT_USER_KEY);
      console.log('用户信息清除成功');
    } catch (error) {
      console.error('清除用户信息时发生错误:', error);
    }
  }

  // 检查用户是否已登录
  static isLoggedIn(): boolean {
    try {
      const result = AppStorage.Get<UserModel>(GlobalUserInfo.CURRENT_USER_KEY) !== undefined;
      console.log('登录状态检查结果:', result);
      return result;
    } catch (error) {
      console.error('检查登录状态时发生错误:', error);
      return false;
    }
  }
}
