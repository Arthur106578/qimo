import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_book/model.dart';

void main() {
  test('Entry JSON 往返一致', () {
    final entry = Entry(
      id: 'x1',
      title: '完成实验报告',
      detail: '图书馆',
      deadline: '周五 18:00',
      done: true,
    );
    final restored = Entry.fromJson(entry.toJson());
    expect(restored.id, entry.id);
    expect(restored.title, entry.title);
    expect(restored.detail, entry.detail);
    expect(restored.deadline, entry.deadline);
    expect(restored.done, entry.done);
  });

  test('Course / Homework / ProfileInfo JSON 往返一致', () {
    final course = Course(
      id: 'c1',
      name: '高数',
      location: '主楼 301',
      time: '周一 1-2 节',
    );
    expect(Course.fromJson(course.toJson()).name, '高数');

    final hw = Homework(
      id: 'h1',
      subject: '物理',
      content: '习题 3 页',
      deadline: '周四',
    );
    expect(Homework.fromJson(hw.toJson()).content, '习题 3 页');

    final profile = ProfileInfo(a: '云大', b: '大一', c: '张三');
    expect(ProfileInfo.fromJson(profile.toJson()).c, '张三');
  });
}
