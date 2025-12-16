import { BusinessError } from '@kit.BasicServicesKit';
import { http } from '@kit.NetworkKit';
import { PartyModel } from '../model/PartyModel';
import { ActivityModel } from '../model/ActivityModel';
import { UserModel } from '../model/UserModel';
import { OperationResult } from '../common/types';
import axios, { AxiosResponse } from '@ohos/axios'

const URL = 'http://192.168.51.2:8081';
const TAG = 'HTTP';

interface LoginRequestData {
  username: string;
  password: string;
}

interface LoginResponse {
  success: boolean;
  user?: UserModel;
  message?: string;
}

class AxiosUtils {
  private token: string = '';
  // 创建axios实例对象
  private instance = axios.create({
    baseURL: URL,
    headers: {
      'Content-Type':'application/json'
    }
  });

  login(username: string, password: string): Promise<void> {
    const requestData: LoginRequestData = {
      username: username,
      password: password
    };
    return this.instance.post('/login', requestData)
      .then((response: AxiosResponse<LoginResponse>) => {
        // 处理响应
        console.log('Login response:', response.data);
      });
  }
}

export default new AxiosUtils();