/// 应用里用到的几类数据条目。字段对照设计图：
///
/// - [Course] 课表：课程名、上课地点、上课时间。
/// - [Homework] 作业：课目、作业内容、截止时间、是否完成。
/// - [Entry] 通用条目：计划 / 目标 / 日程 / 工作任务复用，
///   [detail] 存附加信息（地点、进度、备注），[deadline] 存截止时间。
class Course {
  Course({
    required this.id,
    required this.name,
    required this.location,
    required this.time,
  });

  String id;
  String name;
  String location;
  String time;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'time': time,
      };

  factory Course.fromJson(Map<String, dynamic> j) => Course(
        id: j['id'] as String,
        name: (j['name'] ?? '') as String,
        location: (j['location'] ?? '') as String,
        time: (j['time'] ?? '') as String,
      );
}

class Homework {
  Homework({
    required this.id,
    required this.subject,
    required this.content,
    required this.deadline,
    this.done = false,
  });

  String id;
  String subject;
  String content;
  String deadline;
  bool done;

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'content': content,
        'deadline': deadline,
        'done': done,
      };

  factory Homework.fromJson(Map<String, dynamic> j) => Homework(
        id: j['id'] as String,
        subject: (j['subject'] ?? '') as String,
        content: (j['content'] ?? '') as String,
        deadline: (j['deadline'] ?? '') as String,
        done: (j['done'] ?? false) as bool,
      );
}

class Entry {
  Entry({
    required this.id,
    required this.title,
    this.detail = '',
    this.deadline,
    this.done = false,
  });

  String id;
  String title;
  String detail;
  String? deadline;
  bool done;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'detail': detail,
        'deadline': deadline,
        'done': done,
      };

  factory Entry.fromJson(Map<String, dynamic> j) => Entry(
        id: j['id'] as String,
        title: (j['title'] ?? '') as String,
        detail: (j['detail'] ?? '') as String,
        deadline: j['deadline'] as String?,
        done: (j['done'] ?? false) as bool,
      );
}

/// 个人基本信息：学习侧与工作侧各一份。
class ProfileInfo {
  ProfileInfo({this.a = '', this.b = '', this.c = ''});

  /// 学习侧：学校 / 年级 / 姓名；工作侧：公司单位 / 职务 / 姓名。
  String a;
  String b;
  String c;

  Map<String, dynamic> toJson() => {'a': a, 'b': b, 'c': c};

  factory ProfileInfo.fromJson(Map<String, dynamic> j) => ProfileInfo(
        a: (j['a'] ?? '') as String,
        b: (j['b'] ?? '') as String,
        c: (j['c'] ?? '') as String,
      );
}
