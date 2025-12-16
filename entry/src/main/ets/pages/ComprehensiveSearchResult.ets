import { HttpService } from '../service/HttpService';
import { PartyModel } from '../model/PartyModel';
import { ActivityModel } from '../model/ActivityModel';
import { PartyCard } from '../comp/PartyCard';
import { ActivityCard } from '../comp/ActivityCard';
import { Party_LIST_KEY, Collect_LIST_KEY, Join_Party_LIST_KEY } from '../common/GlobalData';
import { CustomInputComp } from '../comp/CustomInputComp';
import { tryGetMessageFromNavPathStack } from '../common/ToDetailPage';


// 定义参数结构接口


@Entry
@Component
export struct ComprehensiveSearchResult {
  @State partyResults: PartyModel[] = [];
  @State activityResults: ActivityModel[] = [];
  @State intelligentPartyResults: PartyModel[] = [];  // 智能搜索社团结果
  @State intelligentActivityResults: ActivityModel[] = [];  // 智能搜索活动结果
  @State keyword: string = '';
  @State newKeyword: string = '';
  @StorageLink(Party_LIST_KEY) PartyList: PartyModel[] = [];
  @StorageLink(Collect_LIST_KEY) CollectList: number[] = [];
  @StorageLink(Join_Party_LIST_KEY) JoinPartyList: number[] = [];

  aboutToAppear(): void {
    this.keyword=tryGetMessageFromNavPathStack("ComprehensiveSearchResult")
    this.performSearch(this.keyword);

  }


  // 执行搜索操作
  async performSearch(keyword: string) {
    const httpService = HttpService.getInstance();
    this.partyResults = await httpService.searchParties(keyword) || [];
    this.activityResults = await httpService.searchActivities(keyword) || [];
    
    // 执行智能搜索
    const intelligentResults = await httpService.intelligentSearch(keyword);
    this.intelligentPartyResults = intelligentResults.parties || [];
    this.intelligentActivityResults = intelligentResults.activities || [];
  }

  performNewSearch() {
    if (this.newKeyword.trim() !== '') {
      this.keyword = this.newKeyword;
      this.performSearch(this.newKeyword);
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部导航栏，包含返回按钮和搜索框
        Row() {
          CustomInputComp({
            placeholder: '综合搜索...',
            text: this.newKeyword,
            onChange: val => this.newKeyword = val
          })
            .layoutWeight(1)

          Image($r('app.media.search'))
            .width(24)
            .height(24)
            .margin({ left: 8 })
            .onClick(() => {
              this.performNewSearch();
            })
        }
        .width('100%')
        .padding({
          top: 8,
          left: 16,
          right: 16,
          bottom: 10
        })
        .backgroundColor('#F8F9FA')
        .alignItems(VerticalAlign.Center)

        Text(`"${this.keyword}" 的搜索结果`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .padding({
            top: 8,
            left: 16,
            right: 16,
            bottom: 8
          })

        Scroll() {
          Column({ space: 15 }) {
            // 显示社团搜索结果
            if (this.partyResults && this.partyResults.length > 0) {
              Text('社团')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .padding({ left: 16 })
                .textAlign(TextAlign.Start)

              ForEach(this.partyResults, (party: PartyModel) => {
                PartyCard({
                  party: party,
                  PartyList: this.PartyList,
                  CollectList: this.CollectList,
                  JoinPartyList: this.JoinPartyList
                })
                  .margin({ bottom: 10, left: 10, right: 10 })
              }, (party: PartyModel) => (party.id !== undefined && party.id !== null) ? party.id.toString() : Math.random().toString())
            }

            // 显示活动搜索结果
            if (this.activityResults && this.activityResults.length > 0) {
              Text('活动')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .padding({ left: 16 })
                .textAlign(TextAlign.Start)
                .margin({ top: 10 })

              ForEach(this.activityResults, (activity: ActivityModel) => {
                ActivityCard({ activity: activity })
                  .margin({ bottom: 10, left: 10, right: 10 })
              }, (activity: ActivityModel) => (activity.id !== undefined && activity.id !== null) ? activity.id.toString() : Math.random().toString())
            }
            
            // 显示智能搜索结果 - 社团
            if (this.intelligentPartyResults && this.intelligentPartyResults.length > 0) {
              Text('智能推荐社团')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .padding({ left: 16 })
                .textAlign(TextAlign.Start)
                .margin({ top: 10 })

              ForEach(this.intelligentPartyResults, (party: PartyModel) => {
                PartyCard({
                  party: party,
                  PartyList: this.PartyList,
                  CollectList: this.CollectList,
                  JoinPartyList: this.JoinPartyList
                })
                  .margin({ bottom: 10, left: 10, right: 10 })
              }, (party: PartyModel) => (party.id !== undefined && party.id !== null) ? party.id.toString() : Math.random().toString())
            }

            // 显示智能搜索结果 - 活动
            if (this.intelligentActivityResults && this.intelligentActivityResults.length > 0) {
              Text('智能推荐活动')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .padding({ left: 16 })
                .textAlign(TextAlign.Start)
                .margin({ top: 10 })

              ForEach(this.intelligentActivityResults, (activity: ActivityModel) => {
                ActivityCard({ activity: activity })
                  .margin({ bottom: 10, left: 10, right: 10 })
              }, (activity: ActivityModel) => (activity.id !== undefined && activity.id !== null) ? activity.id.toString() : Math.random().toString())
            }

            // 无结果提示
            if ((!this.partyResults || this.partyResults.length === 0) && (!this.activityResults || this.activityResults.length === 0) && 
                (!this.intelligentPartyResults || this.intelligentPartyResults.length === 0) && (!this.intelligentActivityResults || this.intelligentActivityResults.length === 0)) {
              Text('未找到相关结果')
                .fontSize(16)
                .fontColor('#666666')
                .margin({ top: 50 })
            }
          }
          .width('100%')
        }
        .layoutWeight(1)
      }
      .backgroundColor('#F2F2F7')
      .height('100%')
      .width('100%')
    }.title('综合搜索结果')
  }
}