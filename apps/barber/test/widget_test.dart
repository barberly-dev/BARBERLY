import 'package:barberly_barber/main.dart';
import 'package:barberly_core/barberly_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('barber app shows real Firebase setup state when config is absent', (tester) async {
    await tester.pumpWidget(const BarberlyBarberApp(firebaseReady: false));
    expect(find.text('BARBERLY'), findsOneWidget);
    expect(find.text('إعداد الاتصال الآمن'), findsOneWidget);
  });
}
