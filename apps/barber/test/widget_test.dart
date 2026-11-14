import 'package:flutter_test/flutter_test.dart';
import 'package:barberly_barber/main.dart';

void main() {
  testWidgets('barber app displays Arabic setup steps', (tester) async {
    await tester.pumpWidget(const BarberlyBarberApp());
    expect(find.text('إدارة محل الحلاقة'), findsOneWidget);
    expect(find.text('إنشاء ملف المحل'), findsOneWidget);
    expect(find.text('إدارة الطابور'), findsOneWidget);
  });
}
