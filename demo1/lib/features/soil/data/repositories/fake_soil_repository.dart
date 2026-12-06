import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/features/greenhouse/data/mock/mock_soil.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/data/repositories/soil_repository.dart';

class FakeSoilRepository implements SoilRepository {
  static const int _nowMinute = 581; // 09:41

  // ម៉ោងស្រោចទឹកត្រូវនឹងកាលវិភាគ Water (ស្ទួន ហើយនឹង unify មេរៀនក្រោយ)
  static const List<SoilZone> _zones = [
    SoilZone(
      letter: 'A',
      name: 'Leafy greens',
      shortName: 'Greens',
      bedName: 'Leafy greens bed',
      probe: 'S-A01',
      depthCm: 15,
      moisture: mockSoilMoistureA,
      temperature: mockSoilTempA,
      ph: mockSoilPhA,
      nitrogen: mockSoilNitrogenA,
      phosphorus: mockSoilPhosphorusA,
      potassium: mockSoilPotassiumA,
      nextIrrigation: DailyTime(11, 0),
    ),
    SoilZone(
      letter: 'B',
      name: 'Tomatoes',
      shortName: 'Tomatoes',
      bedName: 'Tomato bed',
      probe: 'S-B02',
      depthCm: 15,
      moisture: mockSoilMoistureB,
      temperature: mockSoilTempB,
      ph: mockSoilPhB,
      nitrogen: mockSoilNitrogenB,
      phosphorus: mockSoilPhosphorusB,
      potassium: mockSoilPotassiumB,
      nextIrrigation: DailyTime(10, 30),
    ),
    SoilZone(
      letter: 'C',
      name: 'Herbs',
      shortName: 'Herbs',
      bedName: 'Herb bed',
      probe: 'S-C01',
      depthCm: 15,
      moisture: mockSoilMoistureC,
      temperature: mockSoilTempC,
      ph: mockSoilPhC,
      nitrogen: mockSoilNitrogenC,
      phosphorus: mockSoilPhosphorusC,
      potassium: mockSoilPotassiumC,
      nextIrrigation: DailyTime(11, 30),
    ),
  ];

  @override
  Future<SoilToday> getToday() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const SoilToday(_zones);
  }

  @override
  Future<SoilSeries> getMoistureSeries(
    String zoneId,
    UsagePeriod period,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final zone = _zones.firstWhere(
      (z) => z.id == zoneId,
      orElse: () => throw ArgumentError.value(zoneId, 'zoneId', 'unknown zone'),
    );

    final points = switch (period) {
      UsagePeriod.today => _today(zone),
      UsagePeriod.week => _history(zone, 7),
      UsagePeriod.month => _history(zone, 30),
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

  /// ថ្ងៃមុនៗ: មធ្យម ± ភាពប្រែប្រួលកំណត់ជាមុន។ ថ្ងៃចុងក្រោយ = តម្លៃបច្ចុប្បន្ន
  List<ChartPoint> _history(SoilZone zone, int count) {
    final base = zone.id == 'A' ? 43.0 : (zone.id == 'B' ? 40.0 : 39.0);
    const spread = 1.2;

    return [
      for (var i = 0; i < count - 1; i++)
        ChartPoint(i.toDouble(), base + (((i * 7) % 11) - 5) * spread),
      ChartPoint((count - 1).toDouble(), zone.moisture.value),
    ];
  }

  /// បន្ទាត់ត្រង់រវាងចំណុចយុថ្កា (ចម្លងពី Climate: លើកទី ២)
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
