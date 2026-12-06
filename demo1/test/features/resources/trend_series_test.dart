import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/features/climate/data/models/climate_series.dart';
import 'package:demo1/features/climate/data/models/climate_trend.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/resources/data/models/trend_series.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:flutter_test/flutter_test.dart';

const _reading = RangedReading(value: 24.6, min: 22, max: 26);

TrendSeries _series(List<ChartPoint> points) =>
    TrendSeries(period: UsagePeriod.today, reading: _reading, points: points);

void main() {
  final series = _series(const [
    ChartPoint(0, 22.4),
    ChartPoint(300, 23.0),
    ChartPoint(360, 23.4),
    ChartPoint(581, 24.6),
  ]);

  test('latest and ys follow the points', () {
    expect(series.latest, 24.6);
    expect(series.ys, [22.4, 23.0, 23.4, 24.6]);
  });

  test('average adds up the values and divides by the count', () {
    final flat = _series(const [ChartPoint(0, 10), ChartPoint(1, 20)]);

    expect(flat.average, closeTo(15, 1e-9));
  });

  test('valueAt uses the last point at or before x', () {
    expect(series.valueAt(360), 23.4);
    expect(series.valueAt(359), 23.0);
    expect(series.valueAt(-1), isNull);
  });

  test('changeSince is the latest value minus the earlier one', () {
    expect(series.changeSince(360), closeTo(1.2, 1e-9));
  });

  test('an empty series has nothing to report', () {
    final empty = _series(const []);

    expect(empty.latest, isNull);
    expect(empty.average, isNull);
    expect(empty.changeSince(0), isNull);
  });

  test('a climate series is a trend series and keeps its metric', () {
    const climate = ClimateSeries(
      metric: ClimateMetric.humidity,
      period: UsagePeriod.week,
      reading: _reading,
      points: [ChartPoint(0, 1), ChartPoint(1, 3)],
    );

    expect(climate, isA<TrendSeries>());
    expect(climate.metric, ClimateMetric.humidity);
    expect(climate.average, closeTo(2, 1e-9));
  });
}
