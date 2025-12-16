from flask_sqlalchemy import SQLAlchemy
from werkzeug.security import generate_password_hash, check_password_hash

db = SQLAlchemy()


class Party(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    description = db.Column(db.Text, nullable=False)
    category_id = db.Column(db.Integer, nullable=False, default=0)
    image_url = db.Column(db.String(255), nullable=False, default='')
    organizer_id = db.Column(db.Integer, nullable=False, default=0)
    startTime=db.Column(db.String(50), nullable=False, default='')
    endTime=db.Column(db.String(50), nullable=False, default='')
    isRecruiting=db.Column(db.Boolean, nullable=False, default=True)
    place=db.Column(db.String(100), nullable=False, default='')
    tag=db.Column(db.String(100), nullable=False, default='')
    total=db.Column(db.Integer, nullable=False, default=0)
    applied=db.Column(db.Integer, nullable=False, default=0)
    def to_dict(self):
        return {
            'id': self.id,
            'name': self.name,
            'description': self.description,
            'categoryId': self.category_id,
            'imageUrl': self.image_url,
            'organizerId': self.organizer_id,
            'startTime': self.startTime,
            'endTime': self.endTime,
            'isRecruiting': self.isRecruiting,
            'place': self.place,
            'tag': self.tag,
            'total':self.total,
            'applied': self.applied,
        }


class Activity(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    description = db.Column(db.Text, nullable=False)
    party_id = db.Column(db.Integer, nullable=False)
    image_url = db.Column(db.String(255), nullable=False, default='')
    start_time = db.Column(db.String(50), nullable=False)
    end_time = db.Column(db.String(50), nullable=False)
    total = db.Column(db.Integer, nullable=False, default=0)
    applied = db.Column(db.Integer, nullable=False, default=0)
    def to_dict(self):
        return {
            'id': self.id,
            'name': self.name,
            'description': self.description,
            'partyId': self.party_id,
            'imageUrl': self.image_url,
            'startTime': self.start_time,
            'endTime': self.end_time,
            'total': self.total,
            'applied': self.applied,
        }


class User(db.Model):
    id       = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(80), unique=True, nullable=False)
    nickname = db.Column(db.String(100), nullable=False)
    avatar   = db.Column(db.String(255), nullable=False, default='')
    role     = db.Column(db.String(20), nullable=False, default='user')

    # 新增：密码列
    password_hash = db.Column(db.String(128), nullable=False)

    # 工具方法
    def set_password(self, raw):
        # 使用 sha256 且长度固定 77 字节，128 足够
        self.password_hash = generate_password_hash(raw, method='pbkdf2:sha256', salt_length=8)

    def check_password(self, raw):
        return check_password_hash(self.password_hash, raw)

    # 序列化时把敏感字段去掉
    def to_dict(self):
        return {
            'id':       self.id,
            'username': self.username,
            'nickname': self.nickname,
            'avatar':   self.avatar,
            'role':     self.role
        }


class Collection(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    party_id = db.Column(db.Integer, nullable=False)
    user_id = db.Column(db.Integer, nullable=False)


class Application(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    party_id = db.Column(db.Integer, nullable=False)
    user_id = db.Column(db.Integer, nullable=False)


class ActivityCollection(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    activity_id = db.Column(db.Integer, nullable=False)
    user_id = db.Column(db.Integer, nullable=False)


class ActivityApplication(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    activity_id = db.Column(db.Integer, nullable=False)
    user_id = db.Column(db.Integer, nullable=False)