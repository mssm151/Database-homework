from flask import Flask, jsonify, request
from flask_cors import CORS

from instance.app import bad, created, not_found
from models import db, Party, Activity, User, Collection, Application, ActivityCollection, ActivityApplication
from config import Config
from typing import List
from vector_db import SimpleVectorDB
from sentence_transformers import SentenceTransformer
import json
from transformers import AutoModel, AutoTokenizer
import torch

# 加载千问模型
def load_qwen_model():
    model_name = r"./Qwen-Instruct"
    tokenizer = AutoTokenizer.from_pretrained(model_name)
    model = AutoModel.from_pretrained(model_name)

    # 如果有 CUDA，就加载到 GPU
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    model = model.to(device)

    return model, tokenizer, device

# 初始化千问模型
QWEN_MODEL, QWEN_TOKENIZER, DEVICE = load_qwen_model()

# 使用千问模型生成向量
def qwen_vector(text: str) -> List[float]:
    inputs = QWEN_TOKENIZER(text, return_tensors="pt", padding=True, truncation=True).to(DEVICE)
    with torch.no_grad():
        outputs = QWEN_MODEL(**inputs)
        embeddings = outputs.last_hidden_state.mean(dim=1).squeeze().cpu().tolist()
    return embeddings[:128]

# 初始化模型和工具函数
# TEXT_MODEL = SentenceTransformer('./model/all-MiniLM-L6-v2')


def ok(data='', msg=''):
    return jsonify({'result': data, 'code': 200, 'message': msg})


