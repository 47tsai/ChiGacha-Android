import 'package:chigacha_android/global_state.dart';
import 'package:chigacha_android/routes.dart';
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
              decoration: const BoxDecoration(
                color: ChiColors.surface,
                border: Border(
                    top: BorderSide(color: ChiColors.borderSubtle)),
              ),
              child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: Routes.route2index(GlobalState.currentRoute.value),
              onTap: (index) {
                GlobalState.currentRoute.value = Routes.index2route(index);
                FlutterForegroundTask.isRunningService.then((value) => {
                      if (value) {FlutterForegroundTask.stopService()}
                    });
                Get.toNamed(GlobalState.currentRoute.value);
              },
              backgroundColor: ChiColors.surface,
              selectedItemColor: ChiColors.accent,
              unselectedItemColor: ChiColors.textMuted,
              selectedFontSize: 12,
              unselectedFontSize: 12,
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.bar_chart),
                  label: tr('navigation.records'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.link),
                  label: tr('navigation.connect'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.key),
                  label: tr('navigation.pair'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.info),
                  label: tr('navigation.info'),
                )
              ],
              ))));
  }
}
