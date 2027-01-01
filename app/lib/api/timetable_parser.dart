import 'dart:convert';
import 'dart:typed_data';

import '../model.dart';
import 'chat_client.dart';

/// 拍课表照片，调用多模态模型识别成课程列表。
///
/// 模型被要求只返回 JSON 数组；这里负责取出数组、字段映射成 [Course]。
class TimetableParser {
  TimetableParser(this.client);
  final ChatClient client;

  static const _prompt = '''
这是一张课程表照片。请识别其中的每一门课，只返回一个 JSON 数组，不要输出任何多余说明或代码块标记。
数组每项包含三个字段：
- "name"：课程名称
- "location"：上课地点（教室/楼栋，看不清就留空字符串）
- "time"：上课时间（星期与节次/时段，看不清就留空字符串）
示例：
[{"name":"高等数学","location":"主楼 301","time":"周一 1-2 节"}]
''';

  Future<List<Course>> recognize(
    Uint8List image, {
    String mime = 'image/jpeg',
  }) async {
    final raw = await client.chat(
      model: client.config.visionModel,
      prompt: _prompt,
      image: image,
      imageMime: mime,
    );
    return _parse(raw);
  }

  /// 从模型回答里抠出 JSON 数组并解析。
  static List<Course> _parse(String raw) {
    final trimmed = raw.trim();
    final start = trimmed.indexOf('[');
    final end = trimmed.lastIndexOf(']');
    if (start < 0 || end <= start) {
      throw ApiException('没有识别到课程内容，请换一张清晰的课表照片');
    }
    final arrayText = trimmed.substring(start, end + 1);

    final decoded = jsonDecode(arrayText);
    if (decoded is! List) {
      throw ApiException('识别结果格式不正确，请重试');
    }
    return decoded
        .whereType<Map>()
        .map(
          (e) => Course(
            id: AppStoreId.newId(),
            name: (e['name'] ?? '').toString().trim(),
            location: (e['location'] ?? '').toString().trim(),
            time: (e['time'] ?? '').toString().trim(),
          ),
        )
        .where((c) => c.name.isNotEmpty)
        .toList();
  }
}

/// 与 store 一致的 id 生成，避免 parser 反向依赖 store。
abstract final class AppStoreId {
  static String newId() =>
      DateTime.now().microsecondsSinceEpoch.toRadixString(36);
}
