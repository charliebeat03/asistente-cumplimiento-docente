import 'package:docentrack/features/catalogs/validation/catalog_validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CatalogValidators.requiredName', () {
    test('rejects blank names', () {
      expect(CatalogValidators.requiredName('   '), isNotNull);
    });

    test('accepts a valid name', () {
      expect(CatalogValidators.requiredName('Matemática'), isNull);
    });

    test('rejects names above the limit', () {
      final longName = 'a' * (CatalogValidators.maxNameLength + 1);
      expect(CatalogValidators.requiredName(longName), isNotNull);
    });
  });

  group('CatalogValidators.optionalCode', () {
    test('accepts empty codes', () {
      expect(CatalogValidators.optionalCode(''), isNull);
    });

    test('accepts codes with letters, digits and separators', () {
      expect(CatalogValidators.optionalCode('MAT-10.A'), isNull);
    });

    test('rejects codes with spaces or symbols', () {
      expect(CatalogValidators.optionalCode('MAT 10'), isNotNull);
      expect(CatalogValidators.optionalCode('MAT#10'), isNotNull);
    });
  });

  group('CatalogValidators.optionalDescription', () {
    test('accepts an empty description', () {
      expect(CatalogValidators.optionalDescription(null), isNull);
    });

    test('rejects descriptions above the limit', () {
      final longDescription =
          'x' * (CatalogValidators.maxDescriptionLength + 1);
      expect(
        CatalogValidators.optionalDescription(longDescription),
        isNotNull,
      );
    });
  });

  group('CatalogValidators.shiftTimeRange', () {
    test('requires both times', () {
      expect(
        CatalogValidators.shiftTimeRange(
          start: null,
          end: const TimeOfDay(hour: 12, minute: 0),
        ),
        isNotNull,
      );
      expect(
        CatalogValidators.shiftTimeRange(
          start: const TimeOfDay(hour: 7, minute: 0),
          end: null,
        ),
        isNotNull,
      );
    });

    test('rejects an end equal to or before the start', () {
      expect(
        CatalogValidators.shiftTimeRange(
          start: const TimeOfDay(hour: 8, minute: 0),
          end: const TimeOfDay(hour: 8, minute: 0),
        ),
        isNotNull,
      );
      expect(
        CatalogValidators.shiftTimeRange(
          start: const TimeOfDay(hour: 10, minute: 0),
          end: const TimeOfDay(hour: 9, minute: 0),
        ),
        isNotNull,
      );
    });

    test('accepts a valid range', () {
      expect(
        CatalogValidators.shiftTimeRange(
          start: const TimeOfDay(hour: 7, minute: 0),
          end: const TimeOfDay(hour: 12, minute: 0),
        ),
        isNull,
      );
    });
  });

  group('CatalogValidators.requiredWeekdays', () {
    test('rejects an empty selection', () {
      expect(CatalogValidators.requiredWeekdays(<int>{}), isNotNull);
    });

    test('accepts at least one day', () {
      expect(CatalogValidators.requiredWeekdays({1, 3, 5}), isNull);
    });
  });

  group('CatalogValidators time conversion', () {
    test('converts between TimeOfDay and minutes', () {
      const time = TimeOfDay(hour: 13, minute: 45);
      final minutes = CatalogValidators.minutesOf(time);
      expect(minutes, 13 * 60 + 45);
      expect(CatalogValidators.timeOfMinutes(minutes), time);
    });
  });
}
