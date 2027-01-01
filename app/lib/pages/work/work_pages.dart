import 'package:flutter/material.dart';

import '../../store.dart';
import '../../theme.dart';
import '../../widgets/book_nav_bar.dart';
import '../../widgets/common.dart';
import '../../widgets/editors.dart';
import '../../widgets/profile_hero.dart';
import '../../widgets/model_config_block.dart';
import '../../widgets/settings_blocks.dart';
import '../../widgets/sync_block.dart';
import '../about_page.dart';

/// 工作模块外壳：底部导航 日程 / 规划 / 我的。
class WorkShell extends StatefulWidget {
  const WorkShell({super.key, required this.store});
  final AppStore store;

  @override
  State<WorkShell> createState() => _WorkShellState();
}

class _WorkShellState extends State<WorkShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _ScheduleTab(store: widget.store),
      _WorkPlanTab(store: widget.store),
      _WorkProfileTab(store: widget.store),
    ];
    final titles = [
      widget.store.t('schedule'),
      widget.store.t('workPlan'),
      widget.store.t('profile'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index], style: BookText.headline)),
      body: PageBackdrop(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.025, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
        ),
      ),
      bottomNavigationBar: BookNavBar(
        selectedIndex: _index,
        onSelected: (i) => setState(() => _index = i),
        items: [
          BookNavItem(
            icon: Icons.event_note_outlined,
            activeIcon: Icons.event_note_rounded,
            label: widget.store.t('schedule'),
          ),
          BookNavItem(
            icon: Icons.track_changes_outlined,
            activeIcon: Icons.track_changes_rounded,
            label: widget.store.t('workPlan'),
          ),
          BookNavItem(
            icon: Icons.business_center_outlined,
            activeIcon: Icons.business_center_rounded,
            label: widget.store.t('profile'),
          ),
        ],
      ),
    );
  }
}

// ---------- 日程页：日程安排 + 工作任务 ----------
class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        SectionHeader(title: store.t('schedule')),
        gap16,
        if (store.workSchedules.isEmpty)
          EmptyHint(text: store.t('noData'), icon: Icons.event_note_outlined)
        else
          ...store.workSchedules.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EntryTile(
                entry: e,
                showDone: false,
                detailLabel: '${store.t('location')}：',
                deadlineLabel: '${store.t('time')}：',
                onToggle: () {},
                onEdit: () =>
                    openEntryEditor(
                      context,
                      store: store,
                      existing: e,
                      titleLabel: store.t('content'),
                      detailLabel: store.t('location'),
                      deadlineLabel: store.t('time'),
                      withDeadline: true,
                    ).then(
                      (v) => v != null
                          ? store.upsertEntry(store.workSchedules, v)
                          : null,
                    ),
                onDelete: () => store.removeEntry(store.workSchedules, e.id),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () =>
              openEntryEditor(
                context,
                store: store,
                titleLabel: store.t('content'),
                detailLabel: store.t('location'),
                deadlineLabel: store.t('time'),
                withDeadline: true,
              ).then(
                (v) => v != null
                    ? store.upsertEntry(store.workSchedules, v)
                    : null,
              ),
          icon: const Icon(Icons.add_rounded),
          label: Text(store.t('add')),
        ),
        gap24,
        SectionHeader(title: store.t('workTask')),
        gap16,
        if (store.workTasks.isEmpty)
          EmptyHint(text: store.t('noData'), icon: Icons.task_alt_outlined)
        else
          ...store.workTasks.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EntryTile(
                entry: e,
                detailLabel: '${store.t('progress')}：',
                deadlineLabel: '${store.t('deadline')}：',
                onToggle: () => store.toggleEntry(store.workTasks, e.id),
                onEdit: () =>
                    openEntryEditor(
                      context,
                      store: store,
                      existing: e,
                      titleLabel: store.t('content'),
                      detailLabel: store.t('progress'),
                      deadlineLabel: store.t('deadline'),
                      withDeadline: true,
                    ).then(
                      (v) => v != null
                          ? store.upsertEntry(store.workTasks, v)
                          : null,
                    ),
                onDelete: () => store.removeEntry(store.workTasks, e.id),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () =>
              openEntryEditor(
                context,
                store: store,
                titleLabel: store.t('content'),
                detailLabel: store.t('progress'),
                deadlineLabel: store.t('deadline'),
                withDeadline: true,
              ).then(
                (v) => v != null ? store.upsertEntry(store.workTasks, v) : null,
              ),
          icon: const Icon(Icons.add_rounded),
          label: Text(store.t('add')),
        ),
      ],
    );
  }
}

// ---------- 规划页：目标 + 计划 ----------
class _WorkPlanTab extends StatelessWidget {
  const _WorkPlanTab({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        SectionHeader(title: store.t('goals')),
        gap16,
        if (store.workGoals.isEmpty)
          EmptyHint(text: store.t('noData'), icon: Icons.flag_outlined)
        else
          ...store.workGoals.map(
            (e) => EntryTile(
              entry: e,
              onToggle: () => store.toggleEntry(store.workGoals, e.id),
              onEdit: () =>
                  openEntryEditor(
                    context,
                    store: store,
                    existing: e,
                    titleLabel: store.t('goals'),
                  ).then(
                    (v) => v != null
                        ? store.upsertEntry(store.workGoals, v)
                        : null,
                  ),
              onDelete: () => store.removeEntry(store.workGoals, e.id),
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
                (v) => v != null ? store.upsertEntry(store.workGoals, v) : null,
              ),
          icon: const Icon(Icons.add_rounded),
          label: Text(store.t('add')),
        ),
        gap24,
        SectionHeader(title: store.t('plans')),
        gap16,
        if (store.workPlans.isEmpty)
          EmptyHint(text: store.t('noData'), icon: Icons.checklist_rounded)
        else
          ...store.workPlans.map(
            (e) => EntryTile(
              entry: e,
              onToggle: () => store.toggleEntry(store.workPlans, e.id),
              onEdit: () =>
                  openEntryEditor(
                    context,
                    store: store,
                    existing: e,
                    titleLabel: store.t('plans'),
                  ).then(
                    (v) => v != null
                        ? store.upsertEntry(store.workPlans, v)
                        : null,
                  ),
              onDelete: () => store.removeEntry(store.workPlans, e.id),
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
                (v) => v != null ? store.upsertEntry(store.workPlans, v) : null,
              ),
          icon: const Icon(Icons.add_rounded),
          label: Text(store.t('add')),
        ),
      ],
    );
  }
}

// ---------- 我的（工作） ----------
class _WorkProfileTab extends StatelessWidget {
  const _WorkProfileTab({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        ProfileHero(
          name: store.workProfile.c,
          subtitle: [
            store.workProfile.a,
            store.workProfile.b,
          ].where((e) => e.trim().isNotEmpty).join(' · '),
          icon: Icons.business_center_rounded,
          tag: store.t('workProfile'),
        ),
        gap24,
        SectionHeader(title: store.t('profile')),
        gap16,
        ProfileForm(
          store: store,
          info: store.workProfile,
          aLabel: store.t('company'),
          bLabel: store.t('role'),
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
