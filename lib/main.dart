import 'dart:io';

import 'package:chigacha_android/global_state.dart';
import 'package:chigacha_android/native/frb_generated.dart';
import 'package:chigacha_android/routes.dart';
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

class ChiGachaApp extends StatelessWidget {
  const ChiGachaApp({super.key});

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
    initReceiveIntent();
    GlobalState.locale = context.deviceLocale.toString();
    initLogger();
    SystemChrome.setSystemUIOverlayStyle(chiSystemUiOverlayStyle);
    return MaterialApp(
        theme: chiTheme(),
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        home: Column(
          children: [
            Expanded(
              child: Scaffold(
                body: GetMaterialApp(
                  theme: chiTheme(),
                  initialRoute: Routes.defaultRoute,
                  getPages: Routes.routes,
                  defaultTransition: Transition.fade,
                  debugShowCheckedModeBanner: false,
                  routingCallback: (routing) {
                    // Switch current route, mainly used for updating bottom navigation tab
                    GlobalState.currentRoute.value = routing!.current;
                  },
                ),
              ),
            ),
            BottomNavigationBarComponent()
          ],
        ));
  }
}
