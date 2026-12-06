import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/soil_fixtures.dart';

RangedReading _out(double min, double max) =>
    RangedReading(value: max + 1, min: min, max: max);

void main() {
  test('a zone with every reading in range does not need care', () {
    expect(makeZone().needsCare, false);
  });

  test('any single reading out of range makes the zone need care', () {
    final cases = {
      'moisture': makeZone(moisture: _out(35, 50)),
      'temperature': makeZone(temperature: _out(18, 24)),
      'ph': makeZone(ph: _out(5.8, 6.5)),
      'nitrogen': makeZone(nitrogen: _out(120, 180)),
      'phosphorus': makeZone(phosphorus: _out(30, 50)),
      'potassium': makeZone(potassium: _out(180, 250)),
    };

    for (final entry in cases.entries) {
      expect(entry.value.needsCare, true, reason: entry.key);
    }
  });

  test('readings exactly on a limit do not need care', () {
    final zone = makeZone(
      moisture: const RangedReading(value: 35, min: 35, max: 50),
      ph: const RangedReading(value: 6.5, min: 5.8, max: 6.5),
    );

    expect(zone.needsCare, false);
  });

  test('the zone id is its letter', () {
    expect(makeZone(letter: 'B').id, 'B');
  });

  test('zoneById finds a zone and returns null for an unknown id', () {
    final today = SoilToday([makeZone(letter: 'A'), makeZone(letter: 'B')]);

    expect(today.zoneById('B')?.letter, 'B');
    expect(today.zoneById('Z'), isNull);
  });

  test('the default zone is the first one that needs care', () {
    final today = SoilToday([
      makeZone(letter: 'A'),
      makeZone(letter: 'B', ph: _out(5.8, 6.5)),
      makeZone(letter: 'C', ph: _out(5.8, 6.5)),
    ]);

    expect(today.defaultZoneId, 'B');
  });

  test('with no zone needing care the default is the first zone', () {
    final today = SoilToday([makeZone(letter: 'A'), makeZone(letter: 'B')]);

    expect(today.defaultZoneId, 'A');
  });

  test('with no zones there is no default', () {
    expect(const SoilToday([]).defaultZoneId, isNull);
  });
}
