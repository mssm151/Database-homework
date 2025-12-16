import os

class Config:
    # 格式： dialect+driver://user:password@host:port/database
    SQLALCHEMY_DATABASE_URI = (
        "mysql+pymysql://clubuser:club123@localhost:3306/club"
        "?charset=utf8mb4"
    )
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    SECRET_KEY = os.environ.get('SECRET_KEY') or 'dev-secret-key'

    # 新增：向量数据库配置（Milvus）
    MILVUS_HOST = "localhost"  # 向量数据库主机
    MILVUS_PORT = 19530  # 向量数据库端口
    MILVUS_COLLECTION = "club_vectors"  # 集合名称（类似表）