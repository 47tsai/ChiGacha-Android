import 'package:chigacha_android/global_state.dart';
import 'package:chigacha_android/pages/records/logic.dart';
import 'package:chigacha_android/theme.dart';
import 'package:easy_localization/easy_localization.dart' show tr;
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:get/get.dart';

class BottomNavigationBarComponent extends StatelessWidget {
  const BottomNavigationBarComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
        textDirection: TextDirection.ltr,
        child: Obx(() => DecoratedBox(
              decoration: BoxDecoration(
                color: context.chi.surface,
                border: Border(
                    top: BorderSide(color: context.chi.borderSubtle)),
              ),
              child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: GlobalState.currentTab.value,
              onTap: (index) {
                GlobalState.currentTab.value = index;
                if (index == 0) {
                  // 切回紀錄頁：網站裡切過主題的話外殼跟上
                  RecordsLogic.instance.syncThemeFromSite();
                }
                FlutterForegroundTask.isRunningService.then((value) => {
                      if (value) {FlutterForegroundTask.stopService()}
                    });
              },
              backgroundColor: context.chi.surface,
              selectedItemColor: context.chi.accent,
              unselectedItemColor: context.chi.textMuted,
              selectedFontSize: 12,
              unselectedFontSize: 12,
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: Icon(Icons.bar_chart),
                  label: tr('navigation.records'),
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.link),
                  label: tr('navigation.connect'),
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.key),
                  label: tr('navigation.pair'),
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.info),
                  label: tr('navigation.info'),
                )
              ],
              ))));
  }
}
