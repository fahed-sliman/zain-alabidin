import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/utils/json_reader.dart';

void main() {
  group('jsonString', () {
    test('returns first present candidate', () {
      expect(jsonString({'a': 'x', 'b': 'y'}, ['b', 'a']), 'y');
    });

    test('coerces num/bool to string', () {
      expect(jsonString({'n': 3}, ['n']), '3');
      expect(jsonString({'b': true}, ['b']), 'true');
    });

    test('falls back when missing or wrong type', () {
      expect(jsonString({'a': 1.5}, ['missing']), '');
      expect(jsonString(const {}, ['a'], fallback: 'n/a'), 'n/a');
    });
  });

  group('jsonInt', () {
    test('parses int, num, numeric string', () {
      expect(jsonInt({'a': 4}, ['a']), 4);
      expect(jsonInt({'a': 4.9}, ['a']), 4);
      expect(jsonInt({'a': '12'}, ['a']), 12);
    });

    test('falls back for bad values', () {
      expect(jsonInt({'a': 'x'}, ['a'], fallback: -1), -1);
      expect(jsonInt(const {}, ['a']), 0);
    });
  });

  group('jsonDouble', () {
    test('parses num and string', () {
      expect(jsonDouble({'a': 3}, ['a']), 3.0);
      expect(jsonDouble({'a': '2.5'}, ['a']), 2.5);
    });

    test('falls back', () => expect(jsonDouble(const {}, ['a']), 0));
  });

  group('jsonBool', () {
    test('parses bool, num, string', () {
      expect(jsonBool({'a': true}, ['a']), isTrue);
      expect(jsonBool({'a': 1}, ['a']), isTrue);
      expect(jsonBool({'a': 'false'}, ['a']), isFalse);
      expect(jsonBool({'a': '1'}, ['a']), isTrue);
    });

    test('falls back', () {
      expect(jsonBool(const {}, ['a']), isFalse);
      expect(jsonBool(const {}, ['a'], fallback: true), isTrue);
    });
  });

  group('jsonObject', () {
    test('returns nested map', () {
      expect(
        jsonObject(
          {
            'a': {'b': 1},
          },
          ['a'],
        ),
        {'b': 1},
      );
    });

    test('empty when missing', () => expect(jsonObject(const {}, ['a']), {}));
  });

  group('jsonList', () {
    test('returns list of maps', () {
      expect(
        jsonList(
          {
            'a': [
              1,
              {'b': 2},
            ],
          },
          ['a'],
        ),
        [
          {'b': 2},
        ],
      );
    });

    test('empty when missing', () => expect(jsonList(const {}, ['a']), []));
  });

  group('jsonObjectList', () {
    test('reads a bare array', () {
      expect(
        jsonObjectList([
          1,
          {'a': 1},
        ]),
        [
          {'a': 1},
        ],
      );
    });

    test('reads data/items envelopes', () {
      expect(
        jsonObjectList({
          'data': [
            {'a': 1},
          ],
        }),
        [
          {'a': 1},
        ],
      );
      expect(
        jsonObjectList({
          'items': [
            {'b': 2},
          ],
        }),
        [
          {'b': 2},
        ],
      );
    });

    test('empty for others', () => expect(jsonObjectList('nope'), []));
  });
}
