import 'package:flutter_test/flutter_test.dart';
import 'package:barberly_customer/main.dart';

void main() {
  testWidgets('customer app displays Arabic BARBERLY landing screen', (tester) async {
    await tester.pumpWidget(const BarberlyCustomerApp());
    expect(find.text('BARBERLY'), findsOneWidget);
    expect(find.text('مسح رمز دعوة المحل'), findsOneWidget);
  });
}
