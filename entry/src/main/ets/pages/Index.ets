import { LoginParams } from '../common/types';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import {Title} from '../comp/Title'
import {CustomInputComp} from '../comp/CustomInputComp'
import {UserModel} from '../model/UserModel'
import { HttpService } from '../service/HttpService';

@Entry
@Component
export struct IndexA {
  @State username: string = "";
  @State password: string = "";
  @State secondpassword: string = "";

  @State showSettings: boolean = false; // 是否显示设置界面
  @State isLoginMode: boolean = true; // 添加登录/注册模式切换



  build() {
    Column({ space: 15 }) {

      Title()



      // 登录/注册切换
      Row() {
        Text("登录")
          .fontSize(18)
          .fontColor(this.isLoginMode ? '#007DFF' : '#999999')
          .fontWeight(this.isLoginMode ? 600 : 400)
          .onClick(() => {
            this.isLoginMode = true;
          })

        Text("注册")
          .fontSize(18)
          .fontColor(!this.isLoginMode ? '#007DFF' : '#999999')
          .fontWeight(!this.isLoginMode ? 600 : 400)
          .margin({ left: 40 })
          .onClick(() => {
            this.isLoginMode = false;
          })
      }
      .margin({ bottom: 20 })

      // 输入框区域
      Column({ space: 20 }) {
        CustomInputComp({
          placeholder: '请输入用户名',
          text: this.username,
          onChange: val => this.username = val
        })

        CustomInputComp({
          placeholder: '请输入密码',
          text: this.password,
          inputType: InputType.Password,   // 注意属性名对应
          onChange: val => this.password = val
        })
        if (!this.isLoginMode)
        {
          CustomInputComp({
            placeholder: '请确定密码',
            text: this.secondpassword,
            inputType: InputType.Password,   // 注意属性名对应
            onChange: val => this.secondpassword = val
          })
        }
      }
      .margin({ bottom: 30 })

      // 登录按钮
      Button(this.isLoginMode ? "登录" : "注册")
        .width('80%')
        .height(50)
        .borderRadius(25)
        .backgroundColor('#007DFF')
        .fontColor('#ffffff')
        .fontSize(18)
        .fontWeight(500)
        .onClick(async () => {
          if (this.isLoginMode) {
            // 登录逻辑
            await this.handleLogin();
          } else {
            // 注册逻辑
            await this.handleRegister();
          }
        })

      // 忘记密码（可选）
      Text("忘记密码？")
        .fontSize(14)
        .fontColor('#007DFF')
        .margin({ top: 20 })
    }
    .justifyContent(FlexAlign.Start)
    .height('100%')
    .width('100%')
  }

  private async handleLogin() {
    if (!this.username || !this.password) {
      console.log('请输入用户名和密码');
      return;
    }

    try {
      const httpService: HttpService = HttpService.getInstance();
      // 确保使用最新的后端地址
      
      const loginResponse = await httpService.login(this.username, this.password);

      if (loginResponse.success && loginResponse.user) {
        // 登录成功，设置当前用户
        console.log('准备设置用户信息:', JSON.stringify(loginResponse.user));
        GlobalUserInfo.setCurrentUser(loginResponse.user);

        // 添加检查机制
        const storedUser = GlobalUserInfo.getCurrentUser();
        console.log('从存储中读取的用户信息:', storedUser);
        if (storedUser && storedUser.username === loginResponse.user.username) {
          console.log('用户信息设置成功:', storedUser.username);
        } else {
          console.log('警告：用户信息设置可能失败');
          console.log('期望的用户:', loginResponse.user.username);
          console.log('实际存储的用户:', storedUser ? storedUser.username : 'none');
        }

        // 跳转到主页面
        const params: LoginParams = {
          "username": this.username,
          "password": this.password
        }

        this.getUIContext().getRouter().pushUrl({
          url: "pages/MainPage",
          params: params
        });
      } else {
        console.log(loginResponse.message || '用户名或密码错误');
      }
    } catch (error) {
      console.error('登录失败:', error);
    }
  }

  // 添加处理注册的方法
  private async handleRegister() {
    if (!this.username || !this.password || !this.secondpassword) {
      console.log('请填写所有字段');
      return;
    }

    if (this.password !== this.secondpassword) {
      console.log('两次输入的密码不一致');
      return;
    }

    try {
      const httpService: HttpService = HttpService.getInstance();
      // 确保使用最新的后端地址
      
      const existingUser = await httpService.queryUserByUsername(this.username);

      if (existingUser) {
        console.log('用户名已存在');
        return;
      }

      // 创建新用户对象，但不包括密码字段（密码应在后端处理）
      const newUser: UserModel = {
        username: this.username,
        password: this.password,
        nickname: this.username
      };

      const result = await httpService.insertUser(newUser);

      if (result > 0) {
        // 注册成功后直接登录
        console.log('注册成功，正在登录...');
        const params: LoginParams = {
          "username": this.username,
          "password": this.password
        }

        this.getUIContext().getRouter().pushUrl({
          url: "pages/MainPage",
          params: params
        });
      } else {
        console.log('注册失败');
      }
    } catch (error) {
      console.error('注册失败:', error);
    }
  }
}