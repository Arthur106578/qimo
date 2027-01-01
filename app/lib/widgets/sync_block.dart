import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/sync_api.dart';
import '../config/sync_config.dart';
import '../store.dart';
import '../theme.dart';
import 'common.dart';

/// 云端同步入口：显示同步码状态，点开后可生成同步码、上传或下载。
///
/// 参照案例的“客户端-服务器”结构：数据仍以本机为主，云端只保存
/// 一份带同步码的 JSON 快照，换设备时输入同一个同步码即可恢复。
class SyncBlock extends StatelessWidget {
  const SyncBlock({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    final config = store.syncConfig;
    return Panel(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(Icons.cloud_sync_outlined, color: p.accent),
        title: Text(store.t('cloudSync')),
        subtitle: Text(
          config.hasCode
              ? '${store.t('syncCode')}：${config.code}'
              : store.t('syncNoCode'),
          style: BookText.caption.copyWith(color: p.inkSoft),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: p.inkSoft),
        onTap: () => _open(context),
      ),
    );
  }

  void _open(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SyncEditor(store: store),
    );
  }
}

class _SyncEditor extends StatefulWidget {
  const _SyncEditor({required this.store});
  final AppStore store;

  @override
  State<_SyncEditor> createState() => _SyncEditorState();
}

class _SyncEditorState extends State<_SyncEditor> {
  late final TextEditingController _base;
  late final TextEditingController _code;
  bool _busy = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    final c = widget.store.syncConfig;
    _base = TextEditingController(text: c.baseUrl);
    _code = TextEditingController(text: c.code);
    _code.addListener(_onCodeChanged);
  }

  void _onCodeChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _code.removeListener(_onCodeChanged);
    _base.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _saveConfig() async {
    await widget.store.saveSyncConfig(
      widget.store.syncConfig.copyWith(
        baseUrl: _base.text.trim(),
        code: _code.text.trim().toUpperCase(),
      ),
    );
  }

  Future<void> _run(
    Future<SyncSnapshot> Function() action,
    String doneKey,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = '';
    });
    try {
      final snapshot = await action();
      if (!mounted) return;
      setState(() {
        _code.text = snapshot.code;
        _status = widget.store
            .t(doneKey)
            .replaceAll('{c}', snapshot.code)
            .replaceAll('{t}', _formatTime(snapshot.updatedAt));
      });
    } on SyncException catch (e) {
      if (!mounted) return;
      setState(() => _status = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = '${widget.store.t('syncFail')}：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    await _saveConfig();
    await _run(() => widget.store.createCloud(), 'syncCreated');
  }

  Future<void> _upload() async {
    final hasCode = _code.text.trim().isNotEmpty;
    if (hasCode && !await _confirm('syncConfirmUpload')) return;
    await _saveConfig();
    if (_code.text.trim().isEmpty) {
      await _run(() => widget.store.createCloud(), 'syncCreated');
    } else {
      await _run(() => widget.store.pushCloud(), 'syncUploaded');
    }
  }

  Future<void> _download() async {
    if (_code.text.trim().isEmpty) {
      setState(() => _status = widget.store.t('syncNeedCode'));
      return;
    }
    if (!await _confirm('syncConfirmDownload')) return;
    await _saveConfig();
    await _run(() => widget.store.pullCloud(), 'syncDownloaded');
  }

  Future<bool> _confirm(String key) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(widget.store.t(key)),
        content: Text(widget.store.t('syncOverwriteHint')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(widget.store.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(widget.store.t('confirm')),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(widget.store.t('cloudSync'), style: BookText.headline),
          gap4,
          Text(
            widget.store.t('syncHint'),
            style: BookText.callout.copyWith(color: p.inkSoft),
          ),
          gap16,
          TextField(
            controller: _base,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: widget.store.t('syncServer'),
              hintText: SyncConfig.kDefaultBaseUrl,
            ),
          ),
          gap4,
          Text(
            widget.store.t('syncServerHint'),
            style: BookText.caption.copyWith(color: p.inkSoft),
          ),
          gap12,
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                    LengthLimitingTextInputFormatter(12),
                  ],
                  decoration: InputDecoration(
                    labelText: widget.store.t('syncCode'),
                    hintText: 'ABCD2345',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: widget.store.t('syncCopy'),
                onPressed: () async {
                  if (_code.text.trim().isEmpty) return;
                  await Clipboard.setData(
                    ClipboardData(text: _code.text.trim()),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(widget.store.t('syncCopied'))),
                  );
                },
                icon: const Icon(Icons.copy_rounded),
              ),
            ],
          ),
          gap8,
          Text(
            widget.store.t('syncCodeHint'),
            style: BookText.caption.copyWith(color: p.inkSoft),
          ),
          gap16,
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _create,
                icon: const Icon(Icons.qr_code_2_rounded),
                label: Text(widget.store.t('syncCreate')),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _upload,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(widget.store.t('syncUpload')),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _download,
                icon: const Icon(Icons.cloud_download_outlined),
                label: Text(widget.store.t('syncDownload')),
              ),
            ],
          ),
          if (_busy) ...[gap16, const LinearProgressIndicator()],
          if (_status.isNotEmpty) ...[
            gap16,
            Panel(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _status.contains('失败') ||
                            _status.contains('没有') ||
                            _status.contains('不对')
                        ? Icons.error_outline_rounded
                        : Icons.check_circle_outline_rounded,
                    color:
                        _status.contains('失败') ||
                            _status.contains('没有') ||
                            _status.contains('不对')
                        ? Colors.redAccent
                        : p.accent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _status,
                      style: BookText.callout.copyWith(color: p.ink),
                    ),
                  ),
                ],
              ),
            ),
          ],
          gap16,
          Text(
            widget.store.t('syncSecurity'),
            style: BookText.caption.copyWith(color: p.inkSoft),
          ),
          gap24,
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(widget.store.t('close')),
          ),
        ],
      ),
    );
  }

  static String _formatTime(String iso) {
    if (iso.isEmpty) return '-';
    final date = DateTime.tryParse(iso)?.toLocal();
    if (date == null) return iso;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}
