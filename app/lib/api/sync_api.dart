import 'dart:convert';

import 'package:http/http.dart' as http;

/// 同步接口失败时抛出，[message] 可直接展示给用户。
class SyncException implements Exception {
  SyncException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// 一次同步快照：同步码、服务端更新时间与数据。
class SyncSnapshot {
  const SyncSnapshot({
    required this.code,
    required this.updatedAt,
    required this.data,
  });

  final String code;
  final String updatedAt;
  final Map<String, dynamic> data;
}

/// 安排本同步服务的 HTTP 客户端。
///
/// 接口与 `server/bin/server.dart` 对应：
/// - GET  /api/schedule?code=...  拉取
/// - POST /api/schedule           创建同步码
/// - POST /api/schedule?code=...  覆盖保存
class SyncApi {
  SyncApi({required String baseUrl, http.Client? client})
    : _base = _normalize(baseUrl),
      _client = client ?? http.Client();

  final String _base;
  final http.Client _client;

  static const _timeout = Duration(seconds: 20);

  static String _normalize(String raw) {
    var s = raw.trim();
    s = s.replaceFirst(RegExp(r'/+$'), '');
    if (s.endsWith('/api')) s = s.substring(0, s.length - 4);
    if (s.isEmpty) {
      throw SyncException('同步服务地址不能为空');
    }
    return s;
  }

  Uri _uri([String? code]) {
    final uri = Uri.parse('$_base/api/schedule');
    if (code == null || code.trim().isEmpty) return uri;
    return uri.replace(queryParameters: {'code': code.trim().toUpperCase()});
  }

  Map<String, String> get _headers => {'Content-Type': 'application/json'};

  /// 创建新同步码，并把 [data] 作为初始内容上传。
  Future<SyncSnapshot> create(Map<String, dynamic> data) async {
    final response = await _client
        .post(_uri(), headers: _headers, body: jsonEncode({'data': data}))
        .timeout(_timeout);
    final body = _decode(response);
    if (response.statusCode != 200) {
      throw SyncException(_message(body, response.statusCode));
    }
    return SyncSnapshot(
      code: (body['code'] ?? '').toString(),
      updatedAt: (body['updatedAt'] ?? '').toString(),
      data: data,
    );
  }

  /// 拉取云端数据；同步码不存在时返回 null。
  Future<SyncSnapshot?> pull(String code) async {
    final response = await _client
        .get(_uri(code), headers: _headers)
        .timeout(_timeout);
    if (response.statusCode == 404) return null;
    final body = _decode(response);
    if (response.statusCode != 200) {
      throw SyncException(_message(body, response.statusCode));
    }
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw SyncException('云端数据格式不正确');
    }
    return SyncSnapshot(
      code: (body['code'] ?? code).toString(),
      updatedAt: (body['updatedAt'] ?? '').toString(),
      data: data,
    );
  }

  /// 用本机数据覆盖云端。
  Future<SyncSnapshot> push(String code, Map<String, dynamic> data) async {
    final response = await _client
        .post(_uri(code), headers: _headers, body: jsonEncode({'data': data}))
        .timeout(_timeout);
    final body = _decode(response);
    if (response.statusCode != 200) {
      throw SyncException(_message(body, response.statusCode));
    }
    return SyncSnapshot(
      code: (body['code'] ?? code).toString(),
      updatedAt: (body['updatedAt'] ?? '').toString(),
      data: data,
    );
  }

  static Map<String, dynamic> _decode(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // 交给状态码给出可读错误。
    }
    return {};
  }

  static String _message(Map<String, dynamic> body, int status) {
    switch (body['error']) {
      case 'bad_code':
        return '同步码格式不对，应为 6~12 位大写字母或数字';
      case 'not_found':
        return '云端没有找到这个同步码';
      case 'too_large':
        return '数据太大，无法同步';
      case 'bad_data':
        return '同步数据格式不正确';
      default:
        return '同步失败（$status），请检查服务地址和网络';
    }
  }

  void dispose() => _client.close();
}
