import 'package:chigacha_android/pages/records/logic.dart';
import 'package:chigacha_android/theme.dart';
import 'package:flutter/material.dart';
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
    // 返回鍵先退 WebView 歷史，退無可退才離開這一頁
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await logic.controller.canGoBack()) {
          await logic.controller.goBack();
        } else {
          setState(() => _allowPop = true);
          Get.back();
        }
      },
      child: Material(
        color: ChiColors.canvas,
        // 狀態列安全區：WebView 不能鑽到狀態列底下，網站標題會被切掉
        child: SafeArea(
          bottom: false,
          child: WebViewWidget(controller: logic.controller),
        ),
      ),
    );
  }
}
