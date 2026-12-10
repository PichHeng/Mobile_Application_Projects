import 'package:demo1/core/utils/axis_scale.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/soil/data/repositories/fake_soil_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repo = FakeSoilRepository();

  test('Zone B dries out over the week and ends at 28', () async {
    final series = await repo.getMoistureSeries('B', UsagePeriod.week);
    final ys = series.ys;

    expect(ys, hasLength(7));
    expect(ys.first >= 35, true);
    expect(ys.last, 28);
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i] <= ys[i - 1] + 1e-9, true, reason: 'day $i');
    }
  });

  test('Zone B dries out over the month and ends at 28', () async {
    final series = await repo.getMoistureSeries('B', UsagePeriod.month);
    final ys = series.ys;

    expect(ys, hasLength(30));
    expect(ys.first >= 35, true);
    expect(ys.last, 28);
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i] <= ys[i - 1] + 1e-9, true, reason: 'day $i');
    }
  });

  test('Zones A and C stay inside the band on every tab', () async {
    for (final zone in ['A', 'C']) {
      for (final period in UsagePeriod.values) {
        final series = await repo.getMoistureSeries(zone, period);

        expect(
          series.ys.every((v) => v >= 35 && v <= 50),
          true,
          reason: 'zone $zone ${period.name}',
        );
      }
    }
  });

  test('Zone B uses the same axis on every tab so it never jumps', () async {
    final axes = <(double, double)>{};

    for (final period in UsagePeriod.values) {
      final series = await repo.getMoistureSeries('B', period);
      final lo = series.ys.reduce((a, b) => a < b ? a : b);
      final hi = series.ys.reduce((a, b) => a > b ? a : b);

      final range = niceRange(lo < 35 ? lo : 35, hi > 50 ? hi : 50, pad: 0.25);
      axes.add((range.min, range.max));
    }

    expect(axes, {(20.0, 60.0)});
  });

  test('the week and month are different from each other', () async {
    final week = await repo.getMoistureSeries('B', UsagePeriod.week);
    final month = await repo.getMoistureSeries('B', UsagePeriod.month);

    expect(week.ys.length == month.ys.length, false);
  });

  test(
    'today is unchanged: 118 samples falling 7 points since 06:00',
    () async {
      final series = await repo.getMoistureSeries('B', UsagePeriod.today);

      expect(series.points, hasLength(118));
      expect(series.changeSince(360), closeTo(-7, 1e-9));
    },
  );
}
