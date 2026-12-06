import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/resources/presentation/viewmodels/period_report_view_model.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/data/repositories/soil_repository.dart';
import 'package:demo1/features/soil/presentation/viewmodels/soil_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/soil_fixtures.dart';

const _badPh = RangedReading(value: 6.9, min: 5.8, max: 6.5);

class _Repository implements SoilRepository {
  _Repository({required this.zones, this.shouldFail = false});

  final List<SoilZone> zones;
  final bool shouldFail;
  final List<String> seriesCalls = [];

  @override
  Future<SoilToday> getToday() async {
    if (shouldFail) throw Exception('offline');
    return SoilToday(zones);
  }

  @override
  Future<SoilSeries> getMoistureSeries(
    String zoneId,
    UsagePeriod period,
  ) async {
    seriesCalls.add('$zoneId-${period.name}');
    return SoilSeries(
      zoneId: zoneId,
      period: period,
      reading: const RangedReading(value: 1, min: 0, max: 2),
      points: const [ChartPoint(0, 1)],
    );
  }
}

_Repository _threeZones() => _Repository(
  zones: [
    makeZone(letter: 'A'),
    makeZone(letter: 'B', ph: _badPh),
    makeZone(letter: 'C'),
  ],
);

void main() {
  test('load picks the zone that needs care and loads its chart', () async {
    final repo = _threeZones();
    final vm = SoilViewModel(repo);

    await vm.load();

    expect(vm.selectedZoneId, 'B');
    expect(vm.selectedIndex, 1);
    expect(vm.chart.series?.zoneId, 'B');
    expect(repo.seriesCalls, ['B-today']);
    expect(vm.isLoading, false);
  });

  test('with no zone needing care the first zone is selected', () async {
    final repo = _Repository(
      zones: [
        makeZone(letter: 'A'),
        makeZone(letter: 'B'),
      ],
    );
    final vm = SoilViewModel(repo);

    await vm.load();

    expect(vm.selectedZoneId, 'A');
  });

  test('selecting a zone loads the chart for that zone', () async {
    final repo = _threeZones();
    final vm = SoilViewModel(repo);
    await vm.load();

    await vm.selectZone('C');

    expect(vm.selectedZoneId, 'C');
    expect(vm.selectedZone?.letter, 'C');
    expect(vm.chart.series?.zoneId, 'C');
    expect(repo.seriesCalls, ['B-today', 'C-today']);
  });

  test('selecting the current zone does not reload the chart', () async {
    final repo = _threeZones();
    final vm = SoilViewModel(repo);
    await vm.load();

    await vm.selectZone('B');

    expect(repo.seriesCalls, ['B-today']);
  });

  test('an unknown zone id is ignored', () async {
    final repo = _threeZones();
    final vm = SoilViewModel(repo);
    await vm.load();

    await vm.selectZone('Z');

    expect(vm.selectedZoneId, 'B');
    expect(repo.seriesCalls, ['B-today']);
  });

  test('the chosen period is kept when the zone changes', () async {
    final repo = _threeZones();
    final vm = SoilViewModel(repo);
    await vm.load();
    await vm.chart.selectPeriod(UsagePeriod.week);

    await vm.selectZone('A');

    expect(vm.chart.period, UsagePeriod.week);
    expect(vm.chart.series?.zoneId, 'A');
    expect(vm.chart.series?.period, UsagePeriod.week);
  });

  test('a failure to load sets an error and never asks for a chart', () async {
    final repo = _Repository(zones: const [], shouldFail: true);
    final vm = SoilViewModel(repo);

    await vm.load();

    expect(vm.today, isNull);
    expect(vm.error, ReportError.network);
    expect(vm.isLoading, false);
    expect(repo.seriesCalls, isEmpty);
  });

  test('loading again keeps the zone the user chose', () async {
    final repo = _threeZones();
    final vm = SoilViewModel(repo);
    await vm.load();
    await vm.selectZone('C');

    await vm.load();

    expect(vm.selectedZoneId, 'C');
    expect(repo.seriesCalls, hasLength(2));
  });

  test('changes in the chart notify listeners of the page', () async {
    final vm = SoilViewModel(_threeZones());
    await vm.load();
    var notified = 0;
    vm.addListener(() => notified++);

    await vm.chart.selectPeriod(UsagePeriod.month);

    expect(notified > 0, true);
  });

  test('disposing after a load does not throw', () async {
    final vm = SoilViewModel(_threeZones());
    await vm.load();

    expect(vm.dispose, returnsNormally);
  });

  test('with no zones nothing is selected', () async {
    final vm = SoilViewModel(_Repository(zones: const []));

    await vm.load();

    expect(vm.selectedZone, isNull);
    expect(vm.selectedIndex, 0);
  });
}
