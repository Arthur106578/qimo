import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// 安排本同步服务：GET/POST /api/schedule
///
/// - GET  /api/schedule?code=ABC12345   读取一份同步数据
/// - POST /api/schedule                 创建同步码并保存
/// - POST /api/schedule?code=ABC12345   覆盖保存
///
/// 数据默认保存在 server/.data/schedules.json，重启后仍在。
const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const _codePattern = r'^[A-Z2-9]{6,12}$';
const _maxBody = 200 * 1024;
final _random = Random.secure();

Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 5301 : (int.tryParse(args.first) ?? 5301);
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('安排本同步服务已启动：http://127.0.0.1:$port');
  stdout.writeln('Android 模拟器请使用：http://10.0.2.2:$port');
  await for (final request in server) {
    await _handle(request);
  }
}

Future<void> _handle(HttpRequest request) async {
  final response = request.response;
  _cors(response);

  if (request.method == 'OPTIONS') {
    response.statusCode = HttpStatus.noContent;
    await response.close();
    return;
  }

  try {
    final code = (request.uri.queryParameters['code'] ?? '')
        .trim()
        .toUpperCase();
    if (request.method == 'GET') {
      if (!_validCode(code)) {
        return _json(response, HttpStatus.badRequest, {
          'ok': false,
          'error': 'bad_code',
        });
      }
      final all = await _readAll();
      final record = all[code];
      if (record == null) {
        return _json(response, HttpStatus.notFound, {
          'ok': false,
          'error': 'not_found',
        });
      }
      return _json(response, HttpStatus.ok, {
        'ok': true,
        'code': code,
        'updatedAt': record['updatedAt'],
        'data': record['data'],
      });
    }

    if (request.method == 'POST') {
      final raw = await utf8.decoder.bind(request).join();
      if (utf8.encode(raw).length > _maxBody) {
        return _json(response, HttpStatus.requestEntityTooLarge, {
          'ok': false,
          'error': 'too_large',
        });
      }
      final body = jsonDecode(raw);
      if (body is! Map || body['data'] is! Map) {
        return _json(response, HttpStatus.badRequest, {
          'ok': false,
          'error': 'bad_data',
        });
      }
      final target = code.isEmpty ? _newCode() : code;
      if (!_validCode(target)) {
        return _json(response, HttpStatus.badRequest, {
          'ok': false,
          'error': 'bad_code',
        });
      }
      final all = await _readAll();
      final record = {
        'code': target,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
        'data': body['data'],
      };
      all[target] = record;
      await _writeAll(all);
      return _json(response, HttpStatus.ok, {
        'ok': true,
        'code': target,
        'updatedAt': record['updatedAt'],
      });
    }

    return _json(response, HttpStatus.methodNotAllowed, {
      'ok': false,
      'error': 'method_not_allowed',
    });
  } catch (error) {
    return _json(response, HttpStatus.badRequest, {
      'ok': false,
      'error': 'bad_request',
      'detail': '$error',
    });
  }
}

bool _validCode(String code) => RegExp(_codePattern).hasMatch(code);

String _newCode() {
  for (var attempt = 0; attempt < 20; attempt++) {
    final code = List.generate(
      8,
      (_) => _alphabet[_random.nextInt(_alphabet.length)],
    ).join();
    if (_validCode(code)) return code;
  }
  throw StateError('cannot generate code');
}

File get _dataFile {
  final custom = Platform.environment['SCHEDULE_DATA'];
  if (custom != null && custom.trim().isNotEmpty) return File(custom);
  return File(
    '${Directory.current.path}${Platform.pathSeparator}.data'
    '${Platform.pathSeparator}schedules.json',
  );
}

Future<Map<String, dynamic>> _readAll() async {
  try {
    final text = await _dataFile.readAsString();
    final decoded = jsonDecode(text);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  } catch (_) {
    return <String, dynamic>{};
  }
}

Future<void> _writeAll(Map<String, dynamic> all) async {
  await _dataFile.parent.create(recursive: true);
  final tmp = File('${_dataFile.path}.${pid}.tmp');
  await tmp.writeAsString(const JsonEncoder.withIndent('  ').convert(all));
  await tmp.rename(_dataFile.path);
}

void _cors(HttpResponse response) {
  response.headers
    ..set('Access-Control-Allow-Origin', '*')
    ..set('Access-Control-Allow-Methods', 'GET,POST,OPTIONS')
    ..set('Access-Control-Allow-Headers', 'Content-Type');
}

Future<void> _json(HttpResponse response, int status, Object body) async {
  response.statusCode = status;
  response.headers.contentType = ContentType.json;
  response.headers.set('Cache-Control', 'no-store');
  response.write(jsonEncode(body));
  await response.close();
}
