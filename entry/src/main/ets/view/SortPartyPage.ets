import {CustomInputComp} from '../comp/CustomInputComp'
import { HttpService } from '../service/HttpService';
import { Party_LIST_KEY, Collect_LIST_KEY, Join_Party_LIST_KEY } from '../common/GlobalData';
import { PartyModel } from '../model/PartyModel';
import { TabModel } from '../model/TabModel';
import { SearchResultsComp } from '../comp/SearchResultsComp';
import { GlobalUserInfo } from '../common/GlobalUserInfo';
import { checkLoginMy, pushToSearchDetailPage } from '../common/ToDetailPage';
import { PartyCard } from '../comp/PartyCard';

@Component
struct ListPage {
  @StorageLink(Party_LIST_KEY) PartyList: PartyModel[] = [];
  @StorageLink(Collect_LIST_KEY) CollectList: number[] = [];
  @StorageLink(Join_Party_LIST_KEY) JoinPartyList: number[] = [];
  @Prop pageId: number = 0
  @Prop title: string = ''

  private async refreshUserData() {
    const currentUser = GlobalUserInfo.getCurrentUser();
    if (currentUser && currentUser.id !== undefined && currentUser.username) {
      try {
        const httpService = HttpService.getInstance();
        // 获取用户收藏列表
        const collectResult = await httpService.queryUserCollects(currentUser.id);
        // 获取用户报名列表
        const joinResult = await httpService.queryUserJoinParties(currentUser.id);

        // 检查返回结果是否为数组（因为新方法可能返回OperationResult）
        if (Array.isArray(collectResult)) {
          // 更新存储中的用户收藏数据
          AppStorage.Set<number[]>(Collect_LIST_KEY, collectResult);
        }

        if (Array.isArray(joinResult)) {
          // 更新存储中的用户报名数据
          AppStorage.Set<number[]>(Join_Party_LIST_KEY, joinResult);
        }
      } catch (error) {
        console.error('刷新用户数据失败:', error);
      }
    }
  }
  private async refreshPartiesList() {
    try {
      const httpService = HttpService.getInstance();
      httpService.queryAllParties().then((parties) => {
        console.log('所有活动:', parties);
        this.PartyList = parties;
      });

    } catch (error) {
      console.error('获取活动列表失败:', error);
    }
  }

  aboutToAppear() {
    // 页面加载时刷新用户相关数据
    this.refreshUserData();
    this.refreshPartiesList();
  }

  build() {
    Column({ space: 15 }) {
      Text(this.title)
        .width("98%")
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
      List() {
        ForEach(this.PartyList.filter(e => e.categoryId === this.pageId), (exam: PartyModel) => {
          ListItem() {
            PartyCard({
              party: exam,
              PartyList: this.PartyList,
              CollectList: this.CollectList,
              JoinPartyList: this.JoinPartyList
            })
              .margin({ bottom: 10, right: 10, left: 10 })
          }
        }, (exam: PartyModel) => exam.id.toString())
      }
      .layoutWeight(1)
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#F2F2F7')
  }
}

@Component
export struct SortPartyPage {
  // bottomBarHeight: number = 0
  @StorageLink(Party_LIST_KEY) PartyList: PartyModel[] = [];
  @State usersearch: string = ''
  @State activatePage: number = 0
  @State filteredParties: PartyModel[] = []
  @StorageLink(Collect_LIST_KEY) CollectList: number[] = [];
  @StorageLink(Join_Party_LIST_KEY) JoinPartyList: number[] = [];

  @Builder
  TabBuilder(text: string, tabId: number) {
    Column() {
      Text(text)
        .fontSize(14)
        .fontWeight(this.activatePage === tabId ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.activatePage === tabId ? '#007AFF' : '#8E8E93')
    }
    .width(80)
    .height(36)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(this.activatePage === tabId ? '#E5F1FF' : '#FFFFFF')
    .borderRadius(18)
    .margin({ left: 4, right: 4 })
    .animation({
      duration: 200,
      curve: Curve.EaseInOut
    })
    .onClick(() => this.onTabChange(tabId))
  }

  @State TabList: TabModel[] = [
    {
      id: 0,
      title: '技术',
    },
    {
      id: 1,
      title: '文艺',
    },
    {
      id: 2,
      title: '体育',
    },
    {
      id: 3,
      title: '公益',
    }
  ]

  build() {
    Column({ space: 15 }) {
      Row() {
        CustomInputComp({
          placeholder: '综合搜索...',
          text: this.usersearch,
          onChange: (val) => this.onSearchTextChange(val)
        })
          .layoutWeight(1)
          
        Image($r('app.media.search'))
          .width(24)
          .height(24)
          .margin({ left: 8 })
          .onClick(() => {
            pushToSearchDetailPage(this.usersearch)
          })
      }
      .padding({ left: 16, right: 16, top: 8 ,bottom: 10})
      .backgroundColor('#F8F9FA')
      .borderRadius(12)

      // Horizontal tab navigation
      Scroll() {
        Row() {
          ForEach(this.TabList, (tab: TabModel) => {
            this.TabBuilder(tab.title, tab.id)
          }, (tab: TabModel) => tab.id.toString())
        }
        .padding({ left: 16, right: 16 })
        .width('100%')
        .height(46)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height(46)

      Stack() {
        if (this.usersearch === '') {
          ListPage({ pageId: this.activatePage, title: this.TabList[this.activatePage].title })
        } else {
          SearchResultsComp({
            filteredParties: this.filteredParties,
            PartyList: $PartyList,
            CollectList: $CollectList,
            JoinPartyList: $JoinPartyList
          })
        }
      }
      .layoutWeight(1)
      .width('100%')
      .height('100%')
    }
    .layoutWeight(1)
    .width('100%')
    // .padding({ bottom: this.bottomBarHeight })
    .backgroundColor('#F2F2F7')
  }

  private filterParties(): void {
    if (this.usersearch === '') {
      this.filteredParties = this.PartyList.filter(party => party.categoryId === this.activatePage);
    } else {
      this.filteredParties = this.PartyList.filter(party =>
      party.categoryId === this.activatePage &&
        (party.name.includes(this.usersearch) ||
        party.description.includes(this.usersearch) ||
        party.place.includes(this.usersearch))
      );
    }
  }

  private onSearchTextChange(value: string): void {
    this.usersearch = value;
    this.filterParties();
  }

  private onTabChange(tabId: number): void {
    this.activatePage = tabId;
    this.filterParties();
  }
}