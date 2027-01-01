import 'package:flutter/material.dart';

import '../model.dart';
import '../store.dart';
import '../theme.dart';
import 'common.dart';

/// 个人信息表单：学习侧（学校/年级/姓名）与工作侧（公司/职务/姓名）复用。
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.store,
    required this.info,
    required this.aLabel,
    required this.bLabel,
    required this.cLabel,
  });

  final AppStore store;
  final ProfileInfo info;
  final String aLabel;
  final String bLabel;
  final String cLabel;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final TextEditingController _a;
  late final TextEditingController _b;
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _a = TextEditingController(text: widget.info.a);
    _b = TextEditingController(text: widget.info.b);
    _c = TextEditingController(text: widget.info.c);
  }

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _a,
          decoration: InputDecoration(hintText: widget.aLabel),
        ),
        gap12,
        TextField(
          controller: _b,
          decoration: InputDecoration(hintText: widget.bLabel),
        ),
        gap12,
        TextField(
          controller: _c,
          decoration: InputDecoration(hintText: widget.cLabel),
        ),
        gap16,
        FilledButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await widget.store.saveProfile(
              widget.info,
              _a.text,
              _b.text,
              _c.text,
            );
            if (!mounted) return;
            messenger.showSnackBar(
              SnackBar(content: Text(widget.store.t('save'))),
            );
          },
          child: Text(widget.store.t('save')),
        ),
      ],
    );
  }
}

/// 外观选择：浅色 / 深色 / 跟随系统。
class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final options = [
      (ThemeMode.light, store.t('light'), Icons.light_mode_rounded),
      (ThemeMode.dark, store.t('dark'), Icons.dark_mode_rounded),
      (ThemeMode.system, store.t('system'), Icons.brightness_auto_rounded),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (mode, label, icon) in options)
          ChoiceChip(
            selected: store.themeMode == mode,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18),
                const SizedBox(width: 6),
                Text(label),
              ],
            ),
            onSelected: (_) => store.setThemeMode(mode),
          ),
      ],
    );
  }
}

/// 语言选择：中文 / 马来语。
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final options = [
      (const Locale('zh'), store.t('chinese')),
      (const Locale('ms'), store.t('malay')),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (locale, label) in options)
          ChoiceChip(
            selected: store.locale == locale,
            label: Text(label),
            onSelected: (_) => store.setLocale(locale),
          ),
      ],
    );
  }
}

/// 项目区：源代码入口、开源许可入口。
class ProjectBlock extends StatelessWidget {
  const ProjectBlock({
    super.key,
    required this.store,
    required this.onOpenLicense,
  });
  final AppStore store;
  final VoidCallback onOpenLicense;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.code_rounded, color: p.accent),
            title: Text(store.t('sourceCode')),
            trailing: Icon(Icons.chevron_right_rounded, color: p.inkSoft),
            onTap: () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(store.t('sourceCode'))));
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.badge_outlined, color: p.accent),
            title: Text(store.t('license')),
            trailing: Icon(Icons.chevron_right_rounded, color: p.inkSoft),
            onTap: onOpenLicense,
          ),
        ],
      ),
    );
  }
}
