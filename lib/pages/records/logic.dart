import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/// 紀錄分頁：WebView 開 ChiGacha 網站，統計邏輯只有網站一份。
/// controller 做成單例常駐，切分頁回來不會重載、localStorage（同步金鑰）保留。
class RecordsLogic extends GetxController {
  static final RecordsLogic instance = RecordsLogic._();

  static const String siteUrl = 'https://gacha.chi.qzz.io';

  late final WebViewController controller;

  // 抓到連結後待自動匯入的目標；只放記憶體，注入後立刻清掉
  String? _pendingGame;
  String? _pendingLink;

  RecordsLogic._() {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) async {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            // 站內頁面留在 WebView；外部連結交給系統瀏覽器
            if (uri.host == 'gacha.chi.qzz.io') {
              return NavigationDecision.navigate;
            }
            if (uri.scheme == 'http' || uri.scheme == 'https') {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
            return NavigationDecision.prevent;
          },
          onPageFinished: (url) {
            _tryInjectPendingLink(url);
          },
        ),
      )
      ..loadRequest(Uri.parse(siteUrl));

    // DOM storage：網站把同步金鑰存在 localStorage，必須開啟
    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setDomStorageEnabled(true);
    }
  }

  /// 抓到連結後呼叫：載入對應遊戲的匯入頁，載入完成自動填入並點讀取。
  void openImport(String game, String link) {
    _pendingGame = game;
    _pendingLink = link;
    controller.loadRequest(Uri.parse('$siteUrl/$game-import.html'));
  }

  void _tryInjectPendingLink(String url) {
    final game = _pendingGame;
    final link = _pendingLink;
    if (game == null || link == null) return;
    if (!url.contains('$game-import.html')) return;
    _pendingGame = null;
    _pendingLink = null;
    // 等匯入頁資料載入完（#dataCard 不再是「載入中」）再填入並點 #fetchBtn；
    // 最多等 15 秒，逾時只填入不點，讓使用者自己按。
    final encoded = jsonEncode(link);
    controller.runJavaScript('''
      (function () {
        var link = $encoded;
        var tries = 0;
        var timer = setInterval(function () {
          tries++;
          var input = document.querySelector('#linkInput');
          var card = document.querySelector('#dataCard');
          var ready = input && card && card.textContent.indexOf('載入中') === -1;
          if (ready || tries >= 50) {
            clearInterval(timer);
            if (!input) return;
            input.value = link;
            input.dispatchEvent(new Event('input', { bubbles: true }));
            input.dispatchEvent(new Event('change', { bubbles: true }));
            if (ready) {
              var btn = document.querySelector('#fetchBtn');
              if (btn) btn.click();
            }
          }
        }, 300);
      })();
    ''');
  }
}
