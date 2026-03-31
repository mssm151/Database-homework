import { PartyModel, PartyTypeModel } from '../model/PartyModel';
import { HttpService } from '../service/HttpService';
import { Party_LIST_KEY } from '../common/GlobalData';
import router from '@ohos.router';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import { checkLoginMy } from '../common/ToDetailPage';
import prompt from '@ohos.prompt';
import common from '@ohos.app.ability.common';
import { OperationResult } from '../common/types';
import { picker } from '@kit.CoreFileKit';

@Entry
@Component
export struct CreatePartyPage {
  @State isAdmin: boolean = false;
  @State categoryId: number = 0; // 默认为技术类
  @State name: string = '';
  @State description: string = '';
  @State startTime: string = '';
  @State endTime: string = '';
  @State isRecruiting: boolean = true;
  @State place: string = '';
  @State tag: string = '';
  @State total: string = '';
  @State imageUrl: string = '';

  // 新增的状态变量，用于日期和时间选择
  @State selectedstartDate: string = '';
  @State selectedendDate: string = '';
  @State selectedstartTime: string = '';
  @State selectedendTime: string = '';
  
  // 定义社团类型数组并初始化
  private partyTypes: PartyTypeModel[] = [
    { id: 0, name: '技术' },
    { id: 1, name: '文艺' },
    { id: 2, name: '体育' },
    { id: 3, name: '公益' },
    { id: 4, name: '学术' }
  ];

  async aboutToAppear(): Promise<void> {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || !currentUser.username) {
      prompt.showToast({ message: '请先登录' });
      checkLoginMy()
      return;
    }

    try {
      // 注意：这里我们仍然使用checkUserRole方法，但会在HttpService中实现它
      const httpService = HttpService.getInstance();
      const userRole = await httpService.checkUserRole(currentUser.username);
      this.isAdmin = userRole === 'admin';

      if (!this.isAdmin) {
        // 非管理员用户，显示提示并返回
        prompt.showToast({ message: '您没有权限创建社团' });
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
          // 顶部标题栏
          // ReturnAndTitle({ title: '创建新社团' })

          // 只有管理员才能看到创建社团的界面
          if (this.isAdmin) {
            // 社团分类选择
            Button(`选择社团分类: ${this.getPartyTypeName(this.categoryId)}`)
              .onClick(() => {
                this.showPartyTypePicker();
              })
              .width('90%')
              .height(45)
              .backgroundColor('#FFFFFF')
              .fontColor('#000000')
              .borderRadius(12)
              .margin({ bottom: 10 })
              .fontSize(16)
              .fontWeight(FontWeight.Medium)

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

                  Text('已选择图片')
                    .fontSize(12)
                    .fontColor('#666666')
                    .margin({ top: 5 })
                }
                .width('90%')
                .margin({ bottom: 10 })
              }

              Button(this.imageUrl ? '重新选择图片' : '选择图片')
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
                TextInput({ placeholder: '请输入社团标题' })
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
                TextInput({ placeholder: '请输入社团简介' })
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
                  // Start Date and Time
                  Text('开始时间')
                    .fontSize(12)
                    .fontColor('#333333')
                    .width('100%')
                    .textAlign(TextAlign.Start)

                  Button(`选择开始日期: ${this.selectedstartDate || '未选择'}`)
                    .onClick(() => {
                      this.showstartDatePicker();
                    })
                    .width('100%')
                    .height(45)
                    .backgroundColor('#FFFFFF')
                    .fontColor('#000000')
                    .borderRadius(12)
                    .margin({ bottom: 8, top: 5 })
                    .fontSize(14)

                  Button(`选择开始时间: ${this.selectedstartTime || '未选择'}`)
                    .onClick(() => {
                      this.showstartTimePicker();
                    })
                    .width('100%')
                    .height(45)
                    .backgroundColor('#FFFFFF')
                    .fontColor('#000000')
                    .borderRadius(12)
                    .margin({ bottom: 8 })
                    .fontSize(14)

                  // End Date and Time
                  Text('结束时间')
                    .fontSize(12)
                    .fontColor('#333333')
                    .width('100%')
                    .textAlign(TextAlign.Start)
                    .margin({ top: 10 })

                  Button(`选择结束日期: ${this.selectedendDate || '未选择'}`)
                    .onClick(() => {
                      this.showendDatePicker();
                    })
                    .width('100%')
                    .height(45)
                    .backgroundColor('#FFFFFF')
                    .fontColor('#000000')
                    .borderRadius(12)
                    .margin({ bottom: 8, top: 5 })
                    .fontSize(14)

                  Button(`选择结束时间: ${this.selectedendTime || '未选择'}`)
                    .onClick(() => {
                      this.showendTimePicker();
                    })
                    .width('100%')
                    .height(45)
                    .backgroundColor('#FFFFFF')
                    .fontColor('#000000')
                    .borderRadius(12)
                    .margin({ bottom: 8 })
                    .fontSize(14)

                  // Display formatted times
                  Text(`开始时间: ${this.startTime || '请选择开始时间'}`)
                    .fontSize(12)
                    .fontColor('#666666')
                    .width('100%')
                    .textAlign(TextAlign.Center)
                    .margin({ top: 5 })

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
                TextInput({ placeholder: '请输入活动地点' })
                  .onChange((value: string) => {
                    this.place = value;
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
                TextInput({ placeholder: '请输入总名额' })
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

            // 创建社团按钮
            Button('创建社团')
              .onClick(() => {
                this.createParty();
              })
              .width('90%')
              .height(50)
              .backgroundColor('#007AFF')
              .fontColor('#FFFFFF')
              .borderRadius(12)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
          } else {
            // 非管理员用户显示提示信息
            Column() {
              Text('您没有权限创建社团')
                .fontSize(16)
                .fontColor('#666666')
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          }
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#F2F2F7')
      }
      .height('100%')
    }.title('创建社团')
  }

