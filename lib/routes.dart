import 'package:chigacha_android/pages/connect/view.dart';
import 'package:chigacha_android/pages/info/view.dart';
import 'package:chigacha_android/pages/pair/view.dart';
import 'package:chigacha_android/pages/records/view.dart';
import 'package:get/get.dart';

class Routes {
  static const String defaultRoute = "/records";
  static final List<GetPage> routes = [
    GetPage(name: '/records', page: () => RecordsPage()),
    GetPage(name: '/connect', page: () => ConnectPage()),
    GetPage(name: '/pair', page: () => PairPage()),
    GetPage(name: '/info', page: () => InfoPage()),
  ];

  static int route2index(String route) {
    switch (route) {
      case '/records':
        return 0;
      case '/connect':
        return 1;
      case '/pair':
        return 2;
      case '/info':
        return 3;
      default:
        return 0;
    }
  }

  static String index2route(int index) {
    switch (index) {
      case 0:
        return '/records';
      case 1:
        return '/connect';
      case 2:
        return '/pair';
      case 3:
        return '/info';
      default:
        return '/records';
    }
  }
}
