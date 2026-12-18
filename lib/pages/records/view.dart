import 'package:chigacha_android/global_state.dart';
import 'package:chigacha_android/pages/records/logic.dart';
import 'package:chigacha_android/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  final logic = RecordsLogic.instance;
  bool _allowPop = false;

  @override
  Widget build(BuildContext context) {
    // 返回鍵先退 WebView 歷史，退無可退才離開 App。
    // IndexedStack 保活時這一頁一直在樹上，只在紀錄分頁攔截返回鍵，
    // 其他分頁 canPop 直接放行，不擋系統返回。
    return Obx(() => PopScope(
      canPop: _allowPop || GlobalState.currentTab.value != 0,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await logic.controller.canGoBack()) {
          await logic.controller.goBack();
        } else {
          setState(() => _allowPop = true);
          await SystemNavigator.pop();
        }
      },
      child: Material(
        color: context.chi.canvas,
        // 狀態列安全區：WebView 不能鑽到狀態列底下，網站標題會被切掉
        child: SafeArea(
          bottom: false,
          child: WebViewWidget(controller: logic.controller),
        ),
      ),
    ));
  }
}
