// SearchResultsComp.ets
import { PartyModel } from '../model/PartyModel';
import { PartyCard } from './PartyCard';
import { Party_LIST_KEY, Collect_LIST_KEY, Join_Party_LIST_KEY } from '../common/GlobalData';

@Component
export struct SearchResultsComp {
  @Prop filteredParties: PartyModel[] = [];
  @Link PartyList: PartyModel[];
  @Link CollectList: number[];
  @Link JoinPartyList: number[];

  build() {
    Column({ space: 15 }) {
      Text(`${this.filteredParties.length} 个搜索结果`)
        .width("98%")
        .fontSize(20)
        .fontWeight(FontWeight.Bold)

      List() {
        ForEach(this.filteredParties, (exam: PartyModel) => {
          ListItem() {
            PartyCard({
              party: exam,
              PartyList: $PartyList,
              CollectList: $CollectList,
              JoinPartyList: $JoinPartyList
            })
              .margin({ bottom: 10, right: 10, left: 10 })
          }
        }, (exam: PartyModel) => exam.id.toString())
      }
      .layoutWeight(1)

      if (this.filteredParties.length === 0) {
        Column() {
          // Image($r('app.media.no_data'))
          //   .width(100)
          //   .height(100)
          //   .margin({ bottom: 20 })
          Text('暂无搜索结果')
            .fontSize(16)
            .fontColor('#888888')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#F2F2F7')
  }
}
