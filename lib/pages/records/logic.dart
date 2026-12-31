import 'dart:convert';

import 'package:chigacha_android/global_state.dart';
import 'package:chigacha_android/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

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
      ..setBackgroundColor(GlobalState.effectivePalette.canvas) // 載入時不閃色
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
            // 網站裡切過主題的話，外殼跟上（以網站為準）
            syncThemeFromSite();
          },
        ),
      )
      ..loadRequest(Uri.parse(siteUrl));

    // DOM storage（localStorage 存同步金鑰）：webview_flutter_android
    // 的 AndroidWebViewController 建構時預設開啟，無需另外設定。
  }

  /// App 端選了主題模式：寫進網站 localStorage 並即時套用，不重載頁面。
  void applyThemeMode(ThemeMode mode) {
    controller.setBackgroundColor(GlobalState.effectivePalette.canvas);
    final name = themeModeName(mode);
    // WebView 的 prefers-color-scheme 不跟系統（實測恆為 dark），
    // 跟隨系統時有效亮度一律由 App 端算好注入，不問 matchMedia。
    // 除了即時套 data-chi-theme，還寫 chi-theme-system-effective 覆寫值：
    // 網站 sidebar initTheme 若在注入之後才跑，mode=system 時會優先讀
    // 覆寫值，不會被 matchMedia=dark 覆寫回去（2026-12-31 競態修復）。
    // 系統亮度改變時 didChangePlatformBrightness 會再呼叫本函式更新覆寫值；
    // App 關閉期間系統切換，下次開 App onPageFinished 注入也會修正。
    final eff = GlobalState.effectiveBrightness == Brightness.dark
        ? 'dark'
        : 'light';
    final systemEff = GlobalState.systemBrightness == Brightness.dark
        ? 'dark'
        : 'light';
    controller.runJavaScript('''
      (function () {
        try {
          localStorage.setItem('chi-theme-mode', '$name');
          localStorage.setItem('chi-theme-system-effective', '$systemEff');
        } catch (e) {}
        document.documentElement.setAttribute('data-chi-theme', '$eff');
      })();
    ''');
  }

  /// 讀網站目前的主題模式，與 App 不同就以網站為準更新外殼。
  /// 紀錄頁載入完成、切回紀錄分頁時呼叫。
  Future<void> syncThemeFromSite() async {
    try {
      final result = await controller.runJavaScriptReturningResult(
          "localStorage.getItem('chi-theme-mode') || 'system'");
      // Android 回傳可能是帶引號的字串，統一去掉引號再判斷
      final name = result.toString().replaceAll('"', '').trim();
      if (name != 'system' && name != 'light' && name != 'dark') return;
      final siteMode = parseThemeMode(name);
      if (siteMode != GlobalState.themeMode.value) {
        GlobalState.setThemeMode(siteMode);
      }
      // 網站載入時用 matchMedia 算的亮度在 WebView 裡不可靠，
      // 每次載入完成都用 App 端有效亮度覆寫一次。
      applyThemeMode(GlobalState.themeMode.value);
    } catch (_) {
      // 頁面還沒載入完等情況，略過即可，下次載入完成會再同步
    }
  }

  /// 抓到連結後呼叫：載入共用匯入頁（舊的各遊戲匯入頁只剩轉跳，
  /// 在轉跳頁注入會隨轉跳消失），載入完成自動填入並點讀取。
  void openImport(String game, String link) {
    _pendingGame = game;
    _pendingLink = link;
    controller.loadRequest(Uri.parse('$siteUrl/import.html?game=$game'));
  }

  void _tryInjectPendingLink(String url) {
    final game = _pendingGame;
    final link = _pendingLink;
    if (game == null || link == null) return;
    // 只在真正的共用匯入頁、且 game 參數相符時才注入並清掉 pending；
    // 其他頁面（含舊匯入頁的轉跳頁）保留 pending 等下一頁。
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.path.endsWith('/import.html')) return;
    if (uri.queryParameters['game'] != game) return;
    _pendingGame = null;
    _pendingLink = null;
    // 等匯入頁 bundle 載入完再填入並點 #fetchBtn：新共用頁沒有舊的
    // #dataCard，bundle 載入後網站會把 #proxyState 填上文字，以此為訊號，
    // 避免 bundle 還沒好就點、handler 因 state.bundle 為 null 出錯。
    // 最多等 15 秒，逾時只填入不點，讓使用者自己按；30 秒硬停不無限等。
    final encoded = jsonEncode(link);
    controller.runJavaScript('''
      (function () {
        var link = $encoded;
        var tries = 0;
        var timer = setInterval(function () {
          tries++;
          var input = document.querySelector('#linkInput');
          var btn = document.querySelector('#fetchBtn');
          var proxy = document.querySelector('#proxyState');
          var ready = input && btn && proxy &&
              proxy.textContent.trim().length > 0;
          if (ready || (input && tries >= 50) || tries >= 100) {
            clearInterval(timer);
            if (!input) return;
            input.value = link;
            input.dispatchEvent(new Event('input', { bubbles: true }));
            input.dispatchEvent(new Event('change', { bubbles: true }));
            if (ready) btn.click();
          }
        }, 300);
      })();
    ''');
  }
}
