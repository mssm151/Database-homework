# 社团管理系统后端服务

这是一个基于 Python Flask 的后端服务，为鸿蒙前端应用提供 RESTful API 接口。

## 功能特性

- 提供社团和活动信息管理
- 用户认证和权限管理
- 收藏和报名功能
- 支持跨域请求 (CORS)
- 集成千问大模型进行语义搜索
- 向量数据库支持相似内容推荐

## 技术栈

- Python 3.x
- Flask 框架
- SQLite 数据库（可选 MySQL）
- SQLAlchemy ORM
- 千问大模型（Qwen）
- 向量数据库（SimpleVectorDB）

## 安装和运行

1. 安装依赖：
```bash
pip install -r requirements.txt
```

2. 下载千问模型并放置在 `./Qwen-Instruct` 目录中

3. 运行应用：
```bash
python app.py
```

服务将在 `http://localhost:8081` 上运行。

## 数据库配置

默认情况下，系统使用 SQLite 数据库，无需额外配置。如需使用 MySQL，请执行以下步骤：

1. 安装 MySQL 并确保服务正在运行
2. 创建名为 `party_db` 的数据库
3. 修改 `config.py` 中的数据库连接信息：
   ```python
   SQLALCHEMY_DATABASE_URI = 'mysql+pymysql://用户名:密码@主机:端口/party_db'
   ```
4. 安装额外依赖：
   ```bash
   pip install PyMySQL cryptography
   ```

## 测试账号

系统内置以下测试账号：

1. 管理员账号：
   - 用户名：`admin`
   - 密码：`admin123`
   - 角色：`admin`

2. 普通用户测试账号：
   - 用户名：`test`
   - 密码：`123456`
   - 角色：`user`

## 网络配置和常见问题

### 网络权限
鸿蒙前端应用已在配置文件中添加了网络访问权限：
```json
"requestPermissions": [
  {
    "name": "ohos.permission.INTERNET"
  }
]
```

### 网络连接问题排查
如果前端应用无法连接到后端服务，请检查以下几点：

1. **确认后端服务正在运行**
   - 在终端中运行 `python app.py` 启动后端服务
   - 确认输出显示服务已在 8081 端口启动

2. **检查网络地址配置**
   - 如果前端和后端在同一台设备上运行，请使用 `http://127.0.0.1:8081` 或 `http://localhost:8081`
   - 如果前端在手机等其他设备上运行，需要将后端地址改为电脑的实际 IP 地址，例如 `http://192.168.1.100:8081`

3. **防火墙设置**
   - 确保电脑防火墙允许 8081 端口的入站连接
   - Windows 系统可以在"高级防火墙设置"中添加入站规则

4. **修改前端后端地址**
   - 在鸿蒙应用代码中可以通过 `HttpService.getInstance().setBaseUrl('新地址')` 方法修改后端地址

## API 接口

### 认证接口

- `POST /login` - 用户登录验证

### 社团相关接口

- `GET /parties` - 获取所有社团
- `GET /parties/<id>` - 根据ID获取社团详情
- `GET /parties/search?keyword=<关键词>` - 搜索社团
- `GET /parties/category/<category_id>?keyword=<关键词>` - 按分类搜索社团
- `POST /parties` - 创建社团
- `PUT /parties/<id>` - 更新社团信息
- `DELETE /parties/<id>` - 删除社团

### 活动相关接口

- `GET /activities` - 获取所有活动
- `GET /activities/<id>` - 根据ID获取活动详情
- `GET /activities/party/<party_id>` - 获取指定社团的所有活动
- `GET /activities/search?keyword=<关键词>` - 搜索活动

### 用户相关接口

- `GET /users/<username>` - 根据用户名获取用户信息
- `POST /users` - 创建用户
- `PUT /users/<username>` - 更新用户信息

### 收藏和报名接口

- `GET /users/<user_id>/collections` - 获取用户收藏的社团列表
- `POST /collections` - 添加收藏
- `DELETE /collections` - 取消收藏

- `GET /users/<user_id>/applications` - 获取用户报名的社团列表
- `POST /applications` - 报名参加社团
- `DELETE /applications` - 取消报名

- `GET /users/<user_id>/activity-collections` - 获取用户收藏的活动列表
- `POST /activity-collections` - 添加活动收藏
- `DELETE /activity-collections` - 取消活动收藏

- `GET /users/<user_id>/activity-applications` - 获取用户报名的活动列表
- `POST /activity-applications` - 报名参加活动
- `DELETE /activity-applications` - 取消活动报名

### 向量搜索接口

- `GET /vectors/textsearch?keyword=<关键词>` - 文本向量搜索（智能搜索）
- `GET /parties/text-search?keyword=<关键词>` - 社团文本语义搜索

## 注意事项

1. 前后端分离架构，前端通过 HTTP 请求与后端交互
2. 所有 API 接口均支持跨域请求
3. 数据库表会在首次启动时自动创建
4. 系统会自动创建测试数据和测试账号