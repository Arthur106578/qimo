import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 关于 / 开源许可页：展示应用简介与许可说明。
class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final p = BookPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(store.t('about'), style: BookText.headline)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(store.t('appTitle'), style: BookText.title),
                  gap8,
                  Text(
                    store.t('studyDesc'),
                    style: BookText.callout.copyWith(color: p.inkSoft),
                  ),
                  gap4,
                  Text(
                    store.t('workDesc'),
                    style: BookText.callout.copyWith(color: p.inkSoft),
                  ),
                ],
              ),
            ),
            gap24,
            SectionHeader(title: store.t('downloadQr')),
            gap12,
            Panel(
              child: Center(
                child: store.config.downloadUrl.trim().isEmpty
                    ? Text(
                        store.t('notSet'),
                        style: BookText.callout.copyWith(color: p.inkSoft),
                      )
                    : Column(
                        children: [
                          QrImageView(
                            data: store.config.downloadUrl.trim(),
                            version: QrVersions.auto,
                            size: 200,
                            eyeStyle: QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: p.ink,
                            ),
                          ),
                          gap12,
                          Text(
                            store.t('qrHint'),
                            style: BookText.callout.copyWith(color: p.ink),
                          ),
                          gap8,
                          Text(
                            store.config.downloadUrl.trim(),
                            style: BookText.caption.copyWith(color: p.inkSoft),
                          ),
                        ],
                      ),
              ),
            ),
            gap24,
            SectionHeader(title: store.t('license')),
            gap12,
            Panel(child: Text(store.t('licenseText'), style: BookText.body)),
          ],
        ),
      ),
    );
  }
}