def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)
    CORS(app)
    vector_db = SimpleVectorDB()
    db.init_app(app)

    with app.app_context():
        db.create_all()

        # 初始化测试社团的向量
        if len(vector_db.vectors) == 0:
            # 删除dummy_vector，改用千问模型生成真实向量
            for party in Party.query.all():
                # 使用千问模型生成向量（与查询逻辑一致）
                vec = qwen_vector(party.name + party.description)
                vector_db.insert_vector(vec, party.id)
            # 新增：处理活动向量
            for activity in Activity.query.all():
                vec = qwen_vector(activity.name + activity.description)
                vector_db.insert_vector(vec, activity.id)

        # -------------------------- 手动编写的社团数据 --------------------------
        # 技术类社团（20个）
        tech_parties = [
            {"name": "Python编程社_1",
             "description": "专注于Python后端开发技术分享和交流的社团，定期开展爬虫、数据分析实战课程", "category_id": 0,
             "place": "北京市海淀区", "tag": "技术", "total": 50, "applied": 28, "isRecruiting": True},
            {"name": "Java开发社_2", "description": "探讨JavaEE、SpringBoot框架前沿发展与应用的平台，主打企业级项目实战",
             "category_id": 0, "place": "上海市浦东新区", "tag": "技术", "total": 45, "applied": 22,
             "isRecruiting": True},
            {"name": "前端开发社_3", "description": "学习和实践Vue、React、小程序开发技能的社团组织，每周进行页面重构练习",
             "category_id": 0, "place": "广州市天河区", "tag": "技术", "total": 40, "applied": 19,
             "isRecruiting": True},
            {"name": "人工智能社_4", "description": "专注于机器学习算法分享和交流的社团，涵盖TensorFlow、PyTorch实战",
             "category_id": 0, "place": "深圳市南山区", "tag": "技术", "total": 35, "applied": 15,
             "isRecruiting": True},
            {"name": "大数据分析社_5", "description": "探讨Hadoop、Spark大数据技术前沿发展与应用的平台，主打数据仓库搭建",
             "category_id": 0, "place": "杭州市余杭区", "tag": "技术", "total": 30, "applied": 12,
             "isRecruiting": True},
            {"name": "网络安全社_6", "description": "学习和实践渗透测试、网络防护技能的社团组织，定期开展CTF竞赛训练",
             "category_id": 0, "place": "成都市武侯区", "tag": "技术", "total": 25, "applied": 10,
             "isRecruiting": True},
            {"name": "嵌入式开发社_7",
             "description": "专注于STM32、Arduino嵌入式开发技术分享和交流的社团，主打物联网项目", "category_id": 0,
             "place": "南京市江宁区", "tag": "技术", "total": 20, "applied": 8, "isRecruiting": True},
            {"name": "区块链技术社_8",
             "description": "探讨以太坊、比特币底层技术前沿发展与应用的平台，开展智能合约开发教学", "category_id": 0,
             "place": "杭州市滨江区", "tag": "技术", "total": 15, "applied": 6, "isRecruiting": False},
            {"name": "云计算社_9", "description": "学习和实践阿里云、腾讯云服务器运维技能的社团组织，主打云原生技术",
             "category_id": 0, "place": "武汉市洪山区", "tag": "技术", "total": 40, "applied": 18,
             "isRecruiting": True},
            {"name": "移动开发社_10", "description": "专注于Android、iOS原生开发技术分享和交流的社团，开展App上架实战",
             "category_id": 0, "place": "西安市雁塔区", "tag": "技术", "total": 30, "applied": 11,
             "isRecruiting": True},
            {"name": "算法竞赛社_11", "description": "探讨ACM、蓝桥杯算法题解前沿发展与应用的平台，每日进行刷题打卡",
             "category_id": 0, "place": "长沙市岳麓区", "tag": "技术", "total": 25, "applied": 9, "isRecruiting": True},
            {"name": "数据库运维社_12", "description": "学习和实践MySQL、Redis数据库优化技能的社团组织，开展性能调优培训",
             "category_id": 0, "place": "郑州市金水区", "tag": "技术", "total": 20, "applied": 7,
             "isRecruiting": False},
            {"name": "游戏开发社_13",
             "description": "专注于Unity、Unreal引擎游戏开发技术分享和交流的社团，主打2D小游戏制作", "category_id": 0,
             "place": "青岛市崂山区", "tag": "技术", "total": 35, "applied": 14, "isRecruiting": True},
            {"name": "DevOps社_14", "description": "探讨CI/CD、Docker容器化技术前沿发展与应用的平台，开展自动化部署教学",
             "category_id": 0, "place": "苏州市工业园区", "tag": "技术", "total": 15, "applied": 5,
             "isRecruiting": True},
            {"name": "UI设计社_15", "description": "学习和实践Figma、PS界面设计技能的社团组织，开展原型设计实战",
             "category_id": 0, "place": "宁波市鄞州区", "tag": "技术", "total": 40, "applied": 17,
             "isRecruiting": True},
            {"name": "音视频开发社_16", "description": "专注于FFmpeg、WebRTC音视频技术分享和交流的社团，开展直播推流教学",
             "category_id": 0, "place": "合肥市包河区", "tag": "技术", "total": 10, "applied": 3,
             "isRecruiting": False},
            {"name": "小程序开发社_17",
             "description": "探讨微信、支付宝小程序开发前沿发展与应用的平台，开展商城小程序制作", "category_id": 0,
             "place": "厦门市思明区", "tag": "技术", "total": 45, "applied": 20, "isRecruiting": True},
            {"name": "开源社区社_18", "description": "学习和实践GitHub开源项目贡献技能的社团组织，定期参与开源项目维护",
             "category_id": 0, "place": "大连市沙河口区", "tag": "技术", "total": 20, "applied": 8,
             "isRecruiting": True},
            {"name": "测试开发社_19",
             "description": "专注于自动化测试、接口测试技术分享和交流的社团，开展Selenium实战教学", "category_id": 0,
             "place": "福州市鼓楼区", "tag": "技术", "total": 15, "applied": 6, "isRecruiting": False},
            {"name": "全栈开发社_20", "description": "探讨前后端一体化开发前沿发展与应用的平台，开展全栈项目实战",
             "category_id": 0, "place": "无锡市梁溪区", "tag": "技术", "total": 50, "applied": 25, "isRecruiting": True}
        ]

        # 艺术类社团（20个）
        art_parties = [
            {"name": "油画创作社_1", "description": "交流油画风景创作经验的社团，每周进行户外写生活动", "category_id": 1,
             "place": "北京市朝阳区", "tag": "艺术", "total": 30, "applied": 12, "isRecruiting": True},
            {"name": "水彩画社_2", "description": "展示和欣赏水彩人物作品的平台，开展零基础水彩入门教学",
             "category_id": 1, "place": "上海市黄浦区", "tag": "艺术", "total": 25, "applied": 10,
             "isRecruiting": True},
            {"name": "钢琴社_3", "description": "学习钢琴古典曲目演奏技巧的兴趣组织，定期举办小型音乐会",
             "category_id": 1, "place": "广州市越秀区", "tag": "艺术", "total": 20, "applied": 8, "isRecruiting": True},
            {"name": "吉他社_4", "description": "交流民谣吉他弹唱创作经验的社团，开展和弦编配教学", "category_id": 1,
             "place": "深圳市福田区", "tag": "艺术", "total": 40, "applied": 18, "isRecruiting": True},
            {"name": "摄影社_5", "description": "展示和欣赏风光摄影作品的平台，开展构图和后期修图培训", "category_id": 1,
             "place": "杭州市西湖区", "tag": "艺术", "total": 35, "applied": 14, "isRecruiting": True},
            {"name": "雕塑社_6", "description": "学习泥塑、木雕创作技巧的兴趣组织，开展校园雕塑创作项目",
             "category_id": 1, "place": "成都市锦江区", "tag": "艺术", "total": 15, "applied": 5,
             "isRecruiting": False},
            {"name": "书法社_7", "description": "交流楷书、行书创作经验的社团，开展书法考级辅导", "category_id": 1,
             "place": "南京市秦淮区", "tag": "艺术", "total": 25, "applied": 9, "isRecruiting": True},
            {"name": "舞蹈社_8", "description": "展示和欣赏民族舞作品的平台，开展零基础舞蹈入门教学", "category_id": 1,
             "place": "武汉市武昌区", "tag": "艺术", "total": 45, "applied": 20, "isRecruiting": True},
            {"name": "声乐社_9", "description": "学习美声、通俗唱法技巧的兴趣组织，定期举办校园歌手选拔赛",
             "category_id": 1, "place": "西安市碑林区", "tag": "艺术", "total": 30, "applied": 11,
             "isRecruiting": True},
            {"name": "戏剧社_10", "description": "交流话剧、小品创作经验的社团，开展剧本编写和舞台表演培训",
             "category_id": 1, "place": "长沙市芙蓉区", "tag": "艺术", "total": 20, "applied": 7, "isRecruiting": True},
            {"name": "国画社_11", "description": "展示和欣赏水墨山水作品的平台，开展写意画入门教学", "category_id": 1,
             "place": "郑州市二七区", "tag": "艺术", "total": 15, "applied": 6, "isRecruiting": False},
            {"name": "古筝社_12", "description": "学习古筝传统曲目演奏技巧的兴趣组织，开展考级曲目辅导",
             "category_id": 1, "place": "青岛市市南区", "tag": "艺术", "total": 10, "applied": 4, "isRecruiting": True},
            {"name": "漫画社_13", "description": "交流日系、国风漫画创作经验的社团，开展分镜设计教学", "category_id": 1,
             "place": "苏州市姑苏区", "tag": "艺术", "total": 35, "applied": 15, "isRecruiting": True},
            {"name": "播音社_14", "description": "展示和欣赏朗诵作品的平台，开展普通话考级和主持技巧培训",
             "category_id": 1, "place": "宁波市海曙区", "tag": "艺术", "total": 25, "applied": 10,
             "isRecruiting": True},
            {"name": "手工社_15", "description": "学习折纸、编织创作技巧的兴趣组织，开展文创产品制作活动",
             "category_id": 1, "place": "厦门市湖里区", "tag": "艺术", "total": 30, "applied": 12,
             "isRecruiting": True},
            {"name": "交响乐社_16", "description": "交流管弦乐演奏经验的社团，开展乐团合奏训练", "category_id": 1,
             "place": "大连市西岗区", "tag": "艺术", "total": 20, "applied": 7, "isRecruiting": False},
            {"name": "服装设计社_17", "description": "展示和欣赏原创服装设计作品的平台，开展制版和缝纫教学",
             "category_id": 1, "place": "福州市台江区", "tag": "艺术", "total": 15, "applied": 5, "isRecruiting": True},
            {"name": "陶艺社_18", "description": "学习陶艺拉坯、上釉技巧的兴趣组织，开展手工陶艺创作活动",
             "category_id": 1, "place": "无锡市滨湖区", "tag": "艺术", "total": 20, "applied": 8, "isRecruiting": True},
            {"name": "微电影社_19", "description": "交流短视频、微电影创作经验的社团，开展剧本拍摄和剪辑培训",
             "category_id": 1, "place": "济南市历下区", "tag": "艺术", "total": 30, "applied": 13,
             "isRecruiting": True},
            {"name": "非遗传承社_20", "description": "展示和欣赏非遗手工艺品的平台，开展剪纸、皮影戏教学",
             "category_id": 1, "place": "合肥市庐阳区", "tag": "艺术", "total": 25, "applied": 9, "isRecruiting": True}
        ]

        # 运动类社团（20个）
        sports_parties = [
            {"name": "篮球社_1", "description": "组织各类校内篮球比赛活动的社团，开展基础运球和投篮训练",
             "category_id": 2, "place": "北京市海淀区", "tag": "运动", "total": 50, "applied": 28,
             "isRecruiting": True},
            {"name": "足球社_2", "description": "倡导健康足球运动生活方式的平台，开展校队选拔和日常训练",
             "category_id": 2, "place": "上海市杨浦区", "tag": "运动", "total": 45, "applied": 22,
             "isRecruiting": True},
            {"name": "羽毛球社_3", "description": "提升羽毛球单打双打技能的兴趣组织，定期举办师生对抗赛",
             "category_id": 2, "place": "广州市天河区", "tag": "运动", "total": 40, "applied": 19,
             "isRecruiting": True},
            {"name": "跑步社_4", "description": "组织各类校园夜跑、马拉松活动的社团，开展体能训练指导", "category_id": 2,
             "place": "深圳市南山区", "tag": "运动", "total": 35, "applied": 15, "isRecruiting": True},
            {"name": "游泳社_5", "description": "倡导健康游泳运动生活方式的平台，开展蛙泳、自由泳入门教学",
             "category_id": 2, "place": "杭州市滨江区", "tag": "运动", "total": 30, "applied": 12,
             "isRecruiting": True},
            {"name": "健身社_6", "description": "提升力量训练、减脂塑形技能的兴趣组织，开展健身房使用教学",
             "category_id": 2, "place": "成都市成华区", "tag": "运动", "total": 25, "applied": 10,
             "isRecruiting": True},
            {"name": "瑜伽社_7", "description": "组织各类瑜伽冥想活动的社团，开展零基础瑜伽入门教学", "category_id": 2,
             "place": "南京市建邺区", "tag": "运动", "total": 20, "applied": 8, "isRecruiting": False},
            {"name": "骑行社_8", "description": "倡导健康骑行运动生活方式的平台，开展周边骑行路线探索活动",
             "category_id": 2, "place": "武汉市汉阳区", "tag": "运动", "total": 15, "applied": 6, "isRecruiting": True},
            {"name": "乒乓球社_9", "description": "提升乒乓球攻防技能的兴趣组织，定期举办校内积分赛", "category_id": 2,
             "place": "西安市未央区", "tag": "运动", "total": 40, "applied": 18, "isRecruiting": True},
            {"name": "网球社_10", "description": "组织各类网球友谊赛活动的社团，开展发球和截击技巧训练",
             "category_id": 2, "place": "长沙市开福区", "tag": "运动", "total": 30, "applied": 11,
             "isRecruiting": True},
            {"name": "排球社_11", "description": "倡导健康排球运动生活方式的平台，开展垫球、扣球基础训练",
             "category_id": 2, "place": "郑州市中原区", "tag": "运动", "total": 25, "applied": 9, "isRecruiting": True},
            {"name": "轮滑社_12", "description": "提升轮滑花式滑行技能的兴趣组织，开展刷街和花式动作教学",
             "category_id": 2, "place": "青岛市黄岛区", "tag": "运动", "total": 20, "applied": 7,
             "isRecruiting": False},
            {"name": "攀岩社_13", "description": "组织各类室内攀岩活动的社团，开展安全防护和攀爬技巧培训",
             "category_id": 2, "place": "苏州市吴中区", "tag": "运动", "total": 15, "applied": 5, "isRecruiting": True},
            {"name": "武术社_14", "description": "倡导健康武术运动生活方式的平台，开展太极拳、散打基础教学",
             "category_id": 2, "place": "宁波市镇海区", "tag": "运动", "total": 20, "applied": 8, "isRecruiting": True},
            {"name": "台球社_15", "description": "提升台球斯诺克技能的兴趣组织，定期举办校内台球赛", "category_id": 2,
             "place": "厦门市集美区", "tag": "运动", "total": 25, "applied": 10, "isRecruiting": True},
            {"name": "跳绳社_16", "description": "组织各类花式跳绳活动的社团，开展速度跳绳和花式跳绳训练",
             "category_id": 2, "place": "大连市甘井子区", "tag": "运动", "total": 30, "applied": 12,
             "isRecruiting": False},
            {"name": "飞盘社_17", "description": "倡导健康飞盘运动生活方式的平台，开展传接盘和团队战术训练",
             "category_id": 2, "place": "福州市仓山区", "tag": "运动", "total": 40, "applied": 17,
             "isRecruiting": True},
            {"name": "击剑社_18", "description": "提升击剑攻防技能的兴趣组织，开展花剑、重剑基础教学", "category_id": 2,
             "place": "无锡市新吴区", "tag": "运动", "total": 15, "applied": 6, "isRecruiting": True},
            {"name": "滑板社_19", "description": "组织各类滑板街式活动的社团，开展ollie、kickflip基础动作教学",
             "category_id": 2, "place": "济南市市中区", "tag": "运动", "total": 20, "applied": 7, "isRecruiting": True},
            {"name": "健走社_20", "description": "倡导健康健走运动生活方式的平台，开展校园周边健走打卡活动",
             "category_id": 2, "place": "合肥市蜀山区", "tag": "运动", "total": 50, "applied": 25, "isRecruiting": True}
        ]

        # 文学类社团（20个）
        literature_parties = [
            {"name": "古典文学社_1", "description": "分享古典文学阅读心得的文学社团，开展唐诗宋词鉴赏活动",
             "category_id": 3, "place": "北京市东城区", "tag": "文学", "total": 30, "applied": 12,
             "isRecruiting": True},
            {"name": "现代小说社_2", "description": "探讨当代小说作品的文学交流平台，开展热门小说读书会",
             "category_id": 3, "place": "上海市静安区", "tag": "文学", "total": 25, "applied": 10,
             "isRecruiting": True},
            {"name": "诗歌社_3", "description": "进行现代诗、格律诗创作实践的文学组织，开展诗歌创作比赛",
             "category_id": 3, "place": "广州市荔湾区", "tag": "文学", "total": 20, "applied": 8, "isRecruiting": True},
            {"name": "散文社_4", "description": "分享散文阅读心得的文学社团，开展名家散文赏析活动", "category_id": 3,
             "place": "深圳市罗湖区", "tag": "文学", "total": 15, "applied": 6, "isRecruiting": True},
            {"name": "哲学社_5", "description": "探讨西方哲学、中国哲学作品的文学交流平台，开展哲学思辨沙龙",
             "category_id": 3, "place": "杭州市拱墅区", "tag": "文学", "total": 10, "applied": 4,
             "isRecruiting": False},
            {"name": "历史社_6", "description": "进行历史典籍研读实践的文学组织，开展朝代历史专题分享会",
             "category_id": 3, "place": "成都市金牛区", "tag": "文学", "total": 25, "applied": 9, "isRecruiting": True},
            {"name": "科幻社_7", "description": "分享科幻小说阅读心得的文学社团，开展科幻创作和影视赏析活动",
             "category_id": 3, "place": "南京市鼓楼区", "tag": "文学", "total": 30, "applied": 11,
             "isRecruiting": True},
            {"name": "传记社_8", "description": "探讨名人传记作品的文学交流平台，开展传记阅读分享会", "category_id": 3,
             "place": "武汉市洪山区", "tag": "文学", "total": 20, "applied": 7, "isRecruiting": True},
            {"name": "剧本创作社_9", "description": "进行剧本写作实践的文学组织，开展微电影剧本创作比赛",
             "category_id": 3, "place": "西安市莲湖区", "tag": "文学", "total": 15, "applied": 5,
             "isRecruiting": False},
            {"name": "儿童文学社_10", "description": "分享儿童文学阅读心得的文学社团，开展绘本阅读和创作活动",
             "category_id": 3, "place": "长沙市天心区", "tag": "文学", "total": 25, "applied": 10,
             "isRecruiting": True},
            {"name": "网络文学社_11", "description": "探讨网络小说作品的文学交流平台，开展网文创作技巧分享会",
             "category_id": 3, "place": "郑州市惠济区", "tag": "文学", "total": 35, "applied": 14,
             "isRecruiting": True},
            {"name": "外国文学社_12", "description": "进行外国名著研读实践的文学组织，开展经典译作赏析活动",
             "category_id": 3, "place": "青岛市城阳区", "tag": "文学", "total": 20, "applied": 8, "isRecruiting": True},
            {"name": "随笔社_13", "description": "分享随笔杂谈阅读心得的文学社团，开展日常随笔创作打卡",
             "category_id": 3, "place": "苏州市相城区", "tag": "文学", "total": 15, "applied": 6,
             "isRecruiting": False},
            {"name": "辞赋社_14", "description": "探讨辞赋骈文作品的文学交流平台，开展古典辞赋创作教学",
             "category_id": 3, "place": "宁波市奉化区", "tag": "文学", "total": 10, "applied": 3, "isRecruiting": True},
            {"name": "书评社_15", "description": "进行书评写作实践的文学组织，开展优秀书评评选活动", "category_id": 3,
             "place": "厦门市同安区", "tag": "文学", "total": 25, "applied": 9, "isRecruiting": True},
            {"name": "民间文学社_16", "description": "分享民间故事阅读心得的文学社团，开展民间传说收集整理活动",
             "category_id": 3, "place": "大连市旅顺口区", "tag": "文学", "total": 20, "applied": 7,
             "isRecruiting": True},
            {"name": "文论社_17", "description": "探讨文学理论作品的文学交流平台，开展文艺评论写作培训",
             "category_id": 3, "place": "福州市晋安区", "tag": "文学", "total": 15, "applied": 5,
             "isRecruiting": False},
            {"name": "书信社_18", "description": "进行书信写作实践的文学组织，开展传统书信文化传承活动",
             "category_id": 3, "place": "无锡市锡山区", "tag": "文学", "total": 20, "applied": 8, "isRecruiting": True},
            {"name": "乡土文学社_19", "description": "分享乡土文学阅读心得的文学社团，开展乡村题材创作采风活动",
             "category_id": 3, "place": "济南市槐荫区", "tag": "文学", "total": 25, "applied": 10,
             "isRecruiting": True},
            {"name": "文艺评论社_20", "description": "探讨文艺作品评论的文学交流平台，开展影评、书评创作比赛",
             "category_id": 3, "place": "合肥市瑶海区", "tag": "文学", "total": 30, "applied": 12, "isRecruiting": True}
        ]

        # 合并所有社团数据并插入数据库
        all_parties = tech_parties + art_parties + sports_parties + literature_parties
        if not Party.query.first():
            for party_data in all_parties:
                # 固定时间格式，避免解析错误
                start_time = "2025-09-01 14:00:00"
                end_time = "2026-06-30 18:00:00"

                party = Party(
                    name=party_data["name"],
                    description=party_data["description"],
                    category_id=party_data["category_id"],
                    image_url="",
                    organizer_id=1,
                    startTime=start_time,
                    endTime=end_time,
                    isRecruiting=party_data["isRecruiting"],
                    place=party_data["place"],
                    tag=party_data["tag"],
                    total=party_data["total"],
                    applied=party_data["applied"]
                )
                db.session.add(party)
            db.session.commit()

        # -------------------------- 手动编写的活动数据（15个） --------------------------
        activities = [
            {"name": "Python爬虫实战训练营",
             "description": "为期3天的Python爬虫实战培训，从基础请求到反爬突破，完成电商数据爬取项目", "party_id": 1},
            {"name": "Java SpringBoot项目实战",
             "description": "一周时间从零搭建企业级后台管理系统，掌握接口开发、权限控制等核心技能", "party_id": 2},
            {"name": "前端组件化开发分享会", "description": "邀请大厂前端工程师分享Vue3组件化开发最佳实践，现场答疑解惑",
             "party_id": 3},
            {"name": "油画户外写生活动", "description": "周末前往郊野公园进行油画写生，专业老师现场指导构图和色彩运用",
             "party_id": 21},
            {"name": "吉他弹唱大赛", "description": "校园吉他弹唱比赛，分为初赛、复赛、决赛，设置一、二、三等奖及优秀奖",
             "party_id": 24},
            {"name": "篮球迎新杯比赛", "description": "面向新生的篮球联赛，以班级为单位参赛，提升团队协作能力",
             "party_id": 41},
            {"name": "羽毛球师生对抗赛", "description": "学生代表队与教师代表队进行羽毛球混合团体赛，增进师生交流",
             "party_id": 43},
            {"name": "古典诗词朗诵会", "description": "以中秋为主题的古典诗词朗诵活动，邀请专业播音老师进行点评",
             "party_id": 61},
            {"name": "人工智能算法分享沙龙", "description": "聚焦机器学习经典算法，由研究生学长分享论文解读和代码实现",
             "party_id": 4},
            {"name": "摄影作品展览", "description": "为期一周的校园摄影作品展，涵盖风光、人像、纪实等多个类别",
             "party_id": 25},
            {"name": "健身减脂训练营", "description": "为期21天的线上+线下减脂训练营，制定科学饮食和训练计划",
             "party_id": 46},
            {"name": "现代诗创作工坊", "description": "半天沉浸式诗歌创作工作坊，从灵感捕捉到作品打磨，完成原创诗歌",
             "party_id": 63},
            {"name": "网络安全CTF竞赛", "description": "校内CTF网络安全竞赛，涵盖密码学、逆向、Web安全等多个方向",
             "party_id": 6},
            {"name": "舞蹈专场演出", "description": "年度舞蹈专场演出，展示民族舞、现代舞等多个舞种的原创作品",
             "party_id": 28},
            {"name": "跑步打卡挑战赛", "description": "为期一个月的校园跑步打卡活动，累计里程达标可获得定制奖牌",
             "party_id": 44},
            # 新增技术类活动（1-20号社团补充）
            {"name": "汉服设计与制作", "description": "学习汉服形制，手工缝制一件交领襦裙基础款", "party_id": 37},
            {"name": "陶艺拉坯基础", "description": "掌握中心定位与拉高技巧，制作简单的杯子与碗", "party_id": 38},
            {"name": "短视频剪辑实战", "description": "使用Pr剪辑vlog，学习转场特效与背景音乐搭配", "party_id": 39},
            {"name": "剪纸窗花制作", "description": "学习传统剪纸纹样，制作春节主题窗花作品", "party_id": 40},
            # 运动类活动（41-60号社团补充）
            {"name": "足球战术训练", "description": "讲解4-3-3阵型攻防策略，进行边路传中与禁区包抄练习", "party_id": 42},
            {"name": "羽毛球双打配合", "description": "练习轮转站位与网前封网，提升双打攻防转换速度", "party_id": 43},
            {"name": "半程马拉松备战", "description": "每周3次训练计划，包括间歇跑与长距离慢跑，提升耐力",
             "party_id": 44},
            {"name": "自由泳换气技巧", "description": "纠正身体滚动与呼吸配合问题，提高划水效率", "party_id": 45},
            {"name": "力量训练计划制定", "description": "针对胸、背、腿肌群，设计分化训练方案与饮食建议", "party_id": 46},
            {"name": "瑜伽冥想引导", "description": "通过呼吸控制与体式保持，达到身心放松与压力缓解", "party_id": 47},
            {"name": "公路骑行安全知识", "description": "讲解头盔佩戴、车辆检查与交通规则，组织短途骑行", "party_id": 48},
            {"name": "乒乓球正手弧圈球", "description": "学习摩擦技巧与身体协调，提高击球旋转与力量", "party_id": 49},
            {"name": "网球发球强化", "description": "练习平击发球与上旋发球，提升一发成功率", "party_id": 50},
            {"name": "排球垫球标准动作", "description": "纠正手臂姿势与发力方式，提高垫球准确性", "party_id": 51},
            {"name": "轮滑刹车技巧", "description": "学习T刹、双刹等基础刹车动作，掌握重心控制方法", "party_id": 52},
            {"name": "攀岩保护技术", "description": "学习顶绳保护系统操作，确保攀爬安全与应急处理", "party_id": 53},
            {"name": "太极拳简化24式", "description": "分段教学太极拳基本动作，理解以柔克刚的原理", "party_id": 54},
            {"name": "斯诺克走位练习", "description": "学习高低杆与偏杆技巧，提升母球控制能力", "party_id": 55},
            {"name": "双人跳绳配合", "description": "练习同步跳与花样跳法，提高节奏感与团队协作", "party_id": 56},
            {"name": "飞盘传接进阶", "description": "学习反手长传与正手短传，模拟比赛中的战术配合", "party_id": 57},
            {"name": "击剑进攻姿势", "description": "练习实战姿势与弓步刺，掌握距离感与时机判断", "party_id": 58},
            {"name": "滑板Ollie进阶", "description": "学习豚跳高度控制与带板技巧，为复杂动作打基础", "party_id": 59},
            {"name": "健走姿势矫正", "description": "纠正含胸驼背等问题，学习科学健走方法与装备选择", "party_id": 60},
            # 文学类活动（61-80号社团补充）
            {"name": "《红楼梦》人物分析", "description": "探讨林黛玉与薛宝钗的性格差异及其悲剧根源", "party_id": 61},
            {"name": "余华小说读书会", "description": "解读《活着》中的苦难叙事与生命意义", "party_id": 62},
            {"name": "格律诗平仄入门", "description": "学习五言绝句的平仄规则，尝试创作简单诗作", "party_id": 63},
            {"name": "朱自清散文赏析", "description": "分析《荷塘月色》的语言美与情感表达技巧", "party_id": 64},
            {"name": "存在主义哲学导论", "description": "讲解萨特《存在与虚无》中的自由选择理论", "party_id": 65},
            {"name": "三国历史专题", "description": "还原赤壁之战真实历史，对比《三国演义》艺术加工", "party_id": 66},
            {"name": "科幻电影与文学", "description": "分析《三体》与《银翼杀手》中的科技伦理思考", "party_id": 67},
            {"name": "爱因斯坦传记分享", "description": "探讨相对论提出的历史背景与科学家精神", "party_id": 68},
            {"name": "校园微电影剧本创作", "description": "围绕青春主题，完成30分钟微电影剧本框架", "party_id": 69},
            {"name": "安徒生童话解读", "description": "从成人视角重新审视童话中的社会批判意义", "party_id": 70},
            {"name": "网络小说IP改编", "description": "分析热门网文的影视改编技巧与市场定位", "party_id": 71},
            {"name": "《百年孤独》魔幻现实主义", "description": "解读马尔克斯笔下的循环时间与家族命运", "party_id": 72},
            {"name": "旅行随笔写作", "description": "学习用文字记录旅途见闻，提升细节描写能力", "party_id": 73},
            {"name": "汉赋与楚辞比较", "description": "分析《离骚》与《子虚赋》的文体差异与抒情方式", "party_id": 74},
            {"name": "书评写作方法论", "description": "学习如何客观评价书籍，撰写有深度的书评", "party_id": 75},
            {"name": "地方民间故事收集", "description": "走访社区老人，记录整理本地传统民间传说", "party_id": 76},
            {"name": "文学批评理论基础", "description": "介绍结构主义与后现代主义文学批评方法", "party_id": 77},
            {"name": "传统书信写作", "description": "学习书信格式与礼仪，给未来的自己写一封信", "party_id": 78},
            {"name": "乡村题材小说创作", "description": "以乡村变迁为主题，完成短篇故事创作", "party_id": 79},
            {"name": "《流浪地球》影评写作", "description": "从科幻设定与人文关怀角度撰写影评", "party_id": 80},
            # 额外补充活动（确保总数100个）
            {"name": "数据可视化Tableau实战", "description": "使用Tableau制作销售数据仪表盘，学习图表选择与交互设计",
             "party_id": 5},
            {"name": "民族舞服饰文化", "description": "介绍蒙古舞、傣族舞的服饰特点与文化寓意", "party_id": 28},
            {"name": "篮球战术板使用", "description": "学习画战术图，理解挡拆、掩护等基础配合", "party_id": 41},
            {"name": "鲁迅杂文赏析", "description": "分析《野草》中的象征手法与批判精神", "party_id": 62},
            {"name": "无人机摄影技巧", "description": "学习航拍构图与参数设置，拍摄校园全景视频", "party_id": 25},
            {"name": "马拉松补给策略", "description": "讲解不同赛程的能量补给时间与食物选择", "party_id": 44},
            {"name": "Python数据分析库Pandas", "description": "学习数据清洗、分组与聚合，完成销售数据分析报告",
             "party_id": 1},
            {"name": "水彩人物肖像", "description": "学习皮肤色调调配与五官刻画，完成一幅肖像画", "party_id": 22},
            {"name": "足球门将训练", "description": "练习扑救与手型控制，提高球门防守能力", "party_id": 42},
            {"name": "现代诗朗诵技巧", "description": "学习重音与停顿处理，提升诗歌表达感染力", "party_id": 63},
            {"name": "网络安全密码学基础", "description": "讲解对称加密与非对称加密原理，实现简单加解密", "party_id": 6},
            {"name": "陶艺釉料调配", "description": "学习基础釉料配方，尝试调配出不同颜色效果", "party_id": 38},
            {"name": "羽毛球步法训练", "description": "练习并步、交叉步等移动方式，提高场上覆盖范围", "party_id": 43},
            {"name": "《西游记》宗教元素分析", "description": "探讨佛教与道教思想在小说中的体现", "party_id": 61},
            {"name": "Java多线程编程", "description": "学习线程池与锁机制，解决并发编程中的安全问题", "party_id": 2},
            {"name": "古典舞身韵训练", "description": "练习提、沉、冲、靠等基本元素，提升舞姿表现力", "party_id": 28},
            {"name": "乒乓球反手拨球", "description": "纠正手腕动作，提高反手快速衔接能力", "party_id": 49},
            {"name": "科幻短篇创作", "description": "围绕人工智能主题，完成1000字科幻短篇故事", "party_id": 67},
            {"name": "前端性能优化", "description": "学习代码分割与懒加载技术，提升页面加载速度", "party_id": 3},
            {"name": "户外露营装备选择", "description": "讲解帐篷、睡袋等装备的选购要点与使用技巧", "party_id": 48}
        ]

        # 插入活动数据
        if not Activity.query.first():
            # 兜底：确保社团ID存在
            party_ids = [p.id for p in Party.query.all()]
            if not party_ids:
                temp_party = Party(
                    name="临时社团",
                    description="兜底用临时社团",
                    category_id=0,
                    organizer_id=1,
                    startTime="2025-09-01 14:00:00",
                    endTime="2026-06-30 18:00:00",
                    isRecruiting=True,
                    place="北京市",
                    tag="临时",
                    total=10,
                    applied=0
                )
                db.session.add(temp_party)
                db.session.commit()
                party_ids = [temp_party.id]

            for act_data in activities:
                # 校验party_id是否有效，无效则随机选一个
                act_party_id = act_data["party_id"] if act_data["party_id"] in party_ids else party_ids[0]

                # 固定活动时间
                start_time = "2025-10-15 14:00:00"
                end_time = "2025-10-15 18:00:00"

                activity = Activity(
                    name=act_data["name"],
                    description=act_data["description"],
                    party_id=act_party_id,
                    image_url="",
                    start_time=start_time,
                    end_time=end_time
                )
                db.session.add(activity)
            db.session.commit()

        # 添加测试账号
        if not User.query.filter_by(username="test").first():
            test_user = User(
                username="test",
                nickname="测试用户",
                avatar="",
                role="user"
            )
            test_user.set_password("123456")
            db.session.add(test_user)
            db.session.commit()

        if not User.query.filter_by(username="admin").first():
            admin_user = User(
                username="admin",
                nickname="管理员",
                avatar="",
                role="admin"
            )
            admin_user.set_password("admin")
            db.session.add(admin_user)
            db.session.commit()

    # ---------------- 新增：向量数据库接口 ----------------
    @app.route('/vectors', methods=['POST'])
    def add_vector():
        """插入向量（关联社团/活动ID）"""
        data = request.get_json() or {}
        if "vector" not in data or "entity_id" not in data:
            return bad("缺少vector或entity_id参数")
        # 验证向量格式（示例：128维列表）
        if not isinstance(data["vector"], list) or len(data["vector"]) != 128:
            return bad("vector必须是128维列表")
        vector_id = vector_db.insert_vector(data["vector"], data["entity_id"])
        return created({"vector_id": vector_id}, "向量插入成功")

    @app.route('/vectors/textsearch', methods=['GET'])
    def search_vectors_text():
        """
        相似向量查询（GET 版）——返回格式同 /parties/search
        """
        keyword = request.args.get('keyword', '').strip()
        vec_str = request.args.get('vector', '').strip()
        top_k = min(int(request.args.get('top_k', 5)), 50)

        # 1. 生成/解析向量 - 使用千问模型
        try:
            if keyword:
                # 使用千问模型生成向量，替换原TEXT_MODEL
                vector = qwen_vector(keyword)
            elif vec_str:
                vector = [float(x) for x in vec_str.split(',')]
                if len(vector) != 128:
                    raise ValueError("向量维度必须为128")
            else:
                return bad('缺少 text 或 vector 参数')
        except Exception as e:
            return bad(f'向量生成失败：{str(e)}')

        # 2. 向量检索 → 拿到相似实体 ID 列表
        try:
            similar = vector_db.search_similar(vector, top_k)  # [{entity_id, distance}, ...]
        except Exception as e:
            return bad(f'向量检索失败：{str(e)}')

        if not similar:
            return ok([])

        # 3. 一次性把对应活动详情查出来，并按相似度顺序返回
        ids_ordered = [item['entity_id'] for item in similar]
        activities = (
            Activity.query
            .filter(Activity.id.in_(ids_ordered))
            .all()
        )
        # 保持相似度顺序
        act_map = {a.id: a for a in activities}
        result = [act_map[id].to_dict() for id in ids_ordered if id in act_map]

        return ok(result, '相似向量查询成功')

    @app.route('/parties/text-search', methods=['GET'])
    def text_search_parties():
        """通过文本内容搜索相似社团（使用千问模型）"""
        keyword = request.args.get('keyword', '').strip()
        top_k = min(int(request.args.get('top_k', 5)), 50)

        if not keyword:
            return bad('缺少 keyword 参数')

        # 使用千问模型生成查询向量
        try:
            vector = qwen_vector(keyword)
        except Exception as e:
            return bad(f'向量生成失败：{str(e)}')

        # 搜索相似向量
        similar_vectors = vector_db.search_similar(vector, top_k)

        # 提取实体ID并查询对应社团
        entity_ids = [item['entity_id'] for item in similar_vectors]
        parties = Party.query.filter(Party.id.in_(entity_ids)).all()

        # 保持与搜索结果相同的排序
        party_dict = {p.id: p.to_dict() for p in parties}
        result = [party_dict[entity_id] for entity_id in entity_ids if entity_id in party_dict]

        return ok(result, "社团文本搜索成功")


    @app.route('/vectors/search', methods=['POST'])
    def search_vectors():
        """查询相似向量"""
        data = request.get_json() or {}
        if "vector" not in data:
            return bad("缺少vector参数")
        top_k = data.get("top_k", 5)
        similar = vector_db.search_similar(data["vector"], top_k)
        return ok(similar, "相似向量查询成功")

    # 在app.py的向量数据库接口区域新增（例如放在/search_vectors接口下方）
    @app.route('/text-to-vector', methods=['POST'])
    def text_to_vector():
        """将输入文本转换为128维向量"""
        data = request.get_json() or {}
        text = data.get('text', '').strip()  # 获取前端传入的文本
        if not text:
            return bad("请输入文本内容")

        try:
            # 使用与创建社团时相同的模型生成向量

            # 生成384维向量后截断为128维（与向量数据库维度一致）
            vector = qwen_vector(text).tolist()[:128]
            return ok({"vector": vector}, "文本转向量成功")
        except Exception as e:
            return bad(f"向量生成失败：{str(e)}")

    @app.route('/vectors/<int:entity_id>', methods=['DELETE'])
    def delete_vector(entity_id):
        """删除指定实体ID的向量"""
        vector_db.delete_vector(entity_id)
        return ok({"entity_id": entity_id}, "向量删除成功")

    # 2. 新增社团向量语义查询接口
    @app.route('/parties/semantic-search', methods=['POST'])
    def semantic_search_parties():
        """通过向量语义查询相似社团"""
        data = request.get_json() or {}
        if "vector" not in data:
            return bad("缺少vector参数")

        # 搜索相似向量
        top_k = data.get("top_k", 5)
        similar_vectors = vector_db.search_similar(data["vector"], top_k)

        # 提取实体ID并查询对应社团
        entity_ids = [item['entity_id'] for item in similar_vectors]
        parties = Party.query.filter(Party.id.in_(entity_ids)).all()

        # 保持与搜索结果相同的排序
        party_dict = {p.id: p.to_dict() for p in parties}
        result = [party_dict[entity_id] for entity_id in entity_ids if entity_id in party_dict]

        return ok(result, "社团语义搜索成功")

    # 3. 确保删除社团时同步删除向量
    @app.route('/parties/<int:id>', methods=['DELETE'])
    def delete_party(id):
        party = Party.query.get_or_404(id)
        # 新增：删除关联的向量
        vector_db.delete_vector(id)
        db.session.delete(party)
        db.session.commit()
        return ok({'id': id}, '社团删除成功')

    @app.route('/login', methods=['POST'])
    def login():
        data = request.get_json() or {}
        username = data.get('username')
        password = data.get('password')
        if not username or not password:
            return jsonify({
                "data": {"success": False, "user": None, "message": "缺用户名或密码"},
                "code": 400,
                "message": "缺用户名或密码"
            }), 400

        user = User.query.filter_by(username=username).first()
        if user and user.check_password(password):
            return jsonify({
                "data": {"success": True, "user": user.to_dict(), "message": ""},
                "code": 200,
                "message": ""
            })
        return jsonify({
            "data": {"success": False, "user": None, "message": "用户名或密码错误"},
            "code": 401,
            "message": "用户名或密码错误"
        }), 401


    #社团
    @app.route('/parties', methods=['GET'])
    def get_parties():
        parties = [p.to_dict() for p in Party.query.all()]
        return ok(parties)

    @app.route('/parties/<int:id>', methods=['GET'])
    def get_party_by_id(id):
        party = Party.query.get_or_404(id)
        return ok(party.to_dict())

    @app.route('/parties/search', methods=['GET'])
    def search_parties():
        kw = request.args.get('keyword', '')
        lst = [p.to_dict() for p in Party.query.filter(
            Party.name.contains(kw) | Party.description.contains(kw)).all()]
        return ok(lst)

    @app.route('/parties/category/<int:category_id>', methods=['GET'])
    def search_parties_by_category(category_id):
        kw = request.args.get('keyword', '')
        lst = [p.to_dict() for p in Party.query.filter(
            Party.category_id == category_id,
            Party.name.contains(kw) | Party.description.contains(kw)).all()]
        return ok(lst)

    @app.route('/parties', methods=['POST'])
    def create_party():
        data = request.get_json() or {}
        # 1. 创建社团
        party = Party(
            name=data['name'],
            description=data['description'],
            category_id=data.get('category_id', 0),
            image_url=data.get('image_url', ''),
            organizer_id=data.get('organizer_id', 0),
            startTime=data.get('startTime', ''),
            endTime=data.get('endTime', ''),
            isRecruiting=data.get('isRecruiting', True),
            place=data.get('place', ''),
            tag=data.get('tag', ''),
            total=data.get('total', 0),)
        db.session.add(party)
        db.session.commit()  # 先提交获取party.id

        # 2. 文本转向量（这里用示例模型，实际需替换为真实Embedding模型）
        # 示例：用简单规则生成128维向量（仅测试用）
        def text_to_vector(text: str) -> List[float]:
            import hashlib
            # 实际应使用：from sentence_transformers import SentenceTransformer

            return qwen_vector(text).tolist()[:128]  # 截断或降维到128维
            # 测试用：基于哈希生成伪向量
            # hash_val = hashlib.md5(text.encode()).digest()
            # return [float(b) / 255.0 for b in hash_val] * 8  # 16字节哈希 *8 = 128维

        vector = text_to_vector(data['description'] + data['name'])  # 结合名称和描述
        vector_db.insert_vector(vector, party.id)  # 插入向量库

        return created({'id': party.id}, '创建社团成功')

    @app.route('/parties/<int:id>', methods=['PUT'])
    def update_party(id):
        party = Party.query.get_or_404(id)
        data = request.get_json() or {}
        party.name = data.get('name', party.name)
        party.description = data.get('description', party.description)
        party.category_id = data.get('category_id', party.category_id)
        party.image_url = data.get('image_url', party.image_url)
        party.organizer_id = data.get('organizer_id', party.organizer_id)
        db.session.commit()
        return ok({'id': party.id}, '社团更新成功')

    # @app.route('/parties/<int:id>', methods=['DELETE'])
    # def delete_party(id):
    #     party = Party.query.get_or_404(id)
    #     db.session.delete(party)
    #     db.session.commit()
    #     return ok({'id': id}, '社团删除成功')

    #活动
    @app.route('/activities', methods=['GET'])
    def get_activities():
        lst = [a.to_dict() for a in Activity.query.all()]
        return ok(lst)

    @app.route('/activities/<int:id>', methods=['GET'])
    def get_activity_by_id(id):
        activity = Activity.query.get_or_404(id)
        return ok(activity.to_dict())

    @app.route('/activities/party/<int:party_id>', methods=['GET'])
    def get_activities_by_party_id(party_id):
        lst = [a.to_dict() for a in Activity.query.filter_by(party_id=party_id).all()]
        return ok(lst)

    @app.route('/activities/search', methods=['GET'])
    def search_activities():
        kw = request.args.get('keyword', '')
        lst = [a.to_dict() for a in Activity.query.filter(
            Activity.name.contains(kw) | Activity.description.contains(kw)).all()]
        return ok(lst)
    #用户
    @app.route('/users/<string:username>', methods=['GET'])
    def get_user_by_username(username):
        user = User.query.filter_by(username=username).first()
        return ok(user.to_dict()) if user else not_found('用户不存在')

    @app.route('/users', methods=['POST'])
    def create_user():
        data = request.get_json() or {}
        if not data.get('username') or not data.get('password'):
            return bad('缺少用户名或密码')
        if User.query.filter_by(username=data['username']).first():
            return jsonify({'data': None, 'code': 409, 'message': '用户名已存在'}), 409
        user = User(
            username=data['username'],
            nickname=data.get('nickname', data['username']),
            avatar=data.get('avatar', ''),
            role=data.get('role', 'user'))
        user.set_password(data['password'])
        db.session.add(user)
        db.session.commit()
        return created({'id': user.id}, '用户创建成功')

    @app.route('/users/<string:username>', methods=['PUT'])
    def update_user(username):
        user = User.query.filter_by(username=username).first_or_404()
        data = request.get_json() or {}
        user.nickname = data.get('nickname', user.nickname)
        user.avatar = data.get('avatar', user.avatar)
        db.session.commit()
        return ok({'id': user.id}, '用户信息更新成功')
    #活动收藏报名
    @app.route('/activity-collections', methods=['POST'])
    def add_activity_collection():
        data = request.get_json() or {}
        ac = ActivityCollection(activity_id=data['activityId'], user_id=data['userId'])
        db.session.add(ac)
        db.session.commit()
        return created({'id': ac.id}, '活动收藏成功')

    @app.route('/activity-collections', methods=['DELETE'])
    def remove_activity_collection():
        data = request.get_json() or {}
        ac = ActivityCollection.query.filter_by(activity_id=data['activityId'], user_id=data['userId']).first()
        if ac:
            db.session.delete(ac)
            db.session.commit()
            return ok({'id': ac.id}, '取消活动收藏成功')
        return bad('未找到活动收藏记录')

    @app.route('/activity-applications', methods=['POST'])
    def add_activity_application():
        data = request.get_json() or {}
        aa = ActivityApplication(activity_id=data['activityId'], user_id=data['userId'])
        db.session.add(aa)
        db.session.commit()
        return created({'id': aa.id}, '活动报名成功')

    @app.route('/activity-applications', methods=['DELETE'])
    def remove_activity_application():
        data = request.get_json() or {}
        aa = ActivityApplication.query.filter_by(activity_id=data['activityId'], user_id=data['userId']).first()
        if aa:
            db.session.delete(aa)
            db.session.commit()
            return ok({'id': aa.id}, '取消活动报名成功')
        return bad('未找到活动报名记录')
    #社团收藏报名
    @app.route('/collections', methods=['POST'])
    def add_collection():
        data = request.get_json() or {}
        if 'partyId' not in data or 'userId' not in data:
            return bad('缺少 partyId 或 userId')
        # 幂等：先查是否已收藏
        exist = Collection.query.filter_by(
            party_id=data['partyId'],
            user_id=data['userId']
        ).first()
        if exist:
            return ok({'id': exist.id}, '已收藏，无需重复添加')

        col = Collection(party_id=data['partyId'], user_id=data['userId'])
        db.session.add(col)
        db.session.commit()
        return created({'id': col.id}, '社团收藏成功')

    @app.route('/collections', methods=['DELETE'])
    def remove_collection():
        data = request.get_json() or {}
        col = Collection.query.filter_by(
            party_id=data['partyId'],
            user_id=data['userId']
        ).first()
        if not col:
            return bad('未找到收藏记录')
        db.session.delete(col)
        db.session.commit()
        return ok({'id': col.id}, '取消社团收藏成功')

    # ---------------- 社团报名 ----------------
    @app.route('/applications', methods=['POST'])
    def add_application():
        data = request.get_json() or {}
        if 'partyId' not in data or 'userId' not in data:
            return bad('缺少 partyId 或 userId')
        # 幂等：防止重复报名
        exist = Application.query.filter_by(
            party_id=data['partyId'],
            user_id=data['userId']
        ).first()
        if exist:
            return ok({'id': exist.id}, '已报名，无需重复添加')

        app = Application(party_id=data['partyId'], user_id=data['userId'])
        db.session.add(app)
        db.session.commit()
        return created({'id': app.id}, '社团报名成功')

    @app.route('/applications', methods=['DELETE'])
    def remove_application():
        data = request.get_json() or {}
        app = Application.query.filter_by(
            party_id=data['partyId'],
            user_id=data['userId']
        ).first()
        if not app:
            return bad('未找到报名记录')
        db.session.delete(app)
        db.session.commit()
        return ok({'id': app.id}, '取消社团报名成功')
    # 用户活动收藏/报名列表
    @app.route('/users/<int:user_id>/activity-collections', methods=['GET'])
    def get_user_activity_collections(user_id):
        ids = [c.activity_id for c in ActivityCollection.query.filter_by(user_id=user_id).all()]
        return ok(ids)

    @app.route('/users/<int:user_id>/activity-applications', methods=['GET'])
    def get_user_activity_applications(user_id):
        ids = [a.activity_id for a in ActivityApplication.query.filter_by(user_id=user_id).all()]
        return ok(ids)

    # 用户社团收藏/报名列表
    @app.route('/users/<int:user_id>/collections', methods=['GET'])
    def get_user_collections(user_id):
        ids = [c.party_id for c in Collection.query.filter_by(user_id=user_id).all()]
        return ok(ids)

    @app.route('/users/<int:user_id>/applications', methods=['GET'])
    def get_user_applications(user_id):
        ids = [a.party_id for a in Application.query.filter_by(user_id=user_id).all()]
        return ok(ids)
    return app


if __name__ == '__main__':
    app = create_app()


    app.run(host='0.0.0.0', port=8081, debug=True)