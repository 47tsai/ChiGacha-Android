import 'dart:io';

import 'package:chigacha_android/global_state.dart';
import 'package:chigacha_android/native/frb_generated.dart';
import 'package:chigacha_android/pages/connect/view.dart';
import 'package:chigacha_android/pages/info/view.dart';
import 'package:chigacha_android/pages/pair/view.dart';
import 'package:chigacha_android/pages/records/logic.dart';
import 'package:chigacha_android/pages/records/view.dart';
import 'package:chigacha_android/theme.dart';
import 'package:chigacha_android/utils/link_import.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:get/get.dart';
import 'package:receive_intent/receive_intent.dart' as intent;
import 'package:uri_to_file/uri_to_file.dart';
import 'components/bottom_navigation_bar/view.dart';

import 'native/api/api.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load localizations
  await EasyLocalization.ensureInitialized();

  await RustLib.init();
  // Set some final global data
  await GlobalState.init();

  FlutterForegroundTask.initCommunicationPort();
  runApp(
    WithForegroundTask(
      child: EasyLocalization(
        supportedLocales: GlobalState.supportedLocale,
        path: GlobalState.localizationAssetPath,
        fallbackLocale: GlobalState.supportedLocale[0],
        child: const ChiGachaApp(),
      ),
    ),
  );
}

class ChiGachaApp extends StatefulWidget {
  const ChiGachaApp({super.key});

  @override
  State<ChiGachaApp> createState() => _ChiGachaAppState();
}

class _ChiGachaAppState extends State<ChiGachaApp>
    with WidgetsBindingObserver {
  // 四個分頁只建立一次，IndexedStack 保活：
  // 路由切換會銷毀紀錄頁的 WebView 平台視圖，切回來全黑跑不出來。
  final List<Widget> _pages = [
    const RecordsPage(),
    ConnectPage(),
    PairPage(),
    InfoPage(),
  ];

  @override
  void initState() {
    super.initState();
    initReceiveIntent();
    initLogger();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 系統深淺色改變時（模式＝跟隨系統）重繪外殼與狀態列
  @override
  void didChangePlatformBrightness() {
    setState(() {});
    // 網站亮度由 App 注入，系統切換時同步更新 WebView
    RecordsLogic.instance.applyThemeMode(GlobalState.themeMode.value);
  }

  /// 系統分享進來的 log 檔案：撈出抽卡連結後走自動匯入。
  Future<void> _handleSharedFile(intent.Intent? receivedIntent) async {
    if (receivedIntent == null || receivedIntent.action == null) return;
    if (receivedIntent.action != "android.intent.action.SEND" ||
        receivedIntent.extra == null) {
      return;
    }
    File file =
        await toFile(receivedIntent.extra?["android.intent.extra.STREAM"]);
    String path = file.path;
    String link = await doFilter(filePath: path);
    file.deleteSync();
    if (link.isNotEmpty) {
      handleCapturedLink(link);
    }
  }

  Future<void> initReceiveIntent() async {
    try {
      await _handleSharedFile(await intent.ReceiveIntent.getInitialIntent());
    } on PlatformException {
      // 分享檔案讀取失敗就略過，不打擾使用者
    }

    GlobalState.intentSubscription ??= intent.ReceiveIntent.receivedIntentStream
        .listen((intent.Intent? receivedIntent) async {
      try {
        await _handleSharedFile(receivedIntent);
      } on PlatformException {
        // 同上
      }
    }, onError: (err) {});
  }

  @override
  Widget build(BuildContext context) {
    GlobalState.locale = context.deviceLocale.toString();
    // GetMaterialApp 當根：Get.dialog／Get.context 靠它的 navigator；
    // 分頁切換不走路由，改 IndexedStack 保活四頁。
    return Obx(() {
      SystemChrome.setSystemUIOverlayStyle(
          chiSystemUiOverlayStyle(GlobalState.effectiveBrightness));
      return GetMaterialApp(
      theme: chiTheme(Brightness.light),
      darkTheme: chiTheme(Brightness.dark),
      themeMode: GlobalState.themeMode.value,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Obx(() => IndexedStack(
              index: GlobalState.currentTab.value,
              children: _pages,
            )),
        bottomNavigationBar: const BottomNavigationBarComponent(),
      ),
      );
    });
  }
}
