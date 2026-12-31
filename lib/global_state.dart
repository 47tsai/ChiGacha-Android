import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:chigacha_android/theme.dart';
import 'package:chigacha_android/utils/root.dart';
import 'package:flutter/material.dart' show Brightness, ThemeMode;
import 'package:shizuku_api/shizuku_api.dart';

class GlobalState {
  static const version = "0.1.7";

  static const platform = MethodChannel('io.qzz.chi.gacha/main');
  // 目前分頁：0 紀錄／1 抓連結／2 配對／3 資訊。
  // 分頁用 IndexedStack 保活切換，不走路由（路由銷毀 WebView 平台視圖會全黑）。
  static RxInt currentTab = 0.obs;
  static late final Directory dataDir;
  static const String localizationAssetPath = "assets/translations";
  static Rx<bool> hasCert = false.obs;
  static Rx<bool> rootEnabled = false.obs;
  static Rx<bool> shizukuEnabled = false.obs;
  static StreamSubscription? intentSubscription;
  static String? locale;
  static Rx<bool> disableAutoDetectPort = false.obs;

  // 主題模式（跟隨系統／淺色／深色），與網站 localStorage chi-theme-mode 同步。
  // 持久化比照 disableAutoDetectPort：dataDir 底下一個小檔案，不新增加相依。
  static Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  /// 目前實際亮度：system 看平台，其餘照模式。
  static Brightness get effectiveBrightness => switch (themeMode.value) {
        ThemeMode.light => Brightness.light,
        ThemeMode.dark => Brightness.dark,
        ThemeMode.system =>
          PlatformDispatcher.instance.platformBrightness,
      };

  /// 系統本身的亮度（不看模式）：注入網站 chi-theme-system-effective 用，
  /// 網站 mode=system 時以此為準，不問 WebView 的 matchMedia。
  static Brightness get systemBrightness =>
      PlatformDispatcher.instance.platformBrightness;

  static ChiPalette get effectivePalette =>
      ChiPalette.of(effectiveBrightness);

  /// 設定主題模式並持久化。同步到網站由 RecordsLogic.applyThemeMode 負責。
  static void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    try {
      File("${dataDir.path}/themeMode")
          .writeAsStringSync(themeModeName(mode));
    } catch (_) {
      // 寫檔失敗只影響下次啟動的預設，不擋本次切換
    }
  }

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

    final themeFile = File("${dataDir.path}/themeMode");
    if (themeFile.existsSync()) {
      themeMode.value = parseThemeMode(themeFile.readAsStringSync().trim());
    }

    rootEnabled.value = await Root.isRooted();
    final shizukuApiPlugin = ShizukuApi();
    if ((await shizukuApiPlugin.pingBinder() ?? false) &&
        (await shizukuApiPlugin.checkPermission() ?? false) &&
        (await shizukuApiPlugin.requestPermission() ?? false)) {
      shizukuEnabled.value = true;
    }
  }
}
