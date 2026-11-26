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

  group('requireQueueInteger', () {
    test('accepts valid integer queue values', () {
      expect(
        requireQueueInteger(
          0,
          label: 'sequence',
          min: 0,
          max: 25,
        ),
        0,
      );
      expect(
        requireQueueInteger(
          25,
          label: 'capacity',
          min: 1,
          max: 1000,
        ),
        25,
      );
    });

    test('rejects null, negative, fractional, non-integer and over-capacity values', () {
      for (final value in <Object?>[null, -1, 0.5, '1', 26]) {
        expect(
          () => requireQueueInteger(
            value,
            label: 'activeCount',
            min: 0,
            max: 25,
          ),
          throwsA(isA<StateError>()),
        );
      }
    });
  });

  group('countQueueEntriesAhead', () {
    test('counts the complete queue when more than 100 customers are ahead', () {
      final entries = List.generate(
        125,
        (index) => <String, dynamic>{
          'queueNumber': index + 1,
          'status': 'waiting',
        },
      );

      expect(countQueueEntriesAhead(entries, 126), 125);
    });

    test('counts only earlier active entries with valid integer numbers', () {
      final entries = <Map<String, dynamic>>[
        {'queueNumber': 1, 'status': 'waiting'},
        {'queueNumber': 2, 'status': 'called'},
        {'queueNumber': 3, 'status': 'serving'},
        {'queueNumber': 4, 'status': 'completed'},
        {'queueNumber': 0, 'status': 'waiting'},
        {'queueNumber': 5, 'status': 'waiting'},
        {'queueNumber': '6', 'status': 'waiting'},
      ];

      expect(countQueueEntriesAhead(entries, 5), 3);
    });
  });
}
