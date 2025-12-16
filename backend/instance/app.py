from flask import Flask, jsonify, request
from flask_cors import CORS
from models import db, Party, Activity, User, Collection, Application, ActivityCollection, ActivityApplication
from config import Config
from typing import List
from vector_db import SimpleVectorDB
from sentence_transformers import SentenceTransformer
import json

def ok(data='', msg=''):
    return jsonify({'data': data, 'code': 200, 'message': msg})

def created(data='', msg=''):
    return jsonify({'data': data, 'code': 201, 'message': msg})

def bad(msg='参数错误'):
    return jsonify({'data': None, 'code': 400, 'message': msg}), 400

def not_found(msg='资源不存在'):
    return jsonify({'data': None, 'code': 404, 'message': msg}), 404
    # 初始化向量数据库连接

def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)


    # 解决跨域问题
    CORS(app)
    vector_db = SimpleVectorDB()
    # 初始化数据库
    db.init_app(app)

    with app.app_context():
        db.create_all()

        # 在create_app()的with app.app_context():代码块中，添加：
        # 初始化测试社团的向量
        if len(vector_db.vectors) == 0:  # 仅首次运行时初始化
            # 简单生成测试向量（实际应使用真实模型转换）
            def dummy_vector(text: str) -> List[float]:
                import random
                random.seed(hash(text) % 1000)  # 固定种子，确保结果一致
                return [random.random() for _ in range(128)]

            # 为每个测试社团生成向量
            for party in Party.query.all():
                vec = dummy_vector(party.name + party.description)
                vector_db.insert_vector(vec, party.id)

        # 添加测试数据
        # 在原有sample_party之后添加
        if not Party.query.first():
            # 原技术交流社保留
            sample_party = Party(
                name="技术交流社",
                description="一个专注于技术分享和交流的社团",
                category_id=0,
                image_url="",
                organizer_id=1,
                startTime="2025-12-20 14:00:00",
                endTime="2025-12-20 16:00:00",
                isRecruiting=True,
                place="中国",
                tag="技术",
                total=10,
                applied=1
            )
            db.session.add(sample_party)

            # 新增社团1
            art_club = Party(
                name="艺术爱好者协会",
                description="绘画、音乐、摄影等艺术形式的交流平台",
                category_id=1,
                image_url="",
                organizer_id=1,
                startTime="2025-12-15 10:00:00",
                endTime="2025-12-15 18:00:00",
                isRecruiting=True,
                place="中国",
                tag="艺术",
                total=20,
                applied=5
            )
            db.session.add(art_club)

            # 新增社团2
            sports_club = Party(
                name="运动健身社",
                description="组织各类体育活动，倡导健康生活方式",
                category_id=2,
                image_url="",
                organizer_id=1,
                startTime="2025-12-10 08:00:00",
                endTime="2025-12-10 20:00:00",
                isRecruiting=True,
                place="中国",
                tag="运动",
                total=30,
                applied=12
            )
            db.session.add(sports_club)

            # 新增社团3
            reading_club = Party(
                name="读书会",
                description="分享阅读心得，探讨文学作品的深度内涵",
                category_id=3,
                image_url="",
                organizer_id=1,
                startTime="2025-12-05 15:00:00",
                endTime="2025-12-05 17:00:00",
                isRecruiting=True,
                place="中国",
                tag="文学",
                total=15,
                applied=8
            )
            db.session.add(reading_club)

            db.session.commit()

        if not Activity.query.first():
            sample_activity = Activity(
                name="HarmonyOS开发入门",
                description="学习如何开发HarmonyOS应用",
                party_id=1,
                image_url="",
                start_time="2025-12-20 14:00:00",
                end_time="2025-12-20 16:00:00"
            )
            db.session.add(sample_activity)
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

        # 确保管理员账户存在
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

    # 初始化向量数据库连接
    vector_db = SimpleVectorDB()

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
            model = SentenceTransformer('all-MiniLM-L6-v2')
            # 生成384维向量后截断为128维（与向量数据库维度一致）
            vector = model.encode(text).tolist()[:128]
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
        return ok({'id': id}, '社团及关联向量删除成功')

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
            organizer_id=data.get('organizer_id', 0))
        db.session.add(party)
        db.session.commit()  # 先提交获取party.id

        # 2. 文本转向量（这里用示例模型，实际需替换为真实Embedding模型）
        # 示例：用简单规则生成128维向量（仅测试用）
        def text_to_vector(text: str) -> List[float]:
            import hashlib
            # 实际应使用：from sentence_transformers import SentenceTransformer
            model = SentenceTransformer('all-MiniLM-L6-v2')  # 生成384维向量，需调整为128维
            return model.encode(text).tolist()[:128]  # 截断或降维到128维
            # 测试用：基于哈希生成伪向量
            # hash_val = hashlib.md5(text.encode()).digest()
            # return [float(b) / 255.0 for b in hash_val] * 8  # 16字节哈希 *8 = 128维

        vector = text_to_vector(data['description'] + data['name'])  # 结合名称和描述
        vector_db.insert_vector(vector, party.id)  # 插入向量库

        return created({'id': party.id}, '社团创建成功，向量已同步')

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