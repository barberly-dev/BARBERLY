import 'package:barberly_core/spark_backend.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('requireMatchingActiveReservation', () {
    const shopId = 'shop-a';
    const reservationId = 'reservation-a';
    const customerId = 'customer-a';

    test('accepts only the exact active reservation reference', () {
      expect(
        () => requireMatchingActiveReservation(
          exists: true,
          activeShopId: shopId,
          activeReservationId: reservationId,
          activeCustomerId: customerId,
          shopId: shopId,
          reservationId: reservationId,
          customerId: customerId,
        ),
        returnsNormally,
      );
    });

    test('rejects a missing or mismatched active reservation reference', () {
      for (final state in [
        (false, shopId, reservationId, customerId),
        (true, 'another-shop', reservationId, customerId),
        (true, shopId, 'another-reservation', customerId),
        (true, shopId, reservationId, 'another-customer'),
      ]) {
        expect(
          () => requireMatchingActiveReservation(
            exists: state.$1,
            activeShopId: state.$2,
            activeReservationId: state.$3,
            activeCustomerId: state.$4,
            shopId: shopId,
            reservationId: reservationId,
            customerId: customerId,
          ),
          throwsA(isA<StateError>()),
        );
      }
    });
  });

  group('decrementActiveQueueCount', () {
    test('decrements a positive queue count', () {
      expect(decrementActiveQueueCount(1), 0);
      expect(decrementActiveQueueCount(4), 3);
    });

    test('rejects zero and negative queue counts', () {
      expect(
        () => decrementActiveQueueCount(0),
        throwsA(isA<StateError>()),
      );
      expect(
        () => decrementActiveQueueCount(-1),
        throwsA(isA<StateError>()),
      );
    });
  });
}
