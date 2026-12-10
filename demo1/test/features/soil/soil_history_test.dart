import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/soil/data/soil_history.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/soil_fixtures.dart';

RangedReading _m(double v) => RangedReading(value: v, min: 35, max: 50);

List<double> _ys(List<ChartPoint> points) => [for (final p in points) p.y];

void main() {
  test('the history has one point per day numbered from zero', () {
    final points = soilHistory(makeZone(), 7);

    expect(points, hasLength(7));
    expect(points.map((p) => p.x), [0, 1, 2, 3, 4, 5, 6]);
  });

  test('the last point is always the current reading', () {
    for (final value in [28.0, 36.0, 42.0, 60.0]) {
      final zone = makeZone(moisture: _m(value));

      for (final count in [7, 30]) {
        expect(
          soilHistory(zone, count).last.y,
          value,
          reason: '$value over $count days',
        );
      }
    }
  });

  test('a dry zone starts in the middle of its target', () {
    final points = soilHistory(makeZone(moisture: _m(28)), 7);

    expect(points.first.y, closeTo(42.5, 1e-9));
  });

  test('a dry zone dries out and never recovers', () {
    for (final count in [7, 30]) {
      final ys = _ys(soilHistory(makeZone(moisture: _m(28)), count));

      for (var i = 1; i < ys.length; i++) {
        expect(ys[i] <= ys[i - 1] + 1e-9, true, reason: 'day $i of $count');
      }
    }
  });

  test('a dry zone ends below its target band', () {
    final ys = _ys(soilHistory(makeZone(moisture: _m(28)), 7));

    expect(ys.last < 35, true);
    expect(ys.first >= 35, true);
  });

  test('a healthy zone stays inside its target band every day', () {
    for (final value in [36.0, 40.0, 42.0, 48.0, 49.5]) {
      for (final count in [7, 30]) {
        final ys = _ys(soilHistory(makeZone(moisture: _m(value)), count));

        expect(
          ys.every((v) => v >= 35 - 1e-9 && v <= 50 + 1e-9),
          true,
          reason: '$value over $count days',
        );
      }
    }
  });

  test('a zone that is too wet keeps earlier days inside the band', () {
    final ys = _ys(soilHistory(makeZone(moisture: _m(60)), 7));

    expect(ys.take(6).every((v) => v >= 35 && v <= 50), true);
    expect(ys.last, 60);
  });

  test('the history is predictable and not random', () {
    final zone = makeZone(moisture: _m(42));

    expect(_ys(soilHistory(zone, 30)), _ys(soilHistory(zone, 30)));
  });

  test('no day jumps by more than 5 points for dry or healthy zones', () {
    for (final value in [28.0, 36.0, 42.0, 49.0]) {
      for (final count in [7, 30]) {
        final ys = _ys(soilHistory(makeZone(moisture: _m(value)), count));

        for (var i = 1; i < ys.length; i++) {
          expect(
            (ys[i] - ys[i - 1]).abs() <= 5,
            true,
            reason: '$value, day $i of $count',
          );
        }
      }
    }
  });

  test('the history does not depend on the zone letter', () {
    final a = soilHistory(makeZone(letter: 'A', moisture: _m(28)), 7);
    final b = soilHistory(makeZone(letter: 'B', moisture: _m(28)), 7);

    expect(_ys(a), _ys(b));
  });

  test('fewer than two points is a programming error', () {
    expect(() => soilHistory(makeZone(), 1), throwsAssertionError);
  });
}
