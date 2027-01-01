import 'package:flutter/material.dart';

import '../model.dart';
import '../theme.dart';

// ---- 间距 ----
const gap4 = SizedBox(height: 4);
const gap8 = SizedBox(height: 8);
const gap12 = SizedBox(height: 12);
const gap16 = SizedBox(height: 16);
const gap24 = SizedBox(height: 24);
const gap32 = SizedBox(height: 32);

/// 页面背景：纸面底色 + 两团很淡的强调色光晕，避免大面积纯色发空。
class PageBackdrop extends StatelessWidget {
  const PageBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: -140,
          right: -100,
          child: IgnorePointer(
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    p.accentWash.withValues(alpha: dark ? 0.55 : 0.8),
                    p.paper.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -180,
          left: -120,
          child: IgnorePointer(
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    p.accent.withValues(alpha: dark ? 0.10 : 0.06),
                    p.paper.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// 卡片容器：白底、圆角、细描边与轻阴影。
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.radius = 18,
  });

  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: borderRadius,
        border: Border.all(color: p.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.22 : 0.045),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// 区块标题：左侧加粗小标题，右侧可选操作按钮。
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: p.accent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: BookText.headline.copyWith(color: p.ink)),
              if (subtitle != null) ...[
                gap4,
                Text(
                  subtitle!,
                  style: BookText.caption.copyWith(color: p.inkSoft),
                ),
              ],
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

/// 空列表提示：柔和图标 + 一句话 + 可选补充说明。
class EmptyHint extends StatelessWidget {
  const EmptyHint({
    super.key,
    required this.text,
    this.icon = Icons.inbox_outlined,
    this.subtitle,
  });

  final String text;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: p.accentWash.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: p.accent, size: 26),
            ),
            gap12,
            Text(
              text,
              style: BookText.callout.copyWith(color: p.inkSoft),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              gap4,
              Text(
                subtitle!,
                style: BookText.caption.copyWith(color: p.inkSoft),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 通用条目卡片：计划 / 目标 / 日程 / 任务复用。
///
/// [showDone] 是否显示完成勾选框；[detailLabel]、[deadlineLabel]
/// 决定附加行的展示文案。
class EntryTile extends StatelessWidget {
  const EntryTile({
    super.key,
    required this.entry,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    this.showDone = true,
    this.detailLabel,
    this.deadlineLabel,
  });

  final Entry entry;
  final bool showDone;
  final String? detailLabel;
  final String? deadlineLabel;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    final doneStyle = BookText.body.copyWith(
      color: p.inkSoft,
      decoration: TextDecoration.lineThrough,
    );
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDone)
            Checkbox(
              value: entry.done,
              onChanged: (_) => onToggle(),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Icon(Icons.label_outline, size: 20, color: p.inkSoft),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    style: entry.done
                        ? doneStyle
                        : BookText.body.copyWith(color: p.ink),
                  ),
                  if (entry.detail.isNotEmpty) ...[
                    gap4,
                    Text(
                      '${detailLabel ?? ''}${entry.detail}',
                      style: BookText.caption.copyWith(color: p.inkSoft),
                    ),
                  ],
                  if (entry.deadline != null && entry.deadline!.isNotEmpty) ...[
                    gap4,
                    Row(
                      children: [
                        Icon(Icons.event_rounded, size: 14, color: p.inkSoft),
                        const SizedBox(width: 4),
                        Text(
                          '${deadlineLabel ?? ''}${entry.deadline}',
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
            tooltip: 'edit',
            icon: Icon(Icons.edit_outlined, size: 20, color: p.inkSoft),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'delete',
            icon: Icon(Icons.delete_outline, size: 20, color: p.danger),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
