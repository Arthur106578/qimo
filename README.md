# 安排本（schedule_book）

一款学习 / 工作双模块的日程与计划管理 Flutter 应用，依据手绘设计图实现；代码组织方式参考同系列教学示例 `message_wall`（本地持久化分层）与 `ai_studio`（页面 + 组件分层、手机直连大模型范式）。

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
  - **拍照一键导入**：调用相机或相册选取课表照片，经多模态大模型识别后按「课程名｜时间」去重回填课表。
  - 作业：按课目列出作业清单，含作业内容、截止时间，可勾选完成、新增 / 编辑 / 删除。
- **学习计划页**：学习计划、学习目标列表，勾选完成、新增 / 编辑 / 删除。
- **我的（学习）**：学校 / 年级 / 姓名；外观（浅色 / 深色 / 跟随系统）；语言（中文 / 马来语）；项目与许可入口。

### 工作模块（底部导航：日程 / 规划 / 我的）
- **日程页**：日程安排（内容、地点、时间）与工作任务（内容、进度、截止时间），可勾选完成、增删改。
- **规划页**：目标列表、计划列表。
- **我的（工作）**：公司 / 单位、职务、姓名；外观、语言、项目入口。

## 拍照识别接口

- 走 OpenAI 兼容的 `/v1/chat/completions` 多模态接口（文本 + 图片 data URL），与 `ai_studio` 范例一致。
- Base URL、模型 ID 出厂预填演示值；**API Key 出厂留空**，在应用内「我的 → 大模型接口」填写，代码不内置任何密钥。
- 识别结果解析为课程数组，按名称与时间去重后回填。

## 目录结构

```
app/                        # Flutter 工程源码
  lib/
    main.dart               # 入口、主题/语言装配、根页面模式切换
    theme.dart              # 浅/深色配色 token、文字层级、ThemeData
    i18n.dart               # 中文 / 马来语字典
    model.dart              # Course / Homework / Entry / ProfileInfo 模型
    store.dart              # ChangeNotifier 全局状态 + shared_preferences 持久化
    config/settings.dart    # 大模型与下载地址配置
    api/chat_client.dart   # 多模态对话客户端
    api/timetable_parser.dart# 课表照片识别结果解析
    widgets/                # 通用组件、编辑器、设置区块、拍照导入编排
    pages/                  # 入口、关于、学习/工作模块页面
  pubspec.yaml
release/
  app-release.apk           # Android 安装包
tools/gen_qrcode.py         # 按下载地址重新生成二维码 PNG 的脚本
```

## 源码运行

```bash
cd app
flutter pub get
flutter run            # 连接设备或模拟器
flutter test           # 单元测试
```

环境：Flutter 3.47.4 / Dart 3.13，本地持久化使用 `shared_preferences`，未引入第三方状态管理包。
