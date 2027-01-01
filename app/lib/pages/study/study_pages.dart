import 'package:flutter/material.dart';

import '../../model.dart';
import '../../store.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/editors.dart';
import '../../widgets/model_config_block.dart';
import '../../widgets/settings_blocks.dart';
import '../../widgets/sync_block.dart';
import '../../widgets/timetable_import.dart';
import '../about_page.dart';

/// 学习模块外壳：底部导航 课程 / 学习计划 / 我的。
class StudyShell extends StatefulWidget {
  const StudyShell({super.key, required this.store});
  final AppStore store;

  @override
  State<StudyShell> createState() => _StudyShellState();
}

class _StudyShellState extends State<StudyShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _CourseTab(store: widget.store),
      _StudyPlanTab(store: widget.store),
      _StudyProfileTab(store: widget.store),
    ];
    final titles = [
      widget.store.t('courses'),
      widget.store.t('studyPlan'),
      widget.store.t('profile'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index], style: BookText.headline)),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book_rounded),
            label: widget.store.t('courses'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.check_box_outlined),
            selectedIcon: const Icon(Icons.check_box_rounded),
            label: widget.store.t('studyPlan'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: widget.store.t('profile'),
          ),
        ],
      ),
    );
  }
}

// ---------- 课程页：课表 + 作业 ----------
class _CourseTab extends StatelessWidget {
  const _CourseTab({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        SectionHeader(
          title: store.t('timetable'),
          action: IconButton(
            tooltip: store.t('photoImport'),
            icon: Icon(
              Icons.photo_camera_outlined,
              color: BookPalette.of(context).accent,
            ),
            onPressed: () => importTimetable(context, store),
          ),
        ),
        gap8,
        Text(
          store.t('tapToImport'),
          style: BookText.caption.copyWith(
            color: BookPalette.of(context).inkSoft,
          ),
        ),
        gap16,
        if (store.courses.isEmpty)
          EmptyHint(text: store.t('noData'))
        else
          ...store.courses.map((c) => _CourseCard(course: c, store: store)),
        gap12,
        OutlinedButton.icon(
          onPressed: () => _editCourse(context, null),
          icon: const Icon(Icons.add_rounded),
          label: Text(store.t('add')),
        ),
        gap24,
        SectionHeader(title: store.t('homework')),
        gap16,
        if (store.homeworks.isEmpty)
          EmptyHint(text: store.t('noData'))
        else
          ...store.homeworks.map((hw) => _HomeworkCard(hw: hw, store: store)),
        gap12,
        OutlinedButton.icon(
          onPressed: () => _editHomework(context, null),
          icon: const Icon(Icons.add_rounded),
          label: Text(store.t('add')),
        ),
      ],
    );
  }

  Future<void> _editCourse(BuildContext context, Course? existing) async {
    final course = await openCourseEditor(
      context,
      store: store,
      existing: existing,
    );
    if (course != null) await store.upsertCourse(course);
  }

  Future<void> _editHomework(BuildContext context, Homework? existing) async {
    final hw = await openHomeworkEditor(
      context,
      store: store,
      existing: existing,
    );
    if (hw != null) await store.upsertHomework(hw);
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.store});
  final Course course;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.name,
                    style: BookText.body.copyWith(color: p.ink),
                  ),
                  gap4,
                  if (course.location.isNotEmpty)
                    Text(
                      '${store.t('location')}：${course.location}',
                      style: BookText.caption.copyWith(color: p.inkSoft),
                    ),
                  if (course.time.isNotEmpty)
                    Text(
                      '${store.t('time')}：${course.time}',
                      style: BookText.caption.copyWith(color: p.inkSoft),
                    ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.edit_outlined, size: 20, color: p.inkSoft),
              onPressed: () => openCourseEditor(
                context,
                store: store,
                existing: course,
              ).then((c) => c != null ? store.upsertCourse(c) : null),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, size: 20, color: p.danger),
              onPressed: () => store.removeCourse(course.id),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeworkCard extends StatelessWidget {
  const _HomeworkCard({required this.hw, required this.store});
  final Homework hw;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    final doneStyle = BookText.body.copyWith(
      color: p.inkSoft,
      decoration: TextDecoration.lineThrough,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: hw.done,
              onChanged: (_) => store.toggleHomework(hw.id),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (hw.subject.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: p.accentWash,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              hw.subject,
                              style: BookText.caption.copyWith(
                                color: p.accentDeep,
                              ),
                            ),
                          ),
                      ],
                    ),
                    gap4,
                    Text(
                      hw.content,
                      style: hw.done
                          ? doneStyle
                          : BookText.body.copyWith(color: p.ink),
                    ),
                    if (hw.deadline.isNotEmpty) ...[
                      gap4,
                      Row(
                        children: [
                          Icon(Icons.event_rounded, size: 14, color: p.inkSoft),
                          const SizedBox(width: 4),
                          Text(
                            '${store.t('deadline')}：${hw.deadline}',
                            style: BookText.caption.copyWith(color: p.inkSoft),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.edit_outlined, size: 20, color: p.inkSoft),
              onPressed: () => openHomeworkEditor(
                context,
                store: store,
                existing: hw,
              ).then((h) => h != null ? store.upsertHomework(h) : null),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, size: 20, color: p.danger),
              onPressed: () => store.removeHomework(hw.id),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- 学习计划页：计划 + 目标 ----------
class _StudyPlanTab extends StatelessWidget {
  const _StudyPlanTab({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        SectionHeader(title: store.t('plans')),
        gap16,
        if (store.studyPlans.isEmpty)
          EmptyHint(text: store.t('noData'))
        else
          ...store.studyPlans.map(
            (e) => EntryTile(
              entry: e,
              onToggle: () => store.toggleEntry(store.studyPlans, e.id),
              onEdit: () =>
                  openEntryEditor(
                    context,
                    store: store,
                    existing: e,
                    titleLabel: store.t('plans'),
                  ).then(
                    (v) => v != null
                        ? store.upsertEntry(store.studyPlans, v)
                        : null,
                  ),
              onDelete: () => store.removeEntry(store.studyPlans, e.id),
            ),
          ),
        gap12,
        OutlinedButton.icon(
          onPressed: () =>
              openEntryEditor(
                context,
                store: store,
                titleLabel: store.t('plans'),
              ).then(
                (v) =>
                    v != null ? store.upsertEntry(store.studyPlans, v) : null,
              ),
          icon: const Icon(Icons.add_rounded),
          label: Text(store.t('add')),
        ),
        gap24,
        SectionHeader(title: store.t('goals')),
        gap16,
        if (store.studyGoals.isEmpty)
          EmptyHint(text: store.t('noData'))
        else
          ...store.studyGoals.map(
            (e) => EntryTile(
              entry: e,
              onToggle: () => store.toggleEntry(store.studyGoals, e.id),
              onEdit: () =>
                  openEntryEditor(
                    context,
                    store: store,
                    existing: e,
                    titleLabel: store.t('goals'),
                  ).then(
                    (v) => v != null
                        ? store.upsertEntry(store.studyGoals, v)
                        : null,
                  ),
              onDelete: () => store.removeEntry(store.studyGoals, e.id),
            ),
          ),
        gap12,
        OutlinedButton.icon(
          onPressed: () =>
              openEntryEditor(
                context,
                store: store,
                titleLabel: store.t('goals'),
              ).then(
                (v) =>
                    v != null ? store.upsertEntry(store.studyGoals, v) : null,
              ),
          icon: const Icon(Icons.add_rounded),
          label: Text(store.t('add')),
        ),
      ],
    );
  }
}

// ---------- 我的（学习） ----------
class _StudyProfileTab extends StatelessWidget {
  const _StudyProfileTab({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(store.t('studyProfile'), style: BookText.title),
        gap24,
        SectionHeader(title: store.t('profile')),
        gap16,
        ProfileForm(
          store: store,
          info: store.studyProfile,
          aLabel: store.t('school'),
          bLabel: store.t('grade'),
          cLabel: store.t('name'),
        ),
        gap24,
        SectionHeader(title: store.t('appearance')),
        gap16,
        ThemeSelector(store: store),
        gap24,
        SectionHeader(title: store.t('language')),
        gap16,
        LanguageSelector(store: store),
        gap24,
        ModelConfigBlock(store: store),
        gap24,
        SyncBlock(store: store),
        gap24,
        SectionHeader(title: store.t('project')),
        gap16,
        ProjectBlock(
          store: store,
          onOpenLicense: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => AboutPage(store: store))),
        ),
      ],
    );
  }
}
