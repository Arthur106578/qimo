import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 大模型配置（OpenAI 兼容接口）。
///
/// 四项：
/// - [baseUrl]     接口基础地址（Base URL），出厂预填演示站点，可改。
/// - [apiKey]      身份凭证。**出厂为空**，由使用者在设置页填写；代码不内置任何密钥。
/// - [visionModel] 用于识别课表照片的多模态模型 ID。
/// - [downloadUrl] 应用 APK 下载地址，用于生成下载二维码。
@immutable
class ModelConfig {
  const ModelConfig({
    this.baseUrl = kDefaultBaseUrl,
    this.apiKey = '',
    this.visionModel = kDefaultVisionModel,
    this.downloadUrl = kDefaultDownloadUrl,
  });

  /// 课堂演示用站点（OpenAI 兼容接口）。换别家只改这里与模型 ID。
  static const kDefaultBaseUrl = 'https://apinexus.pro/v1';
  static const kDefaultVisionModel = 'gemini-3.5-flash';

  /// APK 下载地址：GitHub 仓库 release 目录下的安装包直链。
  static const kDefaultDownloadUrl =
      'https://github.com/Arthur106578/qimo/raw/main/release/app-release.apk';

  static const baseUrlKey = 'base_url';
  static const apiKeyKey = 'api_key';
  static const visionModelKey = 'vision_model';
  static const downloadUrlKey = 'download_url';

  final String baseUrl;
  final String apiKey;
  final String visionModel;
  final String downloadUrl;

  bool get isReady => baseUrl.trim().isNotEmpty && apiKey.trim().isNotEmpty;

  /// 对话接口（OpenAI 兼容格式）。Base URL 带不带 /v1 都能正确拼出。
  String get chatEndpoint => '${_withV1(baseUrl)}/chat/completions';

  static String _withV1(String raw) {
    final s = _siteRoot(raw);
    return s.endsWith('/v1') ? s : '$s/v1';
  }

  static String _siteRoot(String raw) {
    var s = raw.trim();
    s = s.replaceFirst(RegExp(r'/+$'), '');
    if (s.endsWith('/v1')) s = s.substring(0, s.length - 3);
    return s.replaceFirst(RegExp(r'/+$'), '');
  }

  ModelConfig copyWith({
    String? baseUrl,
    String? apiKey,
    String? visionModel,
    String? downloadUrl,
  }) {
    return ModelConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      visionModel: visionModel ?? this.visionModel,
      downloadUrl: downloadUrl ?? this.downloadUrl,
    );
  }

  /// 从本地存储读出配置；没填过的项用出厂默认值。
  static Future<ModelConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    const d = ModelConfig();
    return ModelConfig(
      baseUrl: prefs.getString(baseUrlKey) ?? d.baseUrl,
      apiKey: prefs.getString(apiKeyKey) ?? '',
      visionModel: prefs.getString(visionModelKey) ?? d.visionModel,
      downloadUrl: prefs.getString(downloadUrlKey) ?? d.downloadUrl,
    );
  }

  /// 写回本地存储。
  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(baseUrlKey, baseUrl.trim());
    await prefs.setString(apiKeyKey, apiKey.trim());
    await prefs.setString(visionModelKey, visionModel.trim());
    await prefs.setString(downloadUrlKey, downloadUrl.trim());
  }
}
