import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/greenhouse/data/models/reading_level.dart';
import 'package:demo1/features/resources/data/models/trend_series.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/soil/presentation/soil_labels.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/soil_fixtures.dart';

TrendSeries _series(UsagePeriod period) => TrendSeries(
  period: period,
  reading: const RangedReading(value: 28, min: 35, max: 50),
  points: const [ChartPoint(0, 1)],
);

void main() {
  test('every level has a label', () {
    expect(levelLabel(ReadingLevel.low), 'Low');
    expect(levelLabel(ReadingLevel.slightlyLow), 'Slightly low');
    expect(levelLabel(ReadingLevel.inRange), 'In range');
    expect(levelLabel(ReadingLevel.slightlyHigh), 'Slightly high');
    expect(levelLabel(ReadingLevel.high), 'High');
  });

  test('the temperature target text matches the design', () {
    expect(
      tempTargetText(const RangedReading(value: 20.8, min: 18, max: 24)),
      'Target 18–24 °C · In range',
    );
  });

  test('the pH target text matches the design', () {
    expect(
      phTargetText(const RangedReading(value: 6.7, min: 5.8, max: 6.5)),
      'Target 5.8–6.5 · Slightly high',
    );
  });

  test('the moisture target text matches the design', () {
    expect(
      moistureTargetText(const RangedReading(value: 28, min: 35, max: 50)),
      'Target 35–50% VWC',
    );
  });

  test('tab, title and subtitle use the zone details', () {
    final zone = makeZone(letter: 'B');

    expect(tabLabel(zone), 'B · Short B');
    expect(zoneTitle(zone), 'Zone B · Bed B');
    expect(zoneSubtitle(zone), 'Probe S-B · Depth 15 cm');
  });

  test('the status label follows needsCare', () {
    final bad = makeZone(
      ph: const RangedReading(value: 6.9, min: 5.8, max: 6.5),
    );

    expect(zoneStatusLabel(makeZone()), 'In range');
    expect(zoneStatusLabel(bad), 'Needs care');
  });

  test('before the irrigation time it says at, after it says tomorrow', () {
    final zone = makeZone(); // ស្រោចទឹកម៉ោង 10:30

    expect(
      nextIrrigationText(zone, DateTime(2026, 6, 12, 9, 41)),
      'Next irrigation at 10:30',
    );
    expect(
      nextIrrigationText(zone, DateTime(2026, 6, 12, 10, 45)),
      'Next irrigation tomorrow 10:30',
    );
  });

  test('exactly at the irrigation time counts as already started', () {
    expect(
      nextIrrigationText(makeZone(), DateTime(2026, 6, 12, 10, 30)),
      'Next irrigation tomorrow 10:30',
    );
  });

  test('the value suffix says avg except for today', () {
    expect(soilValueSuffix(_series(UsagePeriod.today)), '% VWC');
    expect(soilValueSuffix(_series(UsagePeriod.week)), '% VWC avg');
    expect(soilValueSuffix(_series(UsagePeriod.month)), '% VWC avg');
  });
}
