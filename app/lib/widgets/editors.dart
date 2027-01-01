import 'package:flutter/material.dart';

import '../model.dart';
import '../store.dart';
import '../theme.dart';
import 'common.dart';

/// 底部弹窗：编辑一条通用条目（计划 / 目标 / 日程 / 任务）。
/// 保存时返回新的或修改后的 [Entry]；取消返回 null。
Future<Entry?> openEntryEditor(
  BuildContext context, {
  required AppStore store,
  Entry? existing,
  required String titleLabel,
  String? detailLabel,
  String? deadlineLabel,
  bool withDeadline = false,
}) async {
  final title = TextEditingController(text: existing?.title ?? '');
  final detail = TextEditingController(text: existing?.detail ?? '');
  final deadline = TextEditingController(text: existing?.deadline ?? '');
  final formKey = GlobalKey<FormState>();

  final result = await showModalBottomSheet<Entry>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: Form(
        key: formKey,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(
              existing == null ? store.t('add') : store.t('edit'),
              style: BookText.headline,
            ),
            gap16,
            TextFormField(
              controller: title,
              autofocus: existing == null,
              decoration: InputDecoration(hintText: titleLabel),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? titleLabel : null,
            ),
            gap12,
            if (detailLabel != null)
              TextFormField(
                controller: detail,
                decoration: InputDecoration(hintText: detailLabel),
              ),
            if (withDeadline) ...[
              gap12,
              TextFormField(
                controller: deadline,
                decoration: InputDecoration(hintText: deadlineLabel),
              ),
            ],
            gap24,
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(sheetContext).pop(
                  Entry(
                    id: existing?.id ?? AppStore.newId(),
                    title: title.text.trim(),
                    detail: detail.text.trim(),
                    deadline: withDeadline ? deadline.text.trim() : null,
                    done: existing?.done ?? false,
                  ),
                );
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    ),
  );

  title.dispose();
  detail.dispose();
  deadline.dispose();
  return result;
}

/// 底部弹窗：编辑一门课（课程名 / 地点 / 时间）。
Future<Course?> openCourseEditor(
  BuildContext context, {
  required AppStore store,
  Course? existing,
}) async {
  final name = TextEditingController(text: existing?.name ?? '');
  final location = TextEditingController(text: existing?.location ?? '');
  final time = TextEditingController(text: existing?.time ?? '');
  final formKey = GlobalKey<FormState>();

  final result = await showModalBottomSheet<Course>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: Form(
        key: formKey,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(
              existing == null ? store.t('add') : store.t('edit'),
              style: BookText.headline,
            ),
            gap16,
            TextFormField(
              controller: name,
              autofocus: existing == null,
              decoration: InputDecoration(hintText: store.t('courseName')),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? store.t('courseName')
                  : null,
            ),
            gap12,
            TextFormField(
              controller: location,
              decoration: InputDecoration(hintText: store.t('location')),
            ),
            gap12,
            TextFormField(
              controller: time,
              decoration: InputDecoration(hintText: store.t('time')),
            ),
            gap24,
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(sheetContext).pop(
                  Course(
                    id: existing?.id ?? AppStore.newId(),
                    name: name.text.trim(),
                    location: location.text.trim(),
                    time: time.text.trim(),
                  ),
                );
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    ),
  );

  name.dispose();
  location.dispose();
  time.dispose();
  return result;
}

/// 底部弹窗：编辑一条作业（课目 / 内容 / 截止时间）。
Future<Homework?> openHomeworkEditor(
  BuildContext context, {
  required AppStore store,
  Homework? existing,
}) async {
  final subject = TextEditingController(text: existing?.subject ?? '');
  final content = TextEditingController(text: existing?.content ?? '');
  final deadline = TextEditingController(text: existing?.deadline ?? '');
  final formKey = GlobalKey<FormState>();

  final result = await showModalBottomSheet<Homework>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: Form(
        key: formKey,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(
              existing == null ? store.t('add') : store.t('edit'),
              style: BookText.headline,
            ),
            gap16,
            TextFormField(
              controller: subject,
              decoration: InputDecoration(hintText: store.t('subject')),
            ),
            gap12,
            TextFormField(
              controller: content,
              autofocus: existing == null,
              decoration: InputDecoration(hintText: store.t('content')),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? store.t('content') : null,
            ),
            gap12,
            TextFormField(
              controller: deadline,
              decoration: InputDecoration(hintText: store.t('deadline')),
            ),
            gap24,
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(sheetContext).pop(
                  Homework(
                    id: existing?.id ?? AppStore.newId(),
                    subject: subject.text.trim(),
                    content: content.text.trim(),
                    deadline: deadline.text.trim(),
                    done: existing?.done ?? false,
                  ),
                );
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    ),
  );

  subject.dispose();
  content.dispose();
  deadline.dispose();
  return result;
}
