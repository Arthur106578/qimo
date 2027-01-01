import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api/chat_client.dart';
import '../api/timetable_parser.dart';
import '../store.dart';
import 'common.dart';

/// 课表照片导入：选图（拍照 / 相册）→ 多模态识别 → 回填课表。
///
/// 未配置大模型时提示去「我的」页填写；识别过程显示 loading，
/// 失败给出可读的一句话提示。
Future<void> importTimetable(BuildContext context, AppStore store) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  if (!store.config.isReady) {
    messenger.showSnackBar(SnackBar(content: Text(store.t('needConfig'))));
    return;
  }

  final source = await _pickSource(navigator.context, store);
  if (source == null) return;

  final picker = ImagePicker();
  XFile? file;
  try {
    file = await picker.pickImage(source: source, imageQuality: 85);
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('${store.t('importFail')}：$e')),
    );
    return;
  }
  if (file == null) return;
  if (!context.mounted) return;

  final Uint8List bytes;
  try {
    bytes = await file.readAsBytes();
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('${store.t('importFail')}：$e')),
    );
    return;
  }
  if (!context.mounted) return;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              gap16,
              Text(store.t('importing')),
            ],
          ),
        ),
      ),
    ),
  );

  final client = ChatClient(store.config);
  try {
    final courses = await TimetableParser(client)
        .recognize(bytes, mime: file.mimeType ?? 'image/jpeg');
    navigator.pop(); // 关闭 loading

    final existing = store.courses.map((c) => '${c.name}|${c.time}').toSet();
    final newOnes = courses
        .where((c) => !existing.contains('${c.name}|${c.time}'))
        .toList();
    for (final c in newOnes) {
      await store.upsertCourse(c);
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          store.t('importDone').replaceFirst('{n}', '${newOnes.length}'),
        ),
      ),
    );
  } on ApiException catch (e) {
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } catch (e) {
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text('${store.t('importFail')}：$e')),
    );
  } finally {
    client.dispose();
  }
}

Future<ImageSource?> _pickSource(BuildContext context, AppStore store) {
  return showModalBottomSheet<ImageSource>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(store.t('camera')),
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(store.t('gallery')),
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
}
