import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/plant_health/data/repositories/plants_repository.dart';
import 'package:demo1/features/plant_health/presentation/viewmodels/plants_view_model.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/resources/presentation/viewmodels/period_report_view_model.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/data/repositories/soil_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/soil_fixtures.dart';

const _dry = RangedReading(value: 28, min: 35, max: 50);

PlantsToday _plantsToday({bool withObservation = true}) => PlantsToday(
  zones: const [
    ZonePlants(
      zoneId: 'A',
      name: 'A name',
      health: PlantHealthSummary(healthy: 5, watch: 0, attention: 0),
    ),
    ZonePlants(
      zoneId: 'B',
      name: 'B name',
      health: PlantHealthSummary(healthy: 3, watch: 1, attention: 1),
    ),
  ],
  lastWeekHealthyPercent: 50,
  lastCheck: const DailyTime(9, 20),
  observation: withObservation
      ? const PlantObservation(
          zoneId: 'B',
          status: ObservationStatus.watch,
          title: 'Title',
          finding: 'Finding',
          affectedPlants: 2,
          camera: 'B-01',
          capturedAt: DailyTime(9, 20),
        )
      : null,
);

class _PlantsRepo implements PlantsRepository {
  _PlantsRepo({this.shouldFail = false, this.withObservation = true});

  final bool shouldFail;
  final bool withObservation;

  @override
  Future<PlantsToday> getToday() async {
    if (shouldFail) throw Exception('plants offline');
    return _plantsToday(withObservation: withObservation);
  }
}

class _SoilRepo implements SoilRepository {
  _SoilRepo({this.shouldFail = false});

  final bool shouldFail;

  @override
  Future<SoilToday> getToday() async {
    if (shouldFail) throw Exception('soil offline');
    return SoilToday([
      makeZone(letter: 'A'),
      makeZone(letter: 'B', moisture: _dry),
    ]);
  }

  @override
  Future<SoilSeries> getMoistureSeries(
    String zoneId,
    UsagePeriod period,
  ) async {
    return SoilSeries(
      zoneId: zoneId,
      period: period,
      reading: _dry,
      points: const [ChartPoint(0, 1)],
    );
  }
}

void main() {
  test('nothing is known before the data has loaded', () {
    final vm = PlantsViewModel(_PlantsRepo(), _SoilRepo());

    expect(vm.today, isNull);
    expect(vm.isLoading, true);
    expect(vm.observationSoilZone, isNull);
  });

  test(
    'load success fills the page and finds the soil of the observation',
    () async {
      final vm = PlantsViewModel(_PlantsRepo(), _SoilRepo());

      await vm.load();

      expect(vm.today?.totalPlants, 10);
      expect(vm.observationSoilZone?.letter, 'B');
      expect(vm.observationSoilZone?.isDry, true);
      expect(vm.error, isNull);
      expect(vm.isLoading, false);
    },
  );

  test('soil failing does not break the plants page', () async {
    final vm = PlantsViewModel(_PlantsRepo(), _SoilRepo(shouldFail: true));

    await vm.load();

    expect(vm.today, isNotNull);
    expect(vm.observationSoilZone, isNull);
    expect(vm.error, isNull);
    expect(vm.isLoading, false);
  });

  test('plants failing is an error even when soil works', () async {
    final vm = PlantsViewModel(_PlantsRepo(shouldFail: true), _SoilRepo());

    await vm.load();

    expect(vm.today, isNull);
    expect(vm.error, ReportError.network);
    expect(vm.isLoading, false);
  });

  test(
    'both failing is an error and does not leak an unhandled exception',
    () async {
      final vm = PlantsViewModel(
        _PlantsRepo(shouldFail: true),
        _SoilRepo(shouldFail: true),
      );

      await vm.load();

      expect(vm.error, ReportError.network);
      expect(vm.today, isNull);
    },
  );

  test('without an observation there is no soil zone to review', () async {
    final vm = PlantsViewModel(
      _PlantsRepo(withObservation: false),
      _SoilRepo(),
    );

    await vm.load();

    expect(vm.today?.observation, isNull);
    expect(vm.observationSoilZone, isNull);
  });

  test('now follows the injected clock', () {
    final vm = PlantsViewModel(
      _PlantsRepo(),
      _SoilRepo(),
      clock: () => DateTime(2026, 6, 12, 9, 41),
    );

    expect(vm.now, DateTime(2026, 6, 12, 9, 41));
  });

  test('loading again after a failure recovers', () async {
    final repo = _PlantsRepo(shouldFail: true);
    final vm = PlantsViewModel(repo, _SoilRepo());
    await vm.load();
    expect(vm.error, ReportError.network);

    final fixed = PlantsViewModel(_PlantsRepo(), _SoilRepo());
    await fixed.load();

    expect(fixed.error, isNull);
    expect(fixed.today, isNotNull);
  });
}
