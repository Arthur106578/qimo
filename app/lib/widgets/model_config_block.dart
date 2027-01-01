import 'package:flutter/material.dart';

import '../config/settings.dart';
import '../store.dart';
import '../theme.dart';
import 'common.dart';

/// 模型 / 下载配置入口：列表项显示配置状态，点击打开编辑弹窗。
class ModelConfigBlock extends StatelessWidget {
  const ModelConfigBlock({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    final ready = store.config.isReady;
    return Panel(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(Icons.travel_explore_rounded, color: p.accent),
        title: Text(store.t('apiConfig')),
        subtitle: Text(
          ready ? store.t('configured') : store.t('needConfig'),
          style: BookText.caption.copyWith(color: p.inkSoft),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: p.inkSoft),
        onTap: () => _openEditor(context),
      ),
    );
  }

  void _openEditor(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _ConfigEditor(store: store),
    );
  }
}

class _ConfigEditor extends StatefulWidget {
  const _ConfigEditor({required this.store});
  final AppStore store;

  @override
  State<_ConfigEditor> createState() => _ConfigEditorState();
}

class _ConfigEditorState extends State<_ConfigEditor> {
  late final TextEditingController _baseUrl;
  late final TextEditingController _apiKey;
  late final TextEditingController _visionModel;
  late final TextEditingController _downloadUrl;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    final c = widget.store.config;
    _baseUrl = TextEditingController(text: c.baseUrl);
    _apiKey = TextEditingController(text: c.apiKey);
    _visionModel = TextEditingController(text: c.visionModel);
    _downloadUrl = TextEditingController(text: c.downloadUrl);
  }

  @override
  void dispose() {
    _baseUrl.dispose();
    _apiKey.dispose();
    _visionModel.dispose();
    _downloadUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(widget.store.t('apiConfig'), style: BookText.headline),
          gap16,
          TextField(
            controller: _baseUrl,
            decoration: InputDecoration(hintText: widget.store.t('baseUrl')),
          ),
          gap12,
          TextField(
            controller: _apiKey,
            obscureText: _obscure,
            decoration: InputDecoration(
              hintText: widget.store.t('apiKey'),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          gap12,
          TextField(
            controller: _visionModel,
            decoration: InputDecoration(
              hintText: widget.store.t('visionModel'),
            ),
          ),
          gap12,
          TextField(
            controller: _downloadUrl,
            decoration: InputDecoration(
              hintText: widget.store.t('downloadUrl'),
            ),
          ),
          gap24,
          FilledButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await widget.store.saveConfig(
                ModelConfig(
                  baseUrl: _baseUrl.text,
                  apiKey: _apiKey.text,
                  visionModel: _visionModel.text,
                  downloadUrl: _downloadUrl.text,
                ),
              );
              navigator.pop();
            },
            child: Text(widget.store.t('save')),
          ),
        ],
      ),
    );
  }
}
