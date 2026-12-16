import 'package:chigacha_android/components/widgets.dart';
import 'package:chigacha_android/theme.dart';
import 'package:chigacha_android/global_state.dart';
import 'package:chigacha_android/pages/records/logic.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// 依連結內容判斷遊戲，回傳 ChiGacha 遊戲 id；判斷不出來回 null。
/// HoYo 連結看 game_biz 參數，鳴潮 Convene 連結看主機名。
String? detectGame(String link) {
  if (link.contains('aki-gm-resources-oversea')) return 'ww';
  final uri = Uri.tryParse(link);
  switch (uri?.queryParameters['game_biz']) {
    case 'hkrpg_global':
      return 'hkrpg';
    case 'hk4e_global':
      return 'hk4e';
    case 'nap_global':
      return 'nap';
    default:
      return null;
  }
}

/// 抓到抽卡連結後的統一入口（無線／Root／Shizuku／分享檔案都走這裡）。
/// 判斷得出遊戲就切到紀錄分頁自動匯入；判斷不出來退回複製對話框。
/// 連結含 authkey，只在記憶體傳遞，不寫 log、不存檔。
void handleCapturedLink(String link) {
  final game = detectGame(link);
  if (game == null) {
    Get.dialog(ScrollableTextDialog(
      title: tr("connect.link_action.title"),
      contentText: link,
      submitText: tr("connect.link_action.copy_button"),
      submitBgColor: ChiColors.success,
      onSubmitClick: () {
        Clipboard.setData(ClipboardData(text: link));
        showCenterToast(
          text: tr("connect.link_action.copied"),
          context: Get.context!,
        );
      },
    ));
    return;
  }
  GlobalState.currentRoute.value = '/records';
  Get.toNamed('/records');
  RecordsLogic.instance.openImport(game, link);
}
