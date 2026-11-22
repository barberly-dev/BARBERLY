import 'package:barberly_core/spark_backend.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
