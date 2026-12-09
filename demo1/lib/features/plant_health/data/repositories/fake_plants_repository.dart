import 'package:demo1/features/greenhouse/data/mock/mock_plants.dart';
import 'package:demo1/features/greenhouse/data/mock/mock_soil_zones.dart';
import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/plant_health/data/repositories/plants_repository.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';

class FakePlantsRepository implements PlantsRepository {
  @override
  Future<PlantsToday> getToday() async {
    await Future.delayed(const Duration(milliseconds: 400));

    return PlantsToday(
      // ឈ្មោះតំបន់មកពីបញ្ជីតំបន់រួម មិនសរសេរស្ទួន
      zones: [
        for (final z in mockSoilZones)
          ZonePlants(
            zoneId: z.letter,
            name: z.name,
            health:
                mockZoneHealth[z.letter] ??
                const PlantHealthSummary(healthy: 0, watch: 0, attention: 0),
          ),
      ],
      lastWeekHealthyPercent: mockLastWeekHealthyPercent,
      lastCheck: const DailyTime(9, 20),
      observation: const PlantObservation(
        zoneId: 'B',
        status: ObservationStatus.watch,
        title: 'A subtle change in color',
        finding: 'Mild yellowing on lower leaves',
        affectedPlants: 2,
        camera: 'B-01',
        capturedAt: DailyTime(9, 20),
      ),
    );
  }
}
