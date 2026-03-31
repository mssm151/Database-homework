
import { PartyModel } from '../model/PartyModel';
import { Party_LIST_KEY } from '../common/GlobalData';
import router from '@ohos.router';
import prompt from '@ohos.prompt';
import { common } from '@kit.AbilityKit';
import { picker } from '@kit.CoreFileKit';
import { HttpService } from '../service/HttpService';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import { checkLoginMy, tryGetIdFromNavPathStack } from '../common/ToDetailPage';
import { OperationResult } from '../common/types';

interface RouterParams {
  partyId?: number | string;
}

@Entry
@Component
export struct EditPartyPage {
  @State party: PartyModel = new PartyModel();
  @State name: string = '';
  @State description: string = '';
  @State startTime: string = '';
  @State endTime: string = '';
  @State isRecruiting: boolean = true;
  @State place: string = '';
  @State tag: string = '';
  @State total: string = '';
  @State imageUrl: string = '';

  aboutToAppear(): void {
    // 检查用户权限
    this.checkAdminPermission();
    tryGetIdFromNavPathStack("EditPartyPage")
    // 获取路由参数
    const routerParams = router.getParams() as RouterParams;

    if (tryGetIdFromNavPathStack("EditPartyPage") !== 0) {
      const partyId = tryGetIdFromNavPathStack("EditPartyPage");

      // 根据 ID 从 PartyList 中查找对应的社团
      const allParties: PartyModel[] = AppStorage.Get<PartyModel[]>(Party_LIST_KEY) || [];
      const foundParty = allParties.find(item => item.id === partyId);
      if (foundParty) {
        this.party = foundParty;
        // 初始化表单数据
        this.name = foundParty.name;
        this.description = foundParty.description;
        this.startTime = foundParty.startTime;
        this.endTime = foundParty.endTime;
        this.isRecruiting = foundParty.isRecruiting;
        this.place = foundParty.place;
        this.tag = foundParty.tag;
        this.total = foundParty.total.toString();
        this.imageUrl = foundParty.imageUrl || ''; // 提供空字符串作为默认值
      }
    }
  }

  // 添加权限检查方法
  private async checkAdminPermission() {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || !currentUser.username) {
      // 非登录用户，跳转到登录页面
      prompt.showToast({ message: '请先登录' });
      checkLoginMy()
      return;
    }

    try {
      const httpService = HttpService.getInstance();
      const userRole = await httpService.checkUserRole(currentUser.username);
      if (userRole !== 'admin') {
        // 非管理员用户，显示提示并返回
        prompt.showToast({ message: '您没有权限编辑社团信息' });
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


      Scroll() {
        Column({ space: 15 }) {

          // 图片选择区域
          Column() {
            if (this.imageUrl) {
              Column() {
                Image(this.imageUrl)
                  .width('100%')
                  .aspectRatio(1.5)
                  .objectFit(ImageFit.Cover)
                  .clip(true)
                  .borderRadius(12)

                Text('当前图片')
                  .fontSize(12)
                  .fontColor('#666666')
                  .margin({ top: 5 })
              }
              .width('90%')
              .margin({ bottom: 10 })
            }

            Button('重新选择图片')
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
            // 社团标题
            Column({ space: 5 }) {
              Text('社团标题')
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)
              TextInput({ placeholder: '请输入社团标题', text: this.name })
                .onChange((value: string) => {
                  this.name = value;
                })
                .width('100%')
                .height(45)
                .backgroundColor('#F8F9FA')
                .borderRadius(12)
                .padding({ left: 15, right: 15 })
            }

            // 社团简介
            Column({ space: 5 }) {
              Text('社团简介')
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)
              TextInput({ placeholder: '请输入社团简介', text: this.description })
                .onChange((value: string) => {
                  this.description = value;
                })
                .width('100%')
                .height(45)
                .backgroundColor('#F8F9FA')
                .borderRadius(12)
                .padding({ left: 15, right: 15 })
            }

            // 活动时间
            Column({ space: 5 }) {
              Text('活动时间')
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)

              Column() {
                Button(`选择开始日期: ${this.getSelectedStartDate() || '未选择'}`)
                  .onClick(() => {
                    this.showStartDatePicker();
                  })
                  .width('100%')
                  .height(45)
                  .backgroundColor('#FFFFFF')
                  .fontColor('#000000')
                  .borderRadius(12)
                  .margin({ bottom: 8 })
                  .fontSize(14)

                Button(`选择开始时间: ${this.getSelectedStartTime() || '未选择'}`)
                  .onClick(() => {
                    this.showStartTimePicker();
                  })
                  .width('100%')
                  .height(45)
                  .backgroundColor('#FFFFFF')
                  .fontColor('#000000')
                  .borderRadius(12)
                  .margin({ bottom: 8 })
                  .fontSize(14)

                // 结束时间选择
                Button(`选择结束日期: ${this.getSelectedEndDate() || '未选择'}`)
                  .onClick(() => {
                    this.showEndDatePicker();
                  })
                  .width('100%')
                  .height(45)
                  .backgroundColor('#FFFFFF')
                  .fontColor('#000000')
                  .borderRadius(12)
                  .margin({ bottom: 8 })
                  .fontSize(14)

                Button(`选择结束时间: ${this.getSelectedEndTime() || '未选择'}`)
                  .onClick(() => {
                    this.showEndTimePicker();
                  })
                  .width('100%')
                  .height(45)
                  .backgroundColor('#FFFFFF')
                  .fontColor('#000000')
                  .borderRadius(12)
                  .margin({ bottom: 8 })
                  .fontSize(14)

                Text(`开始时间: ${this.startTime || '请选择开始时间'}`)
                  .fontSize(12)
                  .fontColor('#666666')
                  .width('100%')
                  .textAlign(TextAlign.Center)

                Text(`结束时间: ${this.endTime || '请选择结束时间'}`)
                  .fontSize(12)
                  .fontColor('#666666')
                  .width('100%')
                  .textAlign(TextAlign.Center)
              }
            }

            // 活动地点
            Column({ space: 5 }) {
              Text('活动地点')
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)
              TextInput({ placeholder: '请输入活动地点', text: this.place })
                .onChange((value: string) => {
                  this.place = value;
                })
                .width('100%')
                .height(45)
                .backgroundColor('#F8F9FA')
                .borderRadius(12)
                .padding({ left: 15, right: 15 })
            }

            // 标签
            Column({ space: 5 }) {
              Text('标签')
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)
              TextInput({ placeholder: '请输入标签', text: this.tag })
                .onChange((value: string) => {
                  this.tag = value;
                })
                .width('100%')
                .height(45)
                .backgroundColor('#F8F9FA')
                .borderRadius(12)
                .padding({ left: 15, right: 15 })
            }

