import 'package:chigacha_android/foreground/connect.dart';
import 'package:chigacha_android/foreground/root_connect.dart';
import 'package:chigacha_android/foreground/shizuku_connect.dart';
import 'package:chigacha_android/global_state.dart';
import 'package:chigacha_android/components/widgets.dart';
import 'package:chigacha_android/utils/developer_options.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:get/get.dart';

import 'logic.dart';

class ConnectPage extends StatelessWidget {
  ConnectPage({super.key});

  final logic = Get.put(ConnectLogic());
  ConnectForegroundTask connectForegroundTask = ConnectForegroundTask();
  RootConnectForegroundTask rootConnectForegroundTask =
      RootConnectForegroundTask();
  ShizukuConnectForegroundTask shizukuConnectForegroundTask = ShizukuConnectForegroundTask();

  Future<void> doConnect() async {
    logic.inProgress.value = true;
    await connectForegroundTask.startConnectForegroundTask(logic);
  }

  Future<void> doRootConnect() async {
    logic.inProgress.value = true;
    await rootConnectForegroundTask.startRootConnectForegroundTask(logic);
  }

  Future<void> doShizukuConnect() async {
    logic.inProgress.value = true;
    await shizukuConnectForegroundTask.startShizukuConnectForegroundTask(logic);
  }

  Future<void> doResetProcess() async {
    logic.inProgress.value = false;
    logic.link.value = "";
    await FlutterForegroundTask.stopService();
  }

  @override
  Widget build(BuildContext context) {
    getDeveloperOptionState()
        .then((state) => logic.developerOptionState.value = state);
    FlutterForegroundTask.isRunningService.then((value) => {
          if (!value) {logic.inProgress.value = false, logic.link.value = ""}
        });
    return Material(
      child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20),
          child: Obx(
            () => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 狀態總覽（原首頁內容併入這頁）
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "home.developer_option.status",
                      style: TextStyle(fontSize: 16),
                    ).tr(),
                    switch (logic.developerOptionState.value) {
                      DeveloperOptionState.enabled => const Text(
                          "home.developer_option.enabled",
                          style: TextStyle(
                              color: Colors.lightGreenAccent, fontSize: 16),
                        ).tr(),
                      DeveloperOptionState.unknown => const Text(
                          "home.developer_option.unknown",
                          style: TextStyle(
                              color: Colors.amberAccent, fontSize: 16),
                        ).tr(),
                      DeveloperOptionState.disabled => const Text(
                          "home.developer_option.disabled",
                          style:
                              TextStyle(color: Colors.redAccent, fontSize: 16),
                        ).tr(),
                    },
                  ],
                ),
                if (logic.developerOptionState.value ==
                    DeveloperOptionState.unknown) ...[
                  const SizedBox(height: 8),
                  const Text(
                    "home.developer_option.unknown_hint",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ).tr(),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "home.pairing.status",
                      style: TextStyle(fontSize: 16),
                    ).tr(),
                    GlobalState.hasCert.value
                        ? const Text(
                            "home.pairing.paired",
                            style: TextStyle(
                                color: Colors.lightGreenAccent, fontSize: 16),
                          ).tr()
                        : const Text(
                            "home.pairing.wait_pairing",
                            style: TextStyle(
                                color: Colors.redAccent, fontSize: 16),
                          ).tr(),
                  ],
                ),
                if (GlobalState.rootEnabled.value) ...[
                  const SizedBox(height: 12),
                  const Text(
                    "home.root.enabled",
                    style: TextStyle(
                        fontSize: 16, color: Colors.lightGreenAccent),
                  ).tr(),
                ],
                if (GlobalState.shizukuEnabled.value) ...[
                  const SizedBox(height: 12),
                  const Text(
                    "home.shizuku.enabled",
                    style: TextStyle(
                        fontSize: 16, color: Colors.lightGreenAccent),
                  ).tr(),
                ],
                const SizedBox(height: 24),
                const Text(
                  'connect.guide.prepare_guide',
                  style: TextStyle(fontSize: 20),
                ).tr(),
                const SizedBox(height: 20),
                MainButton(
                  title: logic.inProgress.value
                      ? tr('connect.guide.in_progress')
                      : tr('connect.guide.connect'),
                  bgColor: Colors.blueAccent.withValues(alpha: 0.8),
                  isEnable: ((logic.developerOptionState.value.isAvailable &&
                          GlobalState.hasCert.value) &&
                      !logic.inProgress.value),
                  onTap: () {
                    doConnect();
                  },
                ),
                const SizedBox(height: 20),
                MainButton(
                  title: tr('connect.guide.reset'),
                  bgColor: Colors.orangeAccent.withValues(alpha: 0.8),
                  onTap: () {
                    doResetProcess();
                  },
                ),
                const SizedBox(height: 20),
                Visibility(
                  visible: GlobalState.rootEnabled.value,
                  child: MainButton(
                    title: logic.inProgress.value
                        ? tr('connect.guide.in_progress')
                        : tr('connect.guide.root_connect'),
                    bgColor: Colors.blueAccent.withValues(alpha: 0.8),
                    isEnable: (GlobalState.rootEnabled.value &&
                        !logic.inProgress.value),
                    onTap: () {
                      doRootConnect();
                    },
                  ),
                ),
                Visibility(
                  visible: GlobalState.shizukuEnabled.value,
                  child: MainButton(
                    title: logic.inProgress.value
                        ? tr('connect.guide.in_progress')
                        : tr('connect.guide.shizuku_connect'),
                    bgColor: Colors.blueAccent.withValues(alpha: 0.8),
                    isEnable: (GlobalState.shizukuEnabled.value &&
                        !logic.inProgress.value),
                    onTap: () {
                      doShizukuConnect();
                    },
                  ),
                )
              ],
            ),
          )),
    );
  }
}
