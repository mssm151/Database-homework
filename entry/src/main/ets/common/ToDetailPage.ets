import { PathCardModel, SearchParamsModel } from "../model/PathStackItemModel";
import { GlobalUserInfo } from "./GlobalUserInfo";


export function pushToPartyDetailPage(partyId:number): void {
  // 获取全局的 NavPathStack 实例
  const navPathStack = AppStorage.get<NavPathStack>('pathStack');
  console.warn("pathStack:",navPathStack);
  let p: PathCardModel = { ItemIndex: partyId }
  if (navPathStack) {
    navPathStack.pushPathByName('PartyDetail',
      p
    );
  }
}
export function pushToPartyManagePage(partyId:number): void {
  // 获取全局的 NavPathStack 实例
  const navPathStack = AppStorage.get<NavPathStack>('pathStack');
  console.warn("pathStack:",navPathStack);
  let p: PathCardModel = { ItemIndex: partyId }
  if (navPathStack) {
    navPathStack.pushPathByName('EditPartyPage',
      p
    );
  }
}

export function pushToActivityDetailPage(activityId:number): void {
  // 获取全局的 NavPathStack 实例
  const navPathStack = AppStorage.get<NavPathStack>('pathStack');
  console.warn("pathStack:",navPathStack);
  let p: PathCardModel = { ItemIndex: activityId }
  if (navPathStack) {
    navPathStack.pushPathByName('ActivityDetail',
      p
    );
  }
}

export function pushToSearchDetailPage(message:string): void {
  // 获取全局的 NavPathStack 实例
  const navPathStack = AppStorage.get<NavPathStack>('pathStack');
  console.warn("pathStack:",navPathStack);
  let p: SearchParamsModel = { message: message }
  if (navPathStack) {
    navPathStack.pushPathByName('ComprehensiveSearchResult',
      p
    );
  }
}

export function pushToPage(name:string): void {
  // 获取全局的 NavPathStack 实例
  const navPathStack = AppStorage.get<NavPathStack>('pathStack');
  console.warn("pathStack:",navPathStack);
  if (navPathStack) {
    navPathStack.pushPathByName(name,null);
  }
}

export function tryGetIdFromNavPathStack(name:string): number {
  try {
    // 获取当前的NavPathStack实例
    const navPathStack = AppStorage.get<NavPathStack>('pathStack');
    if (navPathStack) {
      // 获取当前路径信息
      const param = navPathStack.getParamByName(name) as PathCardModel[];
      console.warn('未能从路由参数或NavPathStack中获取到有效的partyId', param);
      if (param && param.length > 0) {
        const Id: number = param[0].ItemIndex;
        console.warn('未能从路由参数或NavPathStack中获取到有效的partyId', Id);
        return Id;
      }
    }
    // 如果NavPathStack中也没有找到参数，则使用默认值或其他处理方式
    // console.warn('未能从路由参数或NavPathStack中获取到有效的partyId', navPathStack);
  } catch (error) {
    console.error('从NavPathStack获取参数时出错:', error);
  }
  return 0;
}

export function tryGetMessageFromNavPathStack(name:string): string {
  try {
    // 获取当前的NavPathStack实例
    const navPathStack = AppStorage.get<NavPathStack>('pathStack');
    if (navPathStack) {
      // 获取当前路径信息
      const param = navPathStack.getParamByName(name) as SearchParamsModel[];
      console.warn('未能从路由参数或NavPathStack中获取到有效的partyId', param);
      if (param && param.length > 0) {
        const message: string = param[0].message || "";
        return message;
      }
    }
    // 如果NavPathStack中也没有找到参数，则使用默认值或其他处理方式
    console.warn('未能从路由参数或NavPathStack中获取到有效的partyId', navPathStack);
  } catch (error) {
    console.error('从NavPathStack获取参数时出错:', error);
  }
  return "";
}



export function checkLoginMy(): boolean {
  const navPathStack = AppStorage.get<NavPathStack>('pathStack');
  const currentUser = GlobalUserInfo.getCurrentUser();
  if (!currentUser && navPathStack) {
    navPathStack.pushPathByName('PartyDetail',null);
    return false;
  }
  return true;
}