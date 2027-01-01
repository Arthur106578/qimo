import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 双模块：学习 / 工作。
enum AppMode { study, work }

/// 入口页：应用名、今日概览与模式选择。
class ModeSelectPage extends StatelessWidget {
  const ModeSelectPage({
    super.key,
    required this.store,
    required this.onSelect,
  });

  final AppStore store;
  final ValueChanged<AppMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    final localizations = MaterialLocalizations.of(context);
    return Scaffold(
      body: PageBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.t('appTitle'),
                          style: BookText.display.copyWith(color: p.ink),
                        ),
                        gap8,
                        Text(
                          localizations.formatFullDate(DateTime.now()),
                          style: BookText.caption.copyWith(color: p.inkSoft),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: p.accentWash,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: p.accent,
                      size: 23,
                    ),
                  ),
                ],
              ),
              gap24,
              _OverviewPanel(store: store),
              gap24,
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: p.accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    store.t('pickMode'),
                    style: BookText.headline.copyWith(color: p.ink),
                  ),
                ],
              ),
              gap16,
              _ModeCard(
                icon: Icons.school_rounded,
                title: store.t('study'),
                desc: store.t('studyDesc'),
                accent: p.accent,
                badge: '${store.courses.length} ${store.t('courses')}',
                delay: 0,
                onTap: () => onSelect(AppMode.study),
              ),
              gap16,
              _ModeCard(
                icon: Icons.work_rounded,
                title: store.t('work'),
                desc: store.t('workDesc'),
                accent: p.accentDeep,
                badge: '${store.workSchedules.length} ${store.t('schedule')}',
                delay: 90,
                onTap: () => onSelect(AppMode.work),
              ),
              gap24,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_done_outlined, size: 15, color: p.inkSoft),
                  const SizedBox(width: 6),
                  Text(
                    store.t('cloudSync'),
                    style: BookText.caption.copyWith(color: p.inkSoft),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 3,
                    height: 3,
                    decoration: BoxDecoration(
                      color: p.inkSoft,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Flutter',
                    style: BookText.caption.copyWith(color: p.inkSoft),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewPanel extends StatelessWidget {
  const _OverviewPanel({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Row(
        children: [
          _Stat(
            icon: Icons.menu_book_rounded,
            value: '${store.courses.length}',
            label: store.t('courses'),
            color: p.accent,
          ),
          _Divider(color: p.line),
          _Stat(
            icon: Icons.assignment_outlined,
            value: '${store.homeworks.length}',
            label: store.t('homework'),
            color: p.accentDeep,
          ),
          _Divider(color: p.line),
          _Stat(
            icon: Icons.event_note_rounded,
            value: '${store.workSchedules.length}',
            label: store.t('schedule'),
            color: p.accent,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          gap4,
          Text(
            value,
            style: BookText.title.copyWith(color: p.ink, height: 1.0),
          ),
          gap4,
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BookText.caption.copyWith(color: p.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 38, color: color);
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.accent,
    required this.badge,
    required this.delay,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String desc;
  final Color accent;
  final String badge;
  final int delay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 460 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - value)),
          child: child,
        ),
      ),
      child: Panel(
        onTap: onTap,
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent, Color.lerp(accent, Colors.black, 0.16)!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            gap16,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: BookText.title.copyWith(
                          fontSize: 20,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: p.accentWash,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badge,
                          style: BookText.caption.copyWith(
                            fontSize: 10,
                            color: p.accentDeep,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  gap8,
                  Text(
                    desc,
                    style: BookText.caption.copyWith(color: p.inkSoft),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: p.paper,
                shape: BoxShape.circle,
                border: Border.all(color: p.line),
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 17,
                color: p.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