            // 总名额
            Column({ space: 5 }) {
              Text('总名额')
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)
              TextInput({ placeholder: '请输入总名额', text: this.total })
                .onChange((value: string) => {
                  this.total = value;
                })
                .type(InputType.Number)
                .width('100%')
                .height(45)
                .backgroundColor('#F8F9FA')
                .borderRadius(12)
                .padding({ left: 15, right: 15 })
            }

            Column({ space: 5 }) {
              Text('招新状态')
                .fontSize(14)
                .fontColor('#666666')
                .width('100%')
                .textAlign(TextAlign.Start)

              Row() {
                Button(this.isRecruiting ? '招新中' : '停止招新')
                  .onClick(() => {
                    this.isRecruiting = !this.isRecruiting;
                  })
                  .width('100%')
                  .height(45)
                  .backgroundColor(this.isRecruiting ? '#4CAF50' : '#FF9800')
                  .fontColor('#FFFFFF')
                  .borderRadius(12)
              }
            }
            .width('100%')
            .padding({
              left: 20,
              right: 20,
              top: 5,
              bottom: 5
            })
            .backgroundColor('#FFFFFF')
            .borderRadius(12)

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
              this.saveChanges();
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
    }.title('编辑社团')
  }

  private async saveChanges() {
    if (!this.validateInput()) {
      prompt.showToast({ message: '请填写完整信息' });
      return;
    }

    // 获取当前登录用户
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || !currentUser.username) {
      prompt.showToast({ message: '请先登录' });
      return;
    }

    // 更新社团信息
    const updatedParty: PartyModel = {
      id: this.party.id,
      categoryId: this.party.categoryId,
      name: this.name,
      description: this.description,
      startTime: this.startTime,
      endTime: this.endTime,
      isRecruiting: this.isRecruiting,
      place: this.place,
      tag: this.tag,
      total: parseInt(this.total),
      applied: this.party.applied,
      imageUrl: this.imageUrl,
      organizerId: 0
    };

    try {
      const httpService = HttpService.getInstance();
      // 使用更新方法
      const result = await httpService.updateParty(
        this.party.id,
        updatedParty
      );

      if (result.success) {
        // 更新全局社团列表
        const allParties: PartyModel[] = AppStorage.Get<PartyModel[]>(Party_LIST_KEY) || [];
        const updatedParties = allParties.map(p =>
          p.id === this.party.id ? updatedParty : p
        );
        AppStorage.Set<PartyModel[]>(Party_LIST_KEY, updatedParties);

        prompt.showToast({ message: result.message });
        router.back();
      } else {
        prompt.showToast({ message: result.message });
      }
    } catch (error) {
      console.error('更新社团信息失败:', error);
      prompt.showToast({ message: '更新社团信息失败' });
    }
  }


  private validateInput(): boolean {
    return this.name.trim() !== '' &&
      this.description.trim() !== '' &&
      this.startTime.trim() !== '' &&
      this.endTime.trim() !== '' &&
      this.place.trim() !== '' &&
      this.total.trim() !== '' &&
      !isNaN(parseInt(this.total));
  }

  // 获取已选择的日期部分
  private getSelectedStartDate(): string {
    if (this.startTime) {
      return this.startTime.split(' ')[0];
    }
    return '';
  }

  // 获取已选择的开始时间部分
  private getSelectedStartTime(): string {
    if (this.startTime) {
      const timeParts = this.startTime.split(' ');
      if (timeParts.length > 1) {
        return timeParts[1].substring(0, 5);
      }
    }
    return '';
  }

  // 获取已选择的结束日期部分
  private getSelectedEndDate(): string {
    if (this.endTime) {
      return this.endTime.split(' ')[0];
    }
    return '';
  }

  // 获取已选择的结束时间部分
  private getSelectedEndTime(): string {
    if (this.endTime) {
      const timeParts = this.endTime.split(' ');
      if (timeParts.length > 1) {
        return timeParts[1].substring(0, 5);
      }
    }
    return '';
  }

  // 日期选择器 - 需要区分开始日期和结束日期选择
  private showStartDatePicker() {
    this.getUIContext().showDatePickerDialog({
      start: new Date(2020, 1, 1),
      end: new Date(2030, 12, 31),
      selected: this.startTime ? new Date(this.startTime) : new Date(),
      onAccept: (result: DatePickerResult) => {
        const year = result.year ?? new Date().getFullYear();
        const month = result.month ?? (new Date().getMonth() + 1);
        const day = result.day ?? new Date().getDate();

        const currentDate = `${year}-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`;
        const currentTime = this.getSelectedStartTime() || '00:00';
        this.startTime = `${currentDate} ${currentTime}:00`;
      }
    });
  }

  private showEndDatePicker() {
    this.getUIContext().showDatePickerDialog({
      start: new Date(2020, 1, 1),
      end: new Date(2030, 12, 31),
      selected: this.endTime ? new Date(this.endTime) : new Date(),
      onAccept: (result: DatePickerResult) => {
        const year = result.year ?? new Date().getFullYear();
        const month = result.month ?? (new Date().getMonth() + 1);
        const day = result.day ?? new Date().getDate();

        const currentDate = `${year}-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`;
        const currentTime = this.getSelectedEndTime() || '00:00';
        this.endTime = `${currentDate} ${currentTime}:00`;
      }
    });
  }

  // 时间选择器 - 需要区分开始时间和结束时间选择
  private showStartTimePicker() {
    this.getUIContext().showTimePickerDialog({
      selected: this.startTime ? new Date(`2020-01-01 ${this.getSelectedStartTime()}`) : new Date(),
      onAccept: (result: TimePickerResult) => {
        const hour = result.hour ?? 0;
        const minute = result.minute ?? 0;

        const currentDate = this.getSelectedStartDate() || new Date().toISOString().split('T')[0];
        this.startTime = `${currentDate} ${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}:00`;
      }
    });
  }

  private showEndTimePicker() {
    this.getUIContext().showTimePickerDialog({
      selected: this.endTime ? new Date(`2020-01-01 ${this.getSelectedEndTime()}`) : new Date(),
      onAccept: (result: TimePickerResult) => {
        const hour = result.hour ?? 0;
        const minute = result.minute ?? 0;

        const currentDate = this.getSelectedEndDate() || new Date().toISOString().split('T')[0];
        this.endTime = `${currentDate} ${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}:00`;
      }
    });
  }

  // 图片选择功能（复用创建页面的逻辑）
  private async selectImage() {
    try {
      // 获取UIAbilityContext
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;

      // 创建文档选择器实例
      const documentPicker = new picker.DocumentViewPicker(context);

      // 不限制文件类型，直接调用select方法
      const result: string[] = await documentPicker.select();

      if (result && result.length > 0) {
        // 设置图片路径
        this.imageUrl = result[0];
      }
    } catch (error) {
      console.error('选择文件失败:', error);
      prompt.showToast({ message: '选择文件失败' });
    }
  }
}
