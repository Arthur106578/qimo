import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 双模块：学习 / 工作。
enum AppMode { study, work }

/// 入口页：应用名 + 模式选择（学习 / 工作）。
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
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
          children: [
            Text(
              store.t('appTitle'),
              style: BookText.display.copyWith(color: p.ink),
            ),
            gap8,
            Text(
              store.t('pickMode'),
              style: BookText.callout.copyWith(color: p.inkSoft),
            ),
            gap32,
            _ModeCard(
              icon: Icons.school_rounded,
              title: store.t('study'),
              desc: store.t('studyDesc'),
              accent: p.accent,
              onTap: () => onSelect(AppMode.study),
            ),
            gap16,
            _ModeCard(
              icon: Icons.work_rounded,
              title: store.t('work'),
              desc: store.t('workDesc'),
              accent: p.accentDeep,
              onTap: () => onSelect(AppMode.work),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String desc;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: p.accentWash,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: accent, size: 28),
          ),
          gap16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: BookText.headline.copyWith(color: p.ink)),
                gap4,
                Text(desc, style: BookText.caption.copyWith(color: p.inkSoft)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: p.inkSoft),
        ],
      ),
    );
  }
}
