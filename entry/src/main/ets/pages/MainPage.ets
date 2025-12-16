import {HomePage} from '../view/Home'
import {SortPartyPage} from '../view/SortPartyPage'
import {UserPage} from '../view/UserPage'
import {PartyDetail} from '../pages/PartyDetail'
// 添加其他页面导入
import { ActivityDetail } from '../pages/ActivityDetail'
import { CreatePartyPage } from '../pages/CreatePartyPage'
import { MyApplicationsPage } from '../pages/MyApplicationsPage'
import { MyCollectionsPage } from '../pages/MyCollectionsPage'
import { ManagePartiesPage } from '../pages/ManagePartiesPage'
import { EditPartyPage } from '../pages/EditPartyPage'
import { ComprehensiveSearchResult } from '../pages/ComprehensiveSearchResult'
import { EditUserInfoPage } from '../pages/EditUserInfoPage'
import { IndexA } from '../pages/Index'
@Entry
@Component
export  struct MainPage {
  @State activatePage: number = 0
  private readonly bottomBarHeight: number = 56 // 底部栏高度（vp）
  @Provide pathStack: NavPathStack = new NavPathStack()
  
  @Builder PathMap(name:string){
    if (name==="PartyDetail"){
      PartyDetail()
    }
    else if(name === "ActivityDetail"){
      ActivityDetail()
    }
    else if(name === "CreatePartyPage"){
      CreatePartyPage()
    }
    else if(name === "MyApplicationsPage"){
      MyApplicationsPage()
    }
    else if(name === "MyCollectionsPage"){
      MyCollectionsPage()
    }
    else if(name === "ManagePartiesPage"){
      ManagePartiesPage()
    }
    else if(name === "EditPartyPage"){
      EditPartyPage()
    }
    else if(name === "ComprehensiveSearchResult"){
      ComprehensiveSearchResult()
    }
    else if(name === "EditUserInfoPage"){
      EditUserInfoPage()
    }
    else if(name === "Index"){
      IndexA()
    }
  }
  aboutToAppear() {
    // Store the pathStack in AppStorage
    AppStorage.setOrCreate<NavPathStack>('pathStack', this.pathStack);

    // Log original pathStack to confirm it exists
    console.warn("this.pathStack:", this.pathStack);

    // Retrieve and log the stored pathStack
    const retrievedPathStack = AppStorage.Get<NavPathStack>('pathStack');
    console.warn("retrieved pathStack:", retrievedPathStack);
  }
  
  @Builder
  TabBuilder(text: Resource, imgPath: Resource, imgPathActive: Resource, pageIndex: number) {
    Column({ space: 5 }) {
      Image(pageIndex === this.activatePage ? imgPathActive : imgPath)
        .width(24).height(24).objectFit(ImageFit.Contain)
        .animation({
          duration: 200,
          curve: Curve.EaseInOut
        })
      Text(text)
        .fontWeight(FontWeight.Medium)
        .fontSize(12)
        .animation({
          duration: 200,
          curve: Curve.EaseInOut
        })
    }
    .width('33%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.activatePage = pageIndex;
    })
    .animation({
      duration: 200,
      curve: Curve.EaseInOut
    })
  }


  build() {
    Navigation(this.pathStack) {
      Column() {
        /* 内容区：占剩余高度 */
        Stack() {
          if (this.activatePage === 0) HomePage()
          if (this.activatePage === 1) SortPartyPage()
          if (this.activatePage === 2) UserPage()
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor('#F2F2F7') // 添加统一背景色

        /* 底部导航栏 */
        Row() {
          this.TabBuilder($r('app.string.recommend'),
            $r('app.media.home'), $r('app.media.up_arrow'), 0)
          this.TabBuilder($r('app.string.exam'),
            $r('app.media.menu'), $r('app.media.up_arrow'), 1)
          this.TabBuilder($r('app.string.user_center'),
            $r('app.media.user'), $r('app.media.up_arrow'), 2)
        }
        .width('100%')
        .height(this.bottomBarHeight)
        .backgroundColor('#FFFFFF') // 统一背景色为白色
        .shadow({
          // 添加阴影效果
          radius: 4,
          color: '#00000010',
          offsetX: 0,
          offsetY: -2
        })
      }
      .height('100%')
      .width('100%')
      .backgroundColor('#F2F2F7') // 整体背景色统一
    }
    .navDestination(this.PathMap) // 将 PathMap 与 Navigation 关联
  }
}

function Index() {
  throw new Error('Function not implemented.')
}
