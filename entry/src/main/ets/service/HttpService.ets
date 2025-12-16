// import http from '@ohos.net.http';
import { PartyModel } from '../model/PartyModel';
import { ActivityModel } from '../model/ActivityModel';
import { UserModel } from '../model/UserModel';
import { OperationResult } from '../common/types';
import axios, { AxiosInstance, AxiosResponse } from '@ohos/axios';

// 定义HTTP响应的数据结构
interface HttpResponse<T> {
  data?: T;
  result?: T;
  message?: string;
  code?: number;
}

// 定义特定的响应数据结构
interface UserIdResponse {
  id: number;
}

interface UpdateUserInfoRequest {
  nickname: string;
  avatar: string;
}

// 登录响应结构
interface LoginResponse {
  success: boolean;
  user?: UserModel;
  message?: string;
}

// 定义HTTP请求选项
interface HttpRequestHeader {
  'Content-Type': string;
}

// 定义各种请求数据结构
interface PartyRequestData {
  partyId: number;
  userId: number;
}

interface ActivityRequestData {
  activityId: number;
  userId: number;
}

interface requestData {
  partyId?: number;
  activityId?: number;
  userId: number;
}

interface LoginRequestData {
  username: string;
  password: string;
}

interface AISearch {
  parties: PartyModel[];
  activities: ActivityModel[];
}

// 定义Axios错误类型
interface responseData {
  data?: object | string | number | boolean | null;
  status?: number;
  headers?: Record<string, string | number | boolean>;
}

interface AxiosError extends Error {
  code?: string;
  response?: responseData;
  request?: object;
  config?: Record<string, string | number | boolean>;
}

export class HttpService {
  private static instance: HttpService;
  private baseUrl: string = 'http://192.168.51.2:8081'; // 默认地址，可在需要时修改为实际的API地址
  private axiosInstance: AxiosInstance;

  private constructor() {
    // 创建axios实例对象
    this.axiosInstance = axios.create({
      baseURL: this.baseUrl,
      headers: {
        'Content-Type': 'application/json'
      }
    });
  }

  // 设置基础URL的方法，方便在不同环境下切换
  setBaseUrl(url: string): void {
    this.baseUrl = url;
    // 重新创建实例以应用新的baseURL
    this.axiosInstance = axios.create({
      baseURL: this.baseUrl,
      headers: {
        'Content-Type': 'application/json'
      }
    });
  }

  // 获取当前基础URL
  getBaseUrl(): string {
    return this.baseUrl;
  }

  public static getInstance(): HttpService {
    if (!HttpService.instance) {
      HttpService.instance = new HttpService();
    }
    return HttpService.instance;
  }

  // 初始化服务（如果有需要的话）
  async initService(): Promise<boolean> {
    // 这里可以做一些初始化工作
    console.log('HTTP服务初始化完成');
    return true;
  }

  // 登录方法
  login(username: string, password: string): Promise<LoginResponse> {
    const requestData: LoginRequestData = {
      username: username,
      password: password
    };

    return this.axiosInstance.post<HttpResponse<LoginResponse>>('/login', requestData)
      .then((response: AxiosResponse<HttpResponse<LoginResponse>>) => {
        return response.data.data || response.data.result || { success: false, message: '未知错误' };
      })
      .catch((error: AxiosError) => {
        console.error('登录失败:', error);
        const errorResponse: OperationResult = { success: false, message: '登录失败' };
        return Promise.resolve(errorResponse);
      });
  }

