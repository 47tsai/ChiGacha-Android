import 'dart:io';

import 'package:chigacha_android/global_state.dart';
import 'package:chigacha_android/theme.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:get/get.dart' hide Trans; // Trans 的 tr getter 與 easy_localization 的 tr() 衝突
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'logic.dart';

class InfoPage extends StatelessWidget {
  InfoPage({super.key});

  final logic = Get.put(InfoLogic());

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
        color: ChiColors.canvas,
        child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "ChiGacha",
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            "info.description".tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 20),
          const Text(
            "Version: ${GlobalState.version}",
            style: TextStyle(fontSize: 15, color: ChiColors.accent),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => _open("https://gacha.chi.qzz.io"),
            child: const Text("https://gacha.chi.qzz.io"),
          ),
          const SizedBox(height: 20),
          // 上游授權標示（AGPL-3.0）：抓連結核心 fork 自 4o3F/Ascent
          Text(
            "info.credit".tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: ChiColors.textMuted),
          ),
          TextButton(
            onPressed: () => _open("https://github.com/4o3F/Ascent"),
            child: const Text("https://github.com/4o3F/Ascent"),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text("settings.disable_auto_detect_port").tr(),
              Obx(() => Switch(
                  value: GlobalState.disableAutoDetectPort.value,
                  onChanged: (bool value) async {
                    var dataDir = await getApplicationDocumentsDirectory();
                    GlobalState.disableAutoDetectPort.value = value;
                    if (value) {
                      File("${dataDir.path}/disableAutoDetectPort")
                          .createSync();
                    } else {
                      File("${dataDir.path}/disableAutoDetectPort").deleteSync();
                    }
                  }))
            ],
          )
        ],
      ),
    ));
  }
}
