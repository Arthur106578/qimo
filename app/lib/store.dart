import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/sync_api.dart';
import 'config/settings.dart';
import 'config/sync_config.dart';
import 'i18n.dart';
import 'model.dart';

/// 全局应用状态：持有全部业务数据、外观主题与语言，改动后写回本机存储。
///
/// 参考教学示例的写法：不引入第三方状态管理包，用 [ChangeNotifier]
/// 在顶层广播变更，页面通过 [ListenableBuilder] 订阅刷新。
class AppStore extends ChangeNotifier {
  AppStore._(this._prefs);

  final SharedPreferences _prefs;

  static const _kThemeMode = 'theme_mode';
  static const _kLocale = 'locale';
  static const _kData = 'data_v1';

  // ---- 设置 ----
  ThemeMode themeMode = ThemeMode.system;
  Locale locale = const Locale('zh');
  late AppDict _dict = AppDict(locale.languageCode);
  ModelConfig config = const ModelConfig();
  SyncConfig syncConfig = const SyncConfig();

  // ---- 业务数据 ----
  final ProfileInfo studyProfile = ProfileInfo();
  final ProfileInfo workProfile = ProfileInfo();
  final List<Course> courses = [];
  final List<Homework> homeworks = [];
  final List<Entry> studyPlans = [];
  final List<Entry> studyGoals = [];
  final List<Entry> workSchedules = [];
  final List<Entry> workTasks = [];
  final List<Entry> workGoals = [];
  final List<Entry> workPlans = [];