  private getPartyTypeName(id: number): string {
    const type: PartyTypeModel | undefined = this.partyTypes.find((item: PartyTypeModel) => item.id === id);
    return type ? type.name : '技术';
  }

  private showPartyTypePicker() {
    const partyTypeNames: string[] = this.partyTypes.map((item: PartyTypeModel) => item.name);

    this.getUIContext().showTextPickerDialog({
      range: partyTypeNames,
      selected: this.categoryId,
      onAccept: (result: TextPickerResult) => {
        const selectedName: string = typeof result.value === 'string' ? result.value : String(result.value);
        const selectedType: PartyTypeModel | undefined = this.partyTypes.find((item: PartyTypeModel) => item.name === selectedName);
        if (selectedType) {
          this.categoryId = selectedType.id;
        }
      }
    });
  }

  private generateUniqueId(): number {
    return Date.now() * 1000 + Math.floor(Math.random() * 1000);
  }

  private async createParty() {
    // 检查必填项
    if (!this.validateInput()) {
      prompt.showToast({ message: '请填写所有必填项' });
      return;
    }

    const currentUser = GlobalUserInfo.getCurrentUser();
    if (!currentUser || !currentUser.username) {
      prompt.showToast({ message: '请先登录' });
      checkLoginMy()
      return;
    }

    // 构造新的社团对象
    const newParty: PartyModel = {
      id: Date.now(),
      categoryId: this.categoryId,
      name: this.name,
      description: this.description,
      startTime: this.startTime,
      endTime: this.endTime,
      isRecruiting: this.isRecruiting,
      place: this.place,
      tag: this.tag,
      total: parseInt(this.total),
      applied: 0,
      imageUrl: this.imageUrl,
      organizerId: 0
    };

    try {
      const httpService: HttpService = HttpService.getInstance();
      // 使用社团创建方法
      const result = await httpService.insertParty(newParty);

      if (result.success) {
        // 更新全局社团列表
        const allParties: PartyModel[] = AppStorage.Get<PartyModel[]>(Party_LIST_KEY) || [];
        const updatedParties = [...allParties, newParty];
        AppStorage.Set<PartyModel[]>(Party_LIST_KEY, updatedParties);

        prompt.showToast({ message: result.message });
      } else {
        prompt.showToast({ message: result.message });
      }
    } catch (error) {
      console.error('创建社团时发生错误:', error);
      prompt.showToast({ message: '创建社团时发生错误' });
    }
  }


  private showstartDatePicker() {
    this.getUIContext().showDatePickerDialog({
      start: new Date(2020, 1, 1),
      end: new Date(2030, 12, 31),
      selected: new Date(),
      onAccept: (result: DatePickerResult) => {
        const year = result.year ?? new Date().getFullYear();
        const month = result.month ?? (new Date().getMonth() + 1);
        const day = result.day ?? new Date().getDate();

        this.selectedstartDate = `${year}-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`;
        this.updateDateTime();
      }
    });
  }
  private showendDatePicker() {
    this.getUIContext().showDatePickerDialog({
      start: new Date(2020, 1, 1),
      end: new Date(2030, 12, 31),
      selected: new Date(),
      onAccept: (result: DatePickerResult) => {
        const year = result.year ?? new Date().getFullYear();
        const month = result.month ?? (new Date().getMonth() + 1);
        const day = result.day ?? new Date().getDate();

        this.selectedendDate = `${year}-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`;
        this.updateDateTime();
      }
    });
  }

  private showstartTimePicker() {
    this.getUIContext().showTimePickerDialog({
      selected: new Date(),
      onAccept: (result: TimePickerResult) => {
        this.selectedstartTime = `${result.hour.toString().padStart(2, '0')}:${result.minute.toString().padStart(2, '0')}`;
        this.updateDateTime();
      }
    });
  }
  private showendTimePicker() {
    this.getUIContext().showTimePickerDialog({
      selected: new Date(),
      onAccept: (result: TimePickerResult) => {
        this.selectedendTime = `${result.hour.toString().padStart(2, '0')}:${result.minute.toString().padStart(2, '0')}`;
        this.updateDateTime();
      }
    });
  }

  private updateDateTime() {
    if (this.selectedstartDate && this.selectedstartTime && this.selectedendDate && this.selectedendTime) {
      // 分别设置开始时间和结束时间
      this.startTime = `${this.selectedstartDate} ${this.selectedstartTime}:00`;
      this.endTime = `${this.selectedendDate} ${this.selectedendTime}:00`;
    }
  }

  private validateInput(): boolean {
    return this.name.trim() !== '' &&
      this.description.trim() !== '' &&
      this.startTime.trim() !== '' &&  // 修改为检查 startTime
      this.endTime.trim() !== '' &&    // 修改为检查 endTime
      this.place.trim() !== '' &&
      this.total.trim() !== '' &&
      !isNaN(parseInt(this.total));
  }

  private async selectImage() {
    try {
      const context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const documentPicker: picker.DocumentViewPicker = new picker.DocumentViewPicker(context);
      const result: string[] = await documentPicker.select();

      if (result && result.length > 0) {
        this.imageUrl = result[0];
      }
    } catch (error) {
      console.error('选择文件失败:', error);
      prompt.showToast({ message: '选择文件失败' });
    }
  }
}
