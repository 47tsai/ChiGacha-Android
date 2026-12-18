import 'package:flutter_test/flutter_test.dart';
import 'package:chigacha_android/main.dart';
import 'package:chigacha_android/native/frb_generated.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => await RustLib.init());
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const ChiGachaApp());
    expect(find.byType(ChiGachaApp), findsOneWidget);
  });
}
