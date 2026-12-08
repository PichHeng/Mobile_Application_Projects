import 'package:demo1/features/greenhouse/data/mock/mock_climate.dart';
import 'package:demo1/features/greenhouse/data/mock/mock_energy.dart';
import 'package:demo1/features/greenhouse/data/mock/mock_fertilizer.dart';
import 'package:demo1/features/greenhouse/data/mock/mock_soil_zones.dart';
import 'package:demo1/features/greenhouse/data/mock/mock_water.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/greenhouse/data/overview_from_soil.dart';
import 'package:demo1/features/greenhouse/data/repositories/greenhouse_repository.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';

class FakeGreenhouseRepository implements GreenhouseRepository {
  /// [clock] និង [soil] សម្រាប់តេស្ត។ លំនាំដើមប្រើម៉ោងពិត និងបញ្ជីតំបន់រួម
  FakeGreenhouseRepository({DateTime Function()? clock, SoilToday? soil})
    : _clock = clock ?? DateTime.now,
      _soil = soil ?? const SoilToday(mockSoilZones);

  final DateTime Function() _clock;
  final SoilToday _soil;

  @override
  Future<GreenhouseClimate> getClimate() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return const GreenhouseClimate(
      temperature: mockTemperature,
      humidity: mockHumidity,
      light: mockLight,
      co2: mockCo2,
    );
  }

  @override
  Future<OverviewSummary> getOverview() async {
    await Future.delayed(const Duration(milliseconds: 400));

    final energyToday = mockEnergyTodayHourly.fold<double>(
      0,
      (sum, v) => sum + v,
    );
    final waterToday = mockWaterTodayHourly.fold<double>(
      0,
      (sum, v) => sum + v,
    );
    final fertilizerToday = mockFertilizerTodayHourly.fold<double>(
      0,
      (sum, v) => sum + v,
    );

    return OverviewSummary(
      zoneCount: _soil.zones.length,
      resources: ResourceSummary(
        energyKwh: energyToday,
        energyChangeVsYesterday:
            (energyToday - mockEnergyYesterday) / mockEnergyYesterday,
        waterLitres: waterToday,
        waterAllowanceUsed: waterToday / mockWaterAllowance,
        fertilizerLitres: fertilizerToday,
      ),
      health: const PlantHealthSummary(healthy: 114, watch: 8, attention: 2),
      roots: rootsFrom(_soil),
      alerts: alertsFrom(_soil, _clock()),
    );
  }
}