  static Future<AppStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final store = AppStore._(prefs);
    store._readSettings();
    store._readData();
    store.config = await ModelConfig.load();
    store.syncConfig = await SyncConfig.load();
    return store;
  }

  String t(String key) => _dict.t(key);

  // ---------- 设置 ----------
  void _readSettings() {
    final rawTheme = _prefs.getString(_kThemeMode);
    themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == rawTheme,
      orElse: () => ThemeMode.system,
    );
    final rawLocale = _prefs.getString(_kLocale);
    locale = supportedLocales.firstWhere(
      (l) => l.languageCode == rawLocale,
      orElse: () => const Locale('zh'),
    );
    _dict = AppDict(locale.languageCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await _prefs.setString(_kThemeMode, mode.name);
  }

  Future<void> setLocale(Locale l) async {
    locale = l;
    _dict = AppDict(l.languageCode);
    notifyListeners();
    await _prefs.setString(_kLocale, l.languageCode);
  }

  /// 保存大模型 / 下载链接配置。
  Future<void> saveConfig(ModelConfig c) async {
    config = c;
    notifyListeners();
    await c.save();
  }

  // ---------- 数据读写 ----------
  void _readData() {
    final raw = _prefs.getString(_kData);
    if (raw == null || raw.isEmpty) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _applyData(json);
    } catch (_) {
      return;
    }
  }

  /// 把一份完整数据写入内存（导入 / 云端下载共用）。
  void _applyData(Map<String, dynamic> json) {
    studyProfile
      ..a = (json['studyProfile']?['a'] ?? '') as String
      ..b = (json['studyProfile']?['b'] ?? '') as String
      ..c = (json['studyProfile']?['c'] ?? '') as String;
    workProfile
      ..a = (json['workProfile']?['a'] ?? '') as String
      ..b = (json['workProfile']?['b'] ?? '') as String
      ..c = (json['workProfile']?['c'] ?? '') as String;

    _decodeList(json['courses'], courses, Course.fromJson);
    _decodeList(json['homeworks'], homeworks, Homework.fromJson);
    _decodeList(json['studyPlans'], studyPlans, Entry.fromJson);
    _decodeList(json['studyGoals'], studyGoals, Entry.fromJson);
    _decodeList(json['workSchedules'], workSchedules, Entry.fromJson);
    _decodeList(json['workTasks'], workTasks, Entry.fromJson);
    _decodeList(json['workGoals'], workGoals, Entry.fromJson);
    _decodeList(json['workPlans'], workPlans, Entry.fromJson);
  }

  static void _decodeList<T>(
    Object? raw,
    List<T> target,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    target.clear();
    if (raw is! List) return;
    target.addAll(raw.map((e) => fromJson(e as Map<String, dynamic>)));
  }

  /// 导出完整数据，供本地备份与云端同步使用。
  Map<String, dynamic> exportData() => {
    'version': 1,
    'exportedAt': DateTime.now().toUtc().toIso8601String(),
    'studyProfile': studyProfile.toJson(),
    'workProfile': workProfile.toJson(),
    'courses': courses.map((e) => e.toJson()).toList(),
    'homeworks': homeworks.map((e) => e.toJson()).toList(),
    'studyPlans': studyPlans.map((e) => e.toJson()).toList(),
    'studyGoals': studyGoals.map((e) => e.toJson()).toList(),
    'workSchedules': workSchedules.map((e) => e.toJson()).toList(),
    'workTasks': workTasks.map((e) => e.toJson()).toList(),
    'workGoals': workGoals.map((e) => e.toJson()).toList(),
    'workPlans': workPlans.map((e) => e.toJson()).toList(),
  };

  /// 用一份完整数据覆盖本机，并立即写回本地存储。
  Future<void> importData(Map<String, dynamic> json) async {
    _applyData(json);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    await _prefs.setString(_kData, jsonEncode(exportData()));
  }

  // ---------- 云端同步 ----------
  Future<void> saveSyncConfig(SyncConfig config) async {
    syncConfig = config;
    notifyListeners();
    await config.save();
  }

  /// 生成新同步码：把当前本机数据作为初始内容上传。
  Future<SyncSnapshot> createCloud() async {
    final api = SyncApi(baseUrl: syncConfig.baseUrl);
    try {
      final snapshot = await api.create(exportData());
      await saveSyncConfig(
        syncConfig.copyWith(
          code: snapshot.code,
          lastSyncAt: snapshot.updatedAt,
        ),
      );
      return snapshot;
    } finally {
      api.dispose();
    }
  }

  /// 用本机数据覆盖云端。
  Future<SyncSnapshot> pushCloud() async {
    if (!syncConfig.hasCode) {
      throw SyncException('请先生成或填写同步码');
    }
    final api = SyncApi(baseUrl: syncConfig.baseUrl);
    try {
      final snapshot = await api.push(syncConfig.code, exportData());
      await saveSyncConfig(syncConfig.copyWith(lastSyncAt: snapshot.updatedAt));
      return snapshot;
    } finally {
      api.dispose();
    }
  }

  /// 用云端数据覆盖本机。
  Future<SyncSnapshot> pullCloud() async {
    if (!syncConfig.hasCode) {
      throw SyncException('请先生成或填写同步码');
    }
    final api = SyncApi(baseUrl: syncConfig.baseUrl);
    try {
      final snapshot = await api.pull(syncConfig.code);
      if (snapshot == null) {
        throw SyncException('云端没有找到这个同步码');
      }
      await importData(snapshot.data);
      await saveSyncConfig(syncConfig.copyWith(lastSyncAt: snapshot.updatedAt));
      return snapshot;
    } finally {
      api.dispose();
    }
  }

  // ---------- 通用条目操作 ----------
  static String newId() =>
      DateTime.now().microsecondsSinceEpoch.toRadixString(36);

  Future<void> upsertEntry(List<Entry> list, Entry entry) async {
    final i = list.indexWhere((e) => e.id == entry.id);
    if (i >= 0) {
      list[i] = entry;
    } else {
      list.add(entry);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> removeEntry(List<Entry> list, String id) async {
    list.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleEntry(List<Entry> list, String id) async {
    final i = list.indexWhere((e) => e.id == id);
    if (i >= 0) {
      list[i].done = !list[i].done;
      notifyListeners();
      await _persist();
    }
  }

  Future<void> upsertCourse(Course course) async {
    final i = courses.indexWhere((e) => e.id == course.id);
    if (i >= 0) {
      courses[i] = course;
    } else {
      courses.add(course);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> removeCourse(String id) async {
    courses.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> upsertHomework(Homework hw) async {
    final i = homeworks.indexWhere((e) => e.id == hw.id);
    if (i >= 0) {
      homeworks[i] = hw;
    } else {
      homeworks.add(hw);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> removeHomework(String id) async {
    homeworks.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleHomework(String id) async {
    final i = homeworks.indexWhere((e) => e.id == id);
    if (i >= 0) {
      homeworks[i].done = !homeworks[i].done;
      notifyListeners();
      await _persist();
    }
  }

  /// 保存学习 / 工作侧的三栏个人信息（a/b/c 对应设计图字段）。
  Future<void> saveProfile(
    ProfileInfo info,
    String a,
    String b,
    String c,
  ) async {
    info
      ..a = a.trim()
      ..b = b.trim()
      ..c = c.trim();
    notifyListeners();
    await _persist();
  }
}
