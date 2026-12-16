import 'package:chigacha_android/utils/developer_options.dart';
import 'package:get/get.dart';

class PairLogic extends GetxController {
  Rx<DeveloperOptionState> developerOptionState =
      DeveloperOptionState.disabled.obs;

  Rx<bool> foregroundServiceStartResult = true.obs;
}
