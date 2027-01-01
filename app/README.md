# 安排本 Flutter 客户端

本目录是 Flutter 工程源码。完整功能、目录结构、同步服务启动方式和接口说明见仓库根目录的 [README](../README.md)。

```bash
flutter pub get
flutter run
flutter test
```

云端同步服务位于仓库根目录的 `server/`：

```bash
cd ../server
dart run bin/server.dart 5301
```