  // 查询所有社团数据
  queryAllParties(): Promise<PartyModel[]> {
    return this.axiosInstance.get<HttpResponse<PartyModel[]>>('/parties')
      .then((response: AxiosResponse<HttpResponse<PartyModel[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error('查询所有社团数据失败:', error);
        return Promise.resolve([]);
      });
  }

  // 根据ID查询社团
  queryPartyById(id: number): Promise<PartyModel | null> {
    return this.axiosInstance.get<HttpResponse<PartyModel>>(`/parties/${id}`)
      .then((response: AxiosResponse<HttpResponse<PartyModel>>) => {
        return response.data.data || response.data.result || null;
      })
      .catch((error: AxiosError) => {
        console.error(`查询ID为${id}的社团失败:`, error);
        return Promise.resolve(null);
      });
  }

  // 搜索社团
  searchParties(keyword: string): Promise<PartyModel[]> {
    return this.axiosInstance.get<HttpResponse<PartyModel[]>>(`/parties/search?keyword=${encodeURIComponent(keyword)}`)
      .then((response: AxiosResponse<HttpResponse<PartyModel[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error(`搜索社团关键字"${keyword}"失败:`, error);
        return Promise.resolve([]);
      });
  }

  // 按分类搜索社团
  searchPartiesByCategory(categoryId: number, keyword: string): Promise<PartyModel[]> {
    return this.axiosInstance.get<HttpResponse<PartyModel[]>>(`/parties/category/${categoryId}?keyword=${encodeURIComponent(keyword)}`)
      .then((response: AxiosResponse<HttpResponse<PartyModel[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error(`按分类${categoryId}搜索社团关键字"${keyword}"失败:`, error);
        return Promise.resolve([]);
      });
  }

  // 创建社团方法
  insertParty(party: PartyModel): Promise<OperationResult> {
    return this.axiosInstance.post<HttpResponse<OperationResult>>('/parties', party)
      .then((response: AxiosResponse<HttpResponse<OperationResult>>) => {
        return response.data.data || response.data.result || { success: false, message: '未知错误' };
      })
      .catch((error: AxiosError) => {
        console.error('创建社团失败:', error);
        const errorResponse: OperationResult = { success: false, message: '创建社团失败' };
        return Promise.resolve(errorResponse);
      });
  }

  // 更新社团方法
  updateParty(id: number, party: PartyModel): Promise<OperationResult> {
    return this.axiosInstance.put<HttpResponse<OperationResult>>(`/parties/${id}`, party)
      .then((response: AxiosResponse<HttpResponse<OperationResult>>) => {
        return response.data.data || response.data.result || { success: false, message: '未知错误' };
      })
      .catch((error: AxiosError) => {
        console.error(`更新社团ID${id}失败:`, error);
        const errorResponse: OperationResult = { success: false, message: '更新社团失败' };
        return Promise.resolve(errorResponse);
      });
  }

  // 删除社团方法
  deleteParty(id: number): Promise<OperationResult> {
    return this.axiosInstance.delete<HttpResponse<OperationResult>>(`/parties/${id}`)
      .then((response: AxiosResponse<HttpResponse<OperationResult>>) => {
        return response.data.data || response.data.result || { success: false, message: '未知错误' };
      })
      .catch((error: AxiosError) => {
        console.error(`删除社团ID${id}失败:`, error);
        const errorResponse: OperationResult = { success: false, message: '删除社团失败' };
        return Promise.resolve(errorResponse);
      });
  }

  // 查询所有活动数据
  queryAllActivities(): Promise<ActivityModel[]> {
    return this.axiosInstance.get<HttpResponse<ActivityModel[]>>('/activities')
      .then((response: AxiosResponse<HttpResponse<ActivityModel[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error('查询所有活动数据失败:', error);
        return Promise.resolve([]);
      });
  }

  // 根据ID查询活动
  queryActivityById(id: number): Promise<ActivityModel | null> {
    return this.axiosInstance.get<HttpResponse<ActivityModel>>(`/activities/${id}`)
      .then((response: AxiosResponse<HttpResponse<ActivityModel>>) => {
        return response.data.data || response.data.result || null;
      })
      .catch((error: AxiosError) => {
        console.error(`查询ID为${id}的活动失败:`, error);
        return Promise.resolve(null);
      });
  }

  // 根据社团ID查询活动
  queryActivitiesByPartyId(partyId: number): Promise<ActivityModel[]> {
    return this.axiosInstance.get<HttpResponse<ActivityModel[]>>(`/activities/party/${partyId}`)
      .then((response: AxiosResponse<HttpResponse<ActivityModel[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error(`查询社团ID${partyId}的活动失败:`, error);
        return Promise.resolve([]);
      });
  }

  // 搜索活动
  searchActivities(keyword: string): Promise<ActivityModel[]> {
    return this.axiosInstance.get<HttpResponse<ActivityModel[]>>(`/activities/search?keyword=${encodeURIComponent(keyword)}`)
      .then((response: AxiosResponse<HttpResponse<ActivityModel[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error(`搜索活动关键字"${keyword}"失败:`, error);
        return Promise.resolve([]);
      });
  }

  // 智能搜索（同时搜索社团和活动）
  intelligentSearch(keyword: string): Promise<AISearch> {
    return this.axiosInstance.get<HttpResponse<AISearch>>(`/vectors/textsearch?keyword=${encodeURIComponent(keyword)}`)
      .then((response: AxiosResponse<HttpResponse<AISearch>>) => {
        // 该接口返回混合数据（社团和活动）
        const responseData = response.data.data || response.data.result;
        const mixedResults = Array.isArray(responseData) ? responseData : [];
        // 根据是否有partyId字段区分社团和活动
        const parties: PartyModel[] = [];
        const activities: ActivityModel[] = [];
        
        mixedResults.forEach((item: PartyModel | ActivityModel) => {
          // 使用类型保护检查对象是否有partyId属性
          try {
            const activityItem = item as ActivityModel;
            if (activityItem.partyId !== undefined) {
              activities.push(item as ActivityModel);
            } else {
              parties.push(item as PartyModel);
            }
          } catch (e) {
            // 如果转换失败，默认当作社团处理
            parties.push(item as PartyModel);
          }
        });
        
        const result: AISearch = { parties, activities };
        return result;
      })
      .catch((error: AxiosError) => {
        console.error(`智能搜索关键字"${keyword}"失败:`, error);
        const errorResponse: AISearch = {parties: [], activities: []};
        return Promise.resolve(errorResponse);
      });
  }

  // 根据用户名查询用户
  queryUserByUsername(username: string): Promise<UserModel | null> {
    return this.axiosInstance.get<HttpResponse<UserModel>>(`/users/${username}`)
      .then((response: AxiosResponse<HttpResponse<UserModel>>) => {
        return response.data.data || response.data.result || null;
      })
      .catch((error: AxiosError) => {
        console.error(`查询用户"${username}"失败:`, error);
        return Promise.resolve(null);
      });
  }

  // 插入用户数据
  insertUser(user: UserModel): Promise<number> {
    return this.axiosInstance.post<HttpResponse<UserIdResponse>>('/users', user)
      .then((response: AxiosResponse<HttpResponse<UserIdResponse>>) => {
        const data = response.data.data || response.data.result;
        return data ? data.id : -1;
      })
      .catch((error: AxiosError) => {
        console.error('创建用户失败:', error);
        return Promise.resolve(-1);
      });
  }

  // 检查用户角色
  checkUserRole(username: string): Promise<string> {
    return this.queryUserByUsername(username)
      .then((user) => {
        return user?.role || 'user';
      })
      .catch((error: AxiosError) => {
        console.error(`检查用户"${username}"角色失败:`, error);
        return Promise.resolve('user');
      });
  }

  // 更新用户信息
  updateUserInfo(username: string, nickname: string, avatar: string): Promise<number> {
    const requestData: UpdateUserInfoRequest = {
      nickname: nickname,
      avatar: avatar
    };

    return this.axiosInstance.put<HttpResponse<UserIdResponse>>(`/users/${username}`, requestData)
      .then((response: AxiosResponse<HttpResponse<UserIdResponse>>) => {
        const data = response.data.data || response.data.result;
        return data ? data.id : -1;
      })
      .catch((error: AxiosError) => {
        console.error(`更新用户"${username}"信息失败:`, error);
        return Promise.resolve(-1);
      });
  }

  // 查询用户收藏列表
  queryUserCollects(userId: number): Promise<number[]> {
    return this.axiosInstance.get<HttpResponse<number[]>>(`/users/${userId}/collections`)
      .then((response: AxiosResponse<HttpResponse<number[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error(`查询用户${userId}收藏列表失败:`, error);
        return Promise.resolve([]);
      });
  }

  // 查询用户报名列表
  queryUserJoinParties(userId: number): Promise<number[]> {
    return this.axiosInstance.get<HttpResponse<number[]>>(`/users/${userId}/applications`)
      .then((response: AxiosResponse<HttpResponse<number[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error(`查询用户${userId}报名列表失败:`, error);
        return Promise.resolve([]);
      });
  }

  // 删除收藏
  removeCollect(partyId: number, userId: number): Promise<OperationResult> {
    const requestData: PartyRequestData = {
      partyId: partyId,
      userId: userId
    };

    return this.axiosInstance.delete<HttpResponse<OperationResult>>('/collections', { data: requestData })
      .then((response: AxiosResponse<HttpResponse<OperationResult>>) => {
        return response.data.data || response.data.result || { success: false, message: '未知错误' };
      })
      .catch((error: AxiosError) => {
        console.error(`删除收藏失败:`, error);
        const errorResponse: OperationResult = { success: false, message: '删除收藏失败' };
        return Promise.resolve(errorResponse);
      });
  }

  // 添加收藏
  addCollect(partyId: number, userId: number): Promise<OperationResult> {
    const requestData: PartyRequestData = {
      partyId: partyId,
      userId: userId
    };

    return this.axiosInstance.post<HttpResponse<OperationResult>>('/collections', requestData)
      .then((response: AxiosResponse<HttpResponse<OperationResult>>) => {
        return response.data.data || response.data.result || { success: false, message: '未知错误' };
      })
      .catch((error: AxiosError) => {
        console.error(`添加收藏失败:`, error);
        const errorResponse: OperationResult = { success: false, message: '添加收藏失败' };
        return Promise.resolve(errorResponse);
      });
  }

  // 添加报名
  addJoinParty(partyId: number, userId: number): Promise<OperationResult> {
    const requestData: PartyRequestData = {
      partyId: partyId,
      userId: userId
    };

    return this.axiosInstance.post<HttpResponse<OperationResult>>('/applications', requestData)
      .then((response: AxiosResponse<HttpResponse<OperationResult>>) => {
        return response.data.data || response.data.result || { success: false, message: '未知错误' };
      })
      .catch((error: AxiosError) => {
        console.error(`添加报名失败:`, error);
        const errorResponse: OperationResult = { success: false, message: '添加报名失败' };
        return Promise.resolve(errorResponse);
      });
  }

  // 删除报名
  removeJoinParty(partyId: number, userId: number): Promise<OperationResult> {
    const requestData: PartyRequestData = {
      partyId: partyId,
      userId: userId
    };

    return this.axiosInstance.delete<HttpResponse<OperationResult>>('/applications', { data: requestData })
      .then((response: AxiosResponse<HttpResponse<OperationResult>>) => {
        return response.data.data || response.data.result || { success: false, message: '未知错误' };
      })
      .catch((error: AxiosError) => {
        console.error(`删除报名失败:`, error);
        const errorResponse: OperationResult = { success: false, message: '删除报名失败' };
        return Promise.resolve(errorResponse);
      });
  }

  // 添加活动收藏
  addActivityCollect(activityId: number, userId: number): Promise<number> {
    const requestData: ActivityRequestData = {
      activityId: activityId,
      userId: userId
    };

    return this.axiosInstance.post<HttpResponse<UserIdResponse>>('/activity-collections', requestData)
      .then((response: AxiosResponse<HttpResponse<UserIdResponse>>) => {
        const data = response.data.data || response.data.result;
        return data ? data.id : -1;
      })
      .catch((error: AxiosError) => {
        console.error(`添加活动收藏失败:`, error);
        return Promise.resolve(-1);
      });
  }

  // 取消活动收藏
  removeActivityCollect(activityId: number, userId: number): Promise<number> {
    const requestData: ActivityRequestData = {
      activityId: activityId,
      userId: userId
    };

    return this.axiosInstance.delete<HttpResponse<UserIdResponse>>('/activity-collections', { data: requestData })
      .then((response: AxiosResponse<HttpResponse<UserIdResponse>>) => {
        const data = response.data.data || response.data.result;
        return data ? data.id : -1;
      })
      .catch((error: AxiosError) => {
        console.error(`取消活动收藏失败:`, error);
        return Promise.resolve(-1);
      });
  }

  // 添加活动报名
  addActivityJoin(activityId: number, userId: number): Promise<number> {
    const requestData: ActivityRequestData = {
      activityId: activityId,
      userId: userId
    };

    return this.axiosInstance.post<HttpResponse<UserIdResponse>>('/activity-applications', requestData)
      .then((response: AxiosResponse<HttpResponse<UserIdResponse>>) => {
        const data = response.data.data || response.data.result;
        return data ? data.id : -1;
      })
      .catch((error: AxiosError) => {
        console.error(`添加活动报名失败:`, error);
        return Promise.resolve(-1);
      });
  }

  // 取消活动报名
  removeActivityJoin(activityId: number, userId: number): Promise<number> {
    const requestData: ActivityRequestData = {
      activityId: activityId,
      userId: userId
    };

    return this.axiosInstance.delete<HttpResponse<UserIdResponse>>('/activity-applications', { data: requestData })
      .then((response: AxiosResponse<HttpResponse<UserIdResponse>>) => {
        const data = response.data.data || response.data.result;
        return data ? data.id : -1;
      })
      .catch((error: AxiosError) => {
        console.error(`取消活动报名失败:`, error);
        return Promise.resolve(-1);
      });
  }

  // 查询用户收藏的活动
  queryUserCollectActivities(userId: number): Promise<number[]> {
    return this.axiosInstance.get<HttpResponse<number[]>>(`/users/${userId}/activity-collections`)
      .then((response: AxiosResponse<HttpResponse<number[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error(`查询用户${userId}活动收藏失败:`, error);
        return Promise.resolve([]);
      });
  }

  // 查询用户报名的活动
  queryUserJoinActivities(userId: number): Promise<number[]> {
    return this.axiosInstance.get<HttpResponse<number[]>>(`/users/${userId}/activity-applications`)
      .then((response: AxiosResponse<HttpResponse<number[]>>) => {
        return response.data.data || response.data.result || [];
      })
      .catch((error: AxiosError) => {
        console.error(`查询用户${userId}活动报名失败:`, error);
        return Promise.resolve([]);
      });
  }
}