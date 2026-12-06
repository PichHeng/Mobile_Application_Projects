import 'package:demo1/features/greenhouse/data/repositories/fake_greenhouse_repository.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/resources/data/repositories/fake_irrigation_repository.dart';
import 'package:demo1/features/resources/data/repositories/fake_resource_usage_repository.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/data/repositories/fake_soil_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repo = FakeSoilRepository();

  Future<SoilZone> zoneB() async => (await repo.getToday()).zoneById('B')!;

  test('there are three zones and only Zone B needs care', () async {
    final today = await repo.getToday();

    expect(today.zones.map((z) => z.letter), ['A', 'B', 'C']);
    expect(today.zones.map((z) => z.needsCare), [false, true, false]);
    expect(today.defaultZoneId, 'B');
  });

  test('Zone B matches the design readings', () async {
    final b = await zoneB();

    expect(b.moisture.value, 28);
    expect(b.ph.value, 6.7);
    expect(b.temperature.value, 20.8);
    expect(b.nitrogen.value, 112);
    expect(b.phosphorus.value, 36);
    expect(b.potassium.value, 184);
  });

  test('every moisture series ends exactly at the current reading', () async {
    final today = await repo.getToday();

    for (final zone in today.zones) {
      for (final period in UsagePeriod.values) {
        final series = await repo.getMoistureSeries(zone.id, period);

        expect(
          series.points.last.y,
          zone.moisture.value,
          reason: 'zone ${zone.id} ${period.name}',
        );
      }
    }
  });

  test('Zone B moisture fell 7 points since 06:00', () async {
    final series = await repo.getMoistureSeries('B', UsagePeriod.today);

    expect(series.changeSince(360), closeTo(-7, 1e-9));
  });

  test('the periods have 118, 7 and 30 points', () async {
    final day = await repo.getMoistureSeries('A', UsagePeriod.today);
    final week = await repo.getMoistureSeries('A', UsagePeriod.week);
    final month = await repo.getMoistureSeries('A', UsagePeriod.month);

    expect(day.points, hasLength(118));
    expect(week.points, hasLength(7));
    expect(month.points, hasLength(30));
  });

  test('Zones A and C stay inside the target band all day', () async {
    for (final id in ['A', 'C']) {
      final series = await repo.getMoistureSeries(id, UsagePeriod.today);

      expect(
        series.ys.every((v) => v >= 35 && v <= 50),
        true,
        reason: 'zone $id',
      );
    }
  });

  test('an unknown zone is an error', () async {
    expect(
      () => repo.getMoistureSeries('Z', UsagePeriod.today),
      throwsArgumentError,
    );
  });

  test('the overview agrees with Zone B', () async {
    final b = await zoneB();
    final overview = await FakeGreenhouseRepository().getOverview();
    final alert = overview.alerts.first;

    expect(overview.roots.soilTemperature, b.temperature.value);
    expect(overview.roots.lowMoistureZone, 'Zone ${b.letter}');
    expect(alert.moisture, b.moisture.value);
    expect(alert.targetMin, b.moisture.min);
    expect(alert.targetMax, b.moisture.max);
    expect(alert.nextIrrigation.hour, b.nextIrrigation.hour);
    expect(alert.nextIrrigation.minute, b.nextIrrigation.minute);
  });

  test('the water page agrees with the soil moisture of every zone', () async {
    final today = await repo.getToday();
    final water = await FakeResourceUsageRepository().getWater(
      UsagePeriod.today,
    );

    for (final waterZone in water.zones) {
      final soil = today.zoneById(waterZone.letter)!;

      expect(waterZone.moisture, soil.moisture.value, reason: waterZone.letter);
    }
  });

  test(
    'the irrigation schedule agrees with the soil irrigation times',
    () async {
      final today = await repo.getToday();
      final snapshot = await FakeIrrigationRepository().getSnapshot();

      for (final cycle in snapshot.schedule.cycles) {
        final soil = today.zones.firstWhere(
          (z) => 'Zone ${z.letter}' == cycle.zoneName,
        );

        expect(cycle.hour, soil.nextIrrigation.hour, reason: cycle.zoneName);
        expect(
          cycle.minute,
          soil.nextIrrigation.minute,
          reason: cycle.zoneName,
        );
      }
    },
  );
}
