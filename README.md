# 安排本（schedule_book）

一款学习 / 工作双模块的日程与计划管理 Flutter 应用，依据手绘设计图实现。代码组织参考同系列教学示例 `message_wall` 的客户端-服务器分层，以及 `ai_studio` 的页面 + 组件分层。

应用默认把数据保存在本机 `shared_preferences`；同时提供一套轻量同步服务，换设备时用 8 位同步码即可恢复课表、作业、计划、目标和个人信息。

## 下载安装

Android 安装包（release，约 50 MB）：

- 直链：<https://raw.githubusercontent.com/Arthur106578/qimo/main/release/app-release.apk>
- 备用：<https://github.com/Arthur106578/qimo/raw/main/release/app-release.apk>

扫码下载：

![下载二维码](app/assets/qrcode_download.png)

> 首次安装需在手机系统中允许「安装未知来源应用」。

## 功能一览

### 入口
- 应用名「安排本」，选择使用模式：**学习** / **工作**。

### 学习模块（底部导航：课程 / 学习计划 / 我的）
- **课程页**
  - 课表：课程名称、上课地点、上课时间，可新增 / 编辑 / 删除。
  - 拍照一键导入：拍照 / 相册选图，调用多模态模型识别课表并回填（需在「我的」配置接口）。
  - 作业：按课目列出作业清单，含作业内容、截止时间，可勾选完成、新增 / 编辑 / 删除。
- **学习计划页**：学习计划、学习目标列表，勾选完成、新增 / 编辑 / 删除。
- **我的（学习）**：学校 / 年级 / 姓名；外观；语言；大模型接口；云端同步；项目与许可入口。

### 工作模块（底部导航：日程 / 规划 / 我的）
- **日程页**：日程安排（内容、地点、时间）与工作任务（内容、进度、截止时间），可勾选完成、增删改。
- **规划页**：目标列表、计划列表。
- **我的（工作）**：公司 / 单位、职务、姓名；外观、语言、大模型接口、云端同步、项目入口。

### 云端同步
- 在「我的」页生成 8 位同步码，把当前本机数据上传到自己的同步服务。
- 另一台设备输入同一个同步码后，可下载云端数据覆盖本机。
- 同步范围：两侧个人信息、课表、作业、计划、目标、日程、工作任务。
- 当前采用“整份覆盖”策略，上传 / 下载前都会二次确认；同步码相当于密码，请勿公开分享。

## 运行截图

Android 实机运行画面，中文界面与马来语界面各一组，对应上文「功能一览」中的学习模块页面。

| 首页 | 课程 | 学习计划 | 我的 |
| :---: | :---: | :---: | :---: |
| ![首页：学习 / 工作模式选择](screenshots/01-首页-学习与工作模式选择.jpg) | ![课程页：课表与作业](screenshots/02-课程页-课表与作业（中文）.jpg) | ![学习计划页：计划与目标](screenshots/03-学习计划页-计划与目标（中文）.jpg) | ![我的页：资料、外观与语言](screenshots/04-我的页-资料外观语言（中文）.jpg) |

切换语言后的马来语界面：

| 课程（Kursus） | 学习计划（Rancangan Belajar） | 我的（Profil） |
| :---: | :---: | :---: |
| ![课程页（马来语）](screenshots/05-课程页-课表与作业（马来语）.jpg) | ![学习计划页（马来语）](screenshots/06-学习计划页-计划与目标（马来语）.jpg) | ![我的页（马来语）](screenshots/07-我的页-资料外观语言（马来语）.jpg) |

> 工作模块与学习模块共用同一套页面结构，暂未单独截图。

## 拍照识别接口

- 走 OpenAI 兼容的 `/v1/chat/completions` 多模态接口（文本 + 图片 data URL），与 `ai_studio` 范例一致。
- Base URL、模型 ID 出厂预填演示值；**API Key 出厂留空**，在应用内「我的 → 大模型接口」填写，代码不内置任何密钥。
- 识别结果解析为课程数组，按名称与时间去重后回填。

## 目录结构

```
app/                          # Flutter 工程
  lib/
    main.dart                 # 入口、主题/语言装配、根页面模式切换
    theme.dart                # 浅/深色配色 token、文字层级、ThemeData
    i18n.dart                 # 中文 / 马来语字典
    model.dart                # Course / Homework / Entry / ProfileInfo 模型
    store.dart                # 全局状态、本地持久化、导入导出与同步
    api/
      chat_client.dart        # OpenAI 兼容多模态接口
      timetable_parser.dart   # 课表照片 -> 课程列表
      sync_api.dart           # 同步服务 HTTP 客户端
    config/
      settings.dart           # 大模型 / 下载地址配置
      sync_config.dart        # 同步服务地址、同步码、最近同步时间
    widgets/                  # 通用组件、编辑器、设置区块、同步弹窗、拍照导入
    pages/                    # 入口、关于、学习/工作模块页面
  assets/icon/                # 应用图标源文件
  assets/splash/              # 启动屏源文件
  test/                       # 模型、同步 API、导入导出、同步入口测试
  pubspec.yaml
server/                       # 同步服务
  bin/server.dart             # 本地 Dart 服务（零第三方依赖）
  api/                        # Vercel Functions 版本（可选部署）
  package.json / vercel.json  # Vercel 配置
release/
  app-release.apk             # Android 安装包
```

## 源码运行

```bash
cd app
flutter pub get
flutter run            # 连接设备或模拟器
flutter test           # 运行测试
dart analyze lib test  # 静态检查
```

环境：Flutter 3.47.4 / Dart 3.13。数据默认仅保存在本机。

### 启动同步服务

本地开发不需要 Node，直接用 Dart 运行：

```bash
cd server
dart run bin/server.dart 5301
```

看到 `安排本同步服务已启动：http://127.0.0.1:5301` 即成功。数据保存在 `server/.data/schedules.json`，重启后仍在。

客户端「我的 → 云端同步」中的服务地址：

- Windows / Web / iOS 模拟器：`http://127.0.0.1:5301`
- Android 模拟器：`http://10.0.2.2:5301`
- 真机：电脑的局域网 IP，例如 `http://192.168.1.20:5301`（手机和电脑需在同一网络）

### 可选：部署到 Vercel

`server/api/` 下保留了与本地服务等价的 Vercel Functions 版本，使用 Vercel Blob 持久化：

```bash
cd server
npm install
vercel deploy
```

在 Vercel 项目里配置 `BLOB_READ_WRITE_TOKEN`，部署完成后把生成的域名填入客户端同步服务地址即可。

## 同步接口

```
GET  /api/schedule?code=ABC23456    读取一份同步数据
POST /api/schedule                  创建同步码并保存（body: {"data": {...}}）
POST /api/schedule?code=ABC23456    覆盖保存
```

同步码为 6~12 位大写字母 / 数字；服务端限制单份数据 200 KB。

## 测试

- `app/test/widget_test.dart`：模型 JSON 往返。
- `app/test/sync_test.dart`：同步 API 创建 / 拉取 / 覆盖、`AppStore` 导入导出、同步入口弹窗。
- `flutter test` 全部通过；`dart analyze lib test` 无问题。

## 后续可扩展

- 增量合并与冲突提示（当前为整份覆盖）。
- 同步码二维码分享，扫码直接导入。
- 课表按星期网格展示、上课提醒通知。
- 数据加密与服务端鉴权。

## 隐私

默认情况下数据只保存在本机；只有主动点击“上传本机”时才会发送到你自己配置的同步服务。同步码是访问数据的唯一凭证，请只分享给信任的设备。

[MIT License](LICENSE)
