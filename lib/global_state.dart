import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:chigacha_android/utils/root.dart';
import 'package:shizuku_api/shizuku_api.dart';

class GlobalState {
  static const version = "0.1.0";

  static const platform = MethodChannel('io.qzz.chi.gacha/main');
  static Rx<String> currentRoute = "/records".obs;
  static late final Directory dataDir;
  static const String localizationAssetPath = "assets/translations";
  static Rx<bool> hasCert = false.obs;
  static Rx<bool> rootEnabled = false.obs;
  static Rx<bool> shizukuEnabled = false.obs;
  static StreamSubscription? intentSubscription;
  static String? locale;
  static Rx<bool> disableAutoDetectPort = false.obs;

  // 繁中為預設（fallbackLocale 取第一個）；其餘沿用上游語言包
  static const List<Locale> supportedLocale = [
    Locale('zh', 'TW'),
    Locale('en', 'US'),
    Locale('zh', 'CN'),
    Locale('ru', 'RU'),
  ];

  static Future<void> init() async {
    dataDir = await getApplicationDocumentsDirectory();
    hasCert.value = File("${dataDir.path}/cert.pem").existsSync();
    if (kDebugMode) {
      print("Data directory: ${dataDir.path}");
    }

    disableAutoDetectPort.value =
        File("${dataDir.path}/disableAutoDetectPort").existsSync();

    rootEnabled.value = await Root.isRooted();
    final _shizukuApiPlugin = ShizukuApi();
    if ((await _shizukuApiPlugin.pingBinder() ?? false) &&
        (await _shizukuApiPlugin.checkPermission() ?? false) &&
        (await _shizukuApiPlugin.requestPermission() ?? false)) {
      shizukuEnabled.value = true;
    }
  }
}
