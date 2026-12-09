import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:flutter_test/flutter_test.dart';

PlantHealthSummary _h(int healthy, int watch, int attention) =>
    PlantHealthSummary(healthy: healthy, watch: watch, attention: attention);

ZonePlants _zone(String id, PlantHealthSummary h) =>
    ZonePlants(zoneId: id, name: 'Zone $id name', health: h);

PlantsToday _today({int lastWeek = 89}) => PlantsToday(
  zones: [
    _zone('A', _h(54, 2, 0)),
    _zone('B', _h(36, 6, 2)),
    _zone('C', _h(24, 0, 0)),
  ],
  lastWeekHealthyPercent: lastWeek,
  lastCheck: const DailyTime(9, 20),
);

void main() {
  test('summarizeHealth adds every group of every zone', () {
    final total = summarizeHealth([_h(54, 2, 0), _h(36, 6, 2), _h(24, 0, 0)]);

    expect(total.healthy, 114);
    expect(total.watch, 8);
    expect(total.attention, 2);
    expect(total.total, 124);
  });

  test('summarizeHealth of nothing is all zeros', () {
    final total = summarizeHealth(const []);

    expect(total.total, 0);
    expect(total.healthyPercent, 0);
  });

  test('a zone knows its total and whether it has a concern', () {
    expect(_zone('A', _h(54, 2, 0)).total, 56);
    expect(_zone('A', _h(54, 2, 0)).hasConcern, true);
    expect(_zone('C', _h(24, 0, 0)).hasConcern, false);
    expect(_zone('X', _h(10, 0, 1)).hasConcern, true);
  });

  test('the whole day sums to the design numbers', () {
    final today = _today();

    expect(today.summary.healthy, 114);
    expect(today.summary.watch, 8);
    expect(today.summary.attention, 2);
    expect(today.totalPlants, 124);
    expect(today.summary.healthyPercent, 92);
  });

  test('the change is this weeks percent minus last weeks', () {
    expect(_today(lastWeek: 89).healthyPercentChange, 3);
    expect(_today(lastWeek: 92).healthyPercentChange, 0);
    expect(_today(lastWeek: 95).healthyPercentChange, -3);
  });

  test('zoneById finds a zone and returns null for an unknown id', () {
    final today = _today();

    expect(today.zoneById('B')?.total, 44);
    expect(today.zoneById('Z'), isNull);
  });

  test('without an observation there is none', () {
    expect(_today().observation, isNull);
  });
}
