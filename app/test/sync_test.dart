import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:schedule_book/api/sync_api.dart';
import 'package:schedule_book/model.dart';
import 'package:schedule_book/store.dart';
import 'package:schedule_book/theme.dart';
import 'package:schedule_book/widgets/sync_block.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SyncApi', () {
    test('创建、拉取、覆盖保存的请求与解析', () async {
      final calls = <http.Request>[];
      final client = MockClient((request) async {
        calls.add(request);
        final code = request.url.queryParameters['code'];
        if (request.method == 'GET') {
          if (code == 'MISSING2') {
            return _json({'ok': false, 'error': 'not_found'}, 404);
          }
          return _json({
            'ok': true,
            'code': code,
            'updatedAt': '2027-01-01T00:00:00.000Z',
            'data': {
              'courses': [
                {'id': 'c1', 'name': '高等数学', 'location': '主楼', 'time': '周一'},
              ],
            },
          });
        }
        return _json({
          'ok': true,
          'code': code ?? 'ABC23456',
          'updatedAt': '2027-01-01T00:00:00.000Z',
        });
      });

      final api = SyncApi(baseUrl: 'http://127.0.0.1:5301/', client: client);
      final created = await api.create({'courses': <Object>[]});
      expect(created.code, 'ABC23456');
      expect(calls.first.method, 'POST');
      expect(calls.first.url.path, '/api/schedule');

      final pulled = await api.pull('abc23456');
      expect(pulled, isNotNull);
      expect(pulled!.code, 'ABC23456');
      expect(calls.last.url.queryParameters['code'], 'ABC23456');

      await api.push('ABC23456', {'courses': <Object>[]});
      expect(calls.last.method, 'POST');
      expect(calls.last.url.queryParameters['code'], 'ABC23456');

      expect(await api.pull('missing2'), isNull);
      api.dispose();
    });
  });

  group('AppStore 数据导入导出', () {
    test('导出的数据可以完整恢复到另一个 store', () async {
      SharedPreferences.setMockInitialValues({});
      final source = await AppStore.load();
      await source.upsertCourse(
        Course(id: 'c1', name: '大学物理', location: '理科楼', time: '周二 3-4 节'),
      );
      await source.upsertEntry(
        source.studyPlans,
        Entry(id: 'p1', title: '复习第一章', detail: '图书馆'),
      );

      final target = await AppStore.load();
      await target.importData(source.exportData());

      expect(target.courses.single.name, '大学物理');
      expect(target.studyPlans.single.title, '复习第一章');

      await target.importData({'courses': <Object>[]});
      expect(target.courses, isEmpty);
      expect(target.studyPlans, isEmpty);
    });
  });

  testWidgets('云端同步入口可以打开编辑弹窗', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await AppStore.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildBookTheme(Brightness.light),
        home: Scaffold(body: SyncBlock(store: store)),
      ),
    );
    expect(find.text('云端同步'), findsOneWidget);
    await tester.tap(find.text('云端同步'));
    await tester.pumpAndSettle();
    expect(find.text('同步服务地址'), findsOneWidget);
    expect(find.text('生成同步码'), findsOneWidget);
  });
}
