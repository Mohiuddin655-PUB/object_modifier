import 'package:flutter_test/flutter_test.dart';
import 'package:object_modifier/object_modifier.dart';

void main() {
  group('ObjectModifier', () {
    test('merge two maps', () {
      final a = {'name': 'Alice', 'age': 25};
      final b = {'age': 24, 'city': 'Paris'};

      final merged = ObjectModifier.mergeMap(a, b);
      expect(merged, {'name': 'Alice', 'age': 25, 'city': 'Paris'});
    });

    test('merge list of maps with unique id', () {
      final a = [
        {'id': 1, 'name': 'Alice'},
        {'id': 2, 'name': 'Bob'},
      ];
      final b = [
        {'id': 1, 'age': 25},
        {'id': 3, 'name': 'Charlie'},
      ];

      final merged = ObjectModifier.mergeList(a, b);

      expect(
        merged,
        unorderedEquals([
          {'id': 1, 'name': 'Alice', 'age': 25},
          {'id': 2, 'name': 'Bob'},
          {'id': 3, 'name': 'Charlie'},
        ]),
      );
    });

    test('custom normalizer example', () {
      final a = {'value': DateTime(2024, 1, 1)};
      final b = {'value': '2023-01-01'};

      final merged = ObjectModifier.mergeMap(a, b, (a, b) {
        if (a is DateTime) return a.toIso8601String();
        return a ?? b;
      });

      expect(merged['value'], '2024-01-01T00:00:00.000');
    });
  });
}
