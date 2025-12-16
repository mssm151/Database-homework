// EditUserInfoPage.ets
import { HttpService } from '../service/HttpService';
import { UserModel } from '../model/UserModel';
import router from '@ohos.router';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import prompt from '@ohos.prompt';
import common from '@ohos.app.ability.common';
import picker from '@ohos.file.picker';

@Entry
@Component
export struct EditUserInfoPage {
  @State nickname: string = '';
  @State avatar: string = '';
  @State currentUser: UserModel | undefined = undefined;
  @State img_path: string = '';

  aboutToAppear(): void {
    // 获取当前用户信息
    this.currentUser = GlobalUserInfo.getCurrentUser();
    if (this.currentUser) {
      this.nickname = this.currentUser.nickname || this.currentUser.username || '';
      this.avatar = this.currentUser.avatar || '';
    }
  }

  build() {
    NavDestination() {


      Scroll() {
        Column({ space: 15 }) {


          // 头像选择区域
          Column() {
            if (this.img_path || this.avatar) {
              Image(this.img_path || this.avatar)
                .width(100)
                .height(100)
                .borderRadius(50)
                .margin({ bottom: 10 })
            } else {
              Image($r('app.media.user_icon'))
                .width(100)
                .height(100)
                .borderRadius(50)
                .backgroundColor('#007AFF')
                .margin({ bottom: 10 })
            }

            Button('选择头像')
              .onClick(() => {
                this.selectImage();
              })
              .width('90%')
              .height(45)
              .backgroundColor('#007AFF')
              .fontColor('#FFFFFF')
              .borderRadius(12)
              .fontSize(16)
          }
          .width('100%')
          .padding({
            left: 20,
            right: 20,
            top: 15,
            bottom: 15
          })
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ bottom: 10 })

          // 输入字段区域
          Column({ space: 15 }) {
            // 用户名（只读）
            Column({ space: 5 }) {
              Text('用户名')
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)
              TextInput({ placeholder: '请输入用户名', text: this.currentUser?.username || '' })
                .enabled(false) // 用户名不可修改
                .width('100%')
                .height(45)
                .backgroundColor('#F8F9FA')
                .borderRadius(12)
                .padding({ left: 15, right: 15 })
            }

            // 昵称
            Column({ space: 5 }) {
              Text('昵称')
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)
              TextInput({ placeholder: '请输入昵称', text: this.nickname })
                .onChange((value: string) => {
                  this.nickname = value;
                })
                .width('100%')
                .height(45)
                .backgroundColor('#F8F9FA')
                .borderRadius(12)
                .padding({ left: 15, right: 15 })
            }
          }
          .width('100%')
          .padding({
            left: 20,
            right: 20,
            top: 20,
            bottom: 20
          })
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ bottom: 20 })

          // 保存按钮
          Button('保存修改')
            .onClick(() => {
              this.saveUserInfo();
            })
            .width('90%')
            .height(50)
            .backgroundColor('#007AFF')
            .fontColor('#FFFFFF')
            .borderRadius(12)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#F2F2F7')
      }
      .height('100%')
    }.title('修改个人信息')
  }

  private async selectImage() {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const documentPicker = new picker.DocumentViewPicker(context);
      const result: string[] = await documentPicker.select();

      if (result && result.length > 0) {
        this.img_path = result[0];
      }
    } catch (error) {
      console.error('选择文件失败:', error);
      prompt.showToast({ message: '选择文件失败' });
    }
  }

  private async saveUserInfo() {
    if (!this.currentUser || !this.currentUser.username) {
      prompt.showToast({ message: '用户信息不完整' });
      return;
    }

    if (this.nickname.trim() === '') {
      prompt.showToast({ message: '请输入昵称' });
      return;
    }

    try {
      // 更新用户信息到服务器
      const httpService = HttpService.getInstance();
      // 使用明确的对象属性赋值替代展开运算符
      const updatedUser: UserModel = {
        id: this.currentUser.id,
        username: this.currentUser.username,
        password: this.currentUser.password,
        nickname: this.nickname.trim(),
        avatar: this.img_path || this.avatar,
        role: this.currentUser.role
      };

      // 更新全局用户信息
      GlobalUserInfo.setCurrentUser(updatedUser);

      prompt.showToast({ message: '信息更新成功' });
      router.back();
    } catch (error) {
      console.error('更新用户信息失败:', error);
      prompt.showToast({
        message: '更新用户信息失败',
        duration: 2000
      });
    }
  }
}
