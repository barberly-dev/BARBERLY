import 'package:barberly_core/barberly_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('active queue includes only reservations that still occupy a place', () {
    expect(activeReservationStatuses, ['waiting', 'called', 'serving']);
  });

  test('invitation QR expires at the exact expiry millisecond', () {
    expect(isInvitationExpired(1001, nowMillis: 1000), isFalse);
    expect(isInvitationExpired(1000, nowMillis: 1000), isTrue);
    expect(isInvitationExpired(999, nowMillis: 1000), isTrue);
  });

  test('invitation expiry refresh delay is never negative', () {
    expect(
      invitationExpiryDelay(2000, nowMillis: 1000),
      const Duration(milliseconds: 1000),
    );
    expect(invitationExpiryDelay(999, nowMillis: 1000), Duration.zero);
  });

  test('normalizes Algerian phone numbers to E.164', () {
    expect(normalizeAlgerianPhone('0551 23 45 67'), '+213551234567');
    expect(normalizeAlgerianPhone('213551234567'), '+213551234567');
    expect(normalizeAlgerianPhone('+213 551 234 567'), '+213551234567');
    expect(normalizeAlgerianPhone('00213-551-234-567'), '+213551234567');
  });

  testWidgets(
    'customer app shows real Firebase setup state when config is absent',
    (tester) async {
      await tester.pumpWidget(
        BarberlyCustomerApp(
          firebaseReady: false,
          scanInvitation: (_) async => null,
        ),
      );
      expect(find.text('BARBERLY'), findsOneWidget);
      expect(find.text('إعداد الاتصال الآمن'), findsOneWidget);
    },
  );
}
