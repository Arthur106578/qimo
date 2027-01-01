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

/// 卡片容器：白底、圆角、细线描边。
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding, this.onTap});
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.line),
          ),
          child: child,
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

/// 空列表提示。
class EmptyHint extends StatelessWidget {
  const EmptyHint({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          text,
          style: BookText.callout.copyWith(color: p.inkSoft),
          textAlign: TextAlign.center,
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
