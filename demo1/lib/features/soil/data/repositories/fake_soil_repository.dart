import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/features/greenhouse/data/mock/mock_soil_zones.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/data/repositories/soil_repository.dart';
import 'package:demo1/features/soil/data/soil_history.dart';

class FakeSoilRepository implements SoilRepository {
  static const int _nowMinute = 581; // 09:41

  @override
  Future<SoilToday> getToday() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const SoilToday(mockSoilZones);
  }

  @override
  Future<SoilSeries> getMoistureSeries(
    String zoneId,
    UsagePeriod period,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final zone = mockSoilZones.firstWhere(
      (z) => z.id == zoneId,
      orElse: () => throw ArgumentError.value(zoneId, 'zoneId', 'unknown zone'),
    );

    final points = switch (period) {
      UsagePeriod.today => _today(zone),
      UsagePeriod.week => soilHistory(zone, 7),
      UsagePeriod.month => soilHistory(zone, 30),
    };

    return SoilSeries(
      zoneId: zone.id,
      period: period,
      reading: zone.moisture,
      points: points,
    );
  }

  List<ChartPoint> _today(SoilZone zone) {
    final anchors = _anchors(zone);
    // សំណាកគ្រប់ ៥ នាទី ពី 00:00 ដល់ 09:40 ហើយសំណាកចុងក្រោយនៅ 09:41
    final minutes = [for (var m = 0; m <= 580; m += 5) m, _nowMinute];
    return [
      for (final m in minutes)
        ChartPoint(m.toDouble(), _interpolate(anchors, m)),
    ];
  }

  /// ចំណុចយុថ្កា: B ធ្លាក់ពី 50 ទៅ 35 នៅ 06:00 ទៅ 28 → "↓ 7 pts since 06:00"
  List<(int, double)> _anchors(SoilZone zone) => switch (zone.id) {
    'A' => [
      (0, 44),
      (180, 43),
      (360, 43),
      (540, 42.5),
      (_nowMinute, zone.moisture.value),
    ],
    'B' => [
      (0, 50),
      (90, 48),
      (180, 45),
      (270, 41),
      (360, 35),
      (450, 31),
      (_nowMinute, zone.moisture.value),
    ],
    _ => [
      (0, 40),
      (180, 39),
      (360, 39),
      (540, 38.5),
      (_nowMinute, zone.moisture.value),
    ],
  };

  /// បន្ទាត់ត្រង់រវាងចំណុចយុថ្កា
  double _interpolate(List<(int, double)> anchors, int minute) {
    if (minute >= anchors.last.$1) return anchors.last.$2;

    for (var i = 1; i < anchors.length; i++) {
      final (m0, v0) = anchors[i - 1];
      final (m1, v1) = anchors[i];
      if (minute <= m1) {
        final t = (minute - m0) / (m1 - m0);
        return v0 + (v1 - v0) * t;
      }
    }
    return anchors.last.$2;
  }
}
