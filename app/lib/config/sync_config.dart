import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 云端同步配置：同步服务地址、同步码、最近一次同步时间。
///
/// 默认地址是本机 Dart 服务；Android 模拟器访问宿主机需改成
/// `http://10.0.2.2:5301`，真机则填电脑的局域网 IP。
@immutable
class SyncConfig {
  const SyncConfig({
    this.baseUrl = kDefaultBaseUrl,
    this.code = '',
    this.lastSyncAt = '',
  });

  static const kDefaultBaseUrl = 'http://127.0.0.1:5301';

  /// Android 模拟器访问宿主机要用 10.0.2.2；其他平台用 127.0.0.1。
  static String get platformDefaultBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5301';
    }
    return kDefaultBaseUrl;
  }

  static const baseUrlKey = 'sync_base_url';
  static const codeKey = 'sync_code';
  static const lastSyncKey = 'sync_last_at';

  final String baseUrl;
  final String code;
  final String lastSyncAt;

  bool get hasCode => code.trim().isNotEmpty;

  SyncConfig copyWith({String? baseUrl, String? code, String? lastSyncAt}) {
    return SyncConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      code: code ?? this.code,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    );
  }

  static Future<SyncConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    return SyncConfig(
      baseUrl: prefs.getString(baseUrlKey) ?? platformDefaultBaseUrl,
      code: prefs.getString(codeKey) ?? '',
      lastSyncAt: prefs.getString(lastSyncKey) ?? '',
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(baseUrlKey, baseUrl.trim());
    await prefs.setString(codeKey, code.trim().toUpperCase());
    await prefs.setString(lastSyncKey, lastSyncAt);
  }
}
