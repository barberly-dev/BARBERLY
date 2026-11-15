import 'package:barberly_customer/main.dart';
import 'package:barberly_core/barberly_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('customer app shows real Firebase setup state when config is absent', (tester) async {
    await tester.pumpWidget(BarberlyCustomerApp(firebaseReady: false, scanInvitation: (_) async => null));
    expect(find.text('BARBERLY'), findsOneWidget);
    expect(find.text('إعداد الاتصال الآمن'), findsOneWidget);
  });
}
