export class ExamSubjectModel {
  id: number = 0
  name: string = ''
  total_exams: number = 0
  finished_count: number = 0
}

export class PartyTypeModel {
  id: number = 0 // 试卷ID
  name: string = '' // 试卷所属科目ID
}

export class PartyModel {
  id: number = 0 // 社团ID
  name: string = '' // 社团名称
  description: string = '' // 社团简介
  categoryId: number = 0 // 社团分类ID
  imageUrl: string = '' // 图片URL
  organizerId: number = 0 // 组织者ID
  startTime: string = '' // 时间
  endTime: string = '' // 时间
  isRecruiting: boolean = true // 是否正在招新
  place: string = '' // 地点
  tag: string = '' // 标签
  total: number = 50 // 总名额
  applied: number = 0 // 已报名额
}