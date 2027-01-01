import 'package:flutter/material.dart';

import '../theme.dart';
import 'common.dart';

/// “我的”页顶部身份卡：头像、姓名与学校 / 单位信息。
class ProfileHero extends StatelessWidget {
  const ProfileHero({
    super.key,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.tag,
  });

  final String name;
  final String subtitle;
  final IconData icon;
  final String tag;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? ''
        : trimmed.substring(0, 1).toUpperCase();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.line),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.accentWash, p.card],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.22
                  : 0.04,
            ),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: p.accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: p.accent.withValues(alpha: 0.30),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: initial.isEmpty
                ? Icon(icon, color: Colors.white, size: 28)
                : Text(
                    initial,
                    style: BookText.title.copyWith(
                      color: Colors.white,
                      fontSize: 26,
                    ),
                  ),
          ),
          gap16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name.trim().isEmpty ? tag : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BookText.title.copyWith(
                          fontSize: 20,
                          color: p.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 96),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: p.card.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: p.line),
                        ),
                        child: Text(
                          tag,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BookText.caption.copyWith(
                            fontSize: 10,
                            color: p.accentDeep,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                gap4,
                Text(
                  subtitle.trim().isEmpty ? '—' : subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BookText.callout.copyWith(color: p.inkSoft),
                ),
              ],
            ),
          ),
          Icon(icon, color: p.accent.withValues(alpha: 0.45), size: 30),
        ],
      ),
    );
  }
}
