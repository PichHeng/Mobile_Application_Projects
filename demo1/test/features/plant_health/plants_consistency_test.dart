import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/greenhouse/data/repositories/fake_greenhouse_repository.dart';
import 'package:demo1/features/plant_health/data/repositories/fake_plants_repository.dart';
import 'package:demo1/features/soil/data/repositories/fake_soil_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final plants = FakePlantsRepository();

  test('the three zones add up to the design numbers', () async {
    final today = await plants.getToday();

    expect(today.summary.healthy, 114);
    expect(today.summary.watch, 8);
    expect(today.summary.attention, 2);
    expect(today.totalPlants, 124);
    expect(today.summary.healthyPercent, 92);
  });

  test('the zones hold 56, 44 and 24 plants', () async {
    final today = await plants.getToday();

    expect(today.zones.map((z) => z.total), [56, 44, 24]);
  });

  test('the overview health is exactly the sum of the plant zones', () async {
    final today = await plants.getToday();
    final overview = await FakeGreenhouseRepository().getOverview();

    expect(overview.health.healthy, today.summary.healthy);
    expect(overview.health.watch, today.summary.watch);
    expect(overview.health.attention, today.summary.attention);
    expect(overview.health.healthyPercent, today.summary.healthyPercent);
  });

  test('the overview health follows the plants that are given', () async {
    final repo = FakeGreenhouseRepository(
      plants: const [
        PlantHealthSummary(healthy: 8, watch: 1, attention: 1),
        PlantHealthSummary(healthy: 10, watch: 0, attention: 0),
      ],
    );

    final overview = await repo.getOverview();

    expect(overview.health.total, 20);
    expect(overview.health.healthy, 18);
    expect(overview.health.healthyPercent, 90);
  });

  test('the plant zones share letters and names with the soil zones', () async {
    final today = await plants.getToday();
    final soil = await FakeSoilRepository().getToday();

    expect(today.zones.map((z) => z.zoneId), soil.zones.map((z) => z.id));
    expect(today.zones.map((z) => z.name), soil.zones.map((z) => z.name));
  });

  test(
    'the observation belongs to a zone that exists in plants and soil',
    () async {
      final today = await plants.getToday();
      final soil = await FakeSoilRepository().getToday();
      final zoneId = today.observation!.zoneId;

      expect(today.zoneById(zoneId), isNotNull);
      expect(soil.zoneById(zoneId), isNotNull);
    },
  );

  test('the observation matches the design', () async {
    final o = (await plants.getToday()).observation!;

    expect(o.zoneId, 'B');
    expect(o.title, 'A subtle change in color');
    expect(o.affectedPlants, 2);
    expect(o.camera, 'B-01');
  });

  test('healthy plants are up 3 points this week', () async {
    final today = await plants.getToday();

    expect(today.healthyPercentChange, 3);
  });
}
