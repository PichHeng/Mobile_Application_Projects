import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:demo1/features/resources/data/models/trend_series.dart';

class SoilZone {
  const SoilZone({
    required this.letter,
    required this.name,
    required this.shortName,
    required this.bedName,
    required this.probe,
    required this.depthCm,
    required this.moisture,
    required this.temperature,
    required this.ph,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.nextIrrigation,
  });

  final String letter;

  /// "Leafy greens"
  final String name;

  /// "Greens" (សម្រាប់ tab)
  final String shortName;

  /// "Tomato bed"
  final String bedName;
  final String probe;
  final int depthCm;

  final RangedReading moisture;
  final RangedReading temperature;
  final RangedReading ph;
  final RangedReading nitrogen;
  final RangedReading phosphorus;
  final RangedReading potassium;

  final DailyTime nextIrrigation;

  String get id => letter;

  List<RangedReading> get _all => [
    moisture,
    temperature,
    ph,
    nitrogen,
    phosphorus,
    potassium,
  ];

  /// "Needs care" ពេលការអានណាមួយក្រៅ target (ស្មើព្រំដែនពិតជាក្នុង target)
  bool get needsCare => _all.any((r) => !r.isInRange);

  /// សំណើមក្រោម target។ ស្មើព្រំដែនពិតមិនទាន់ស្ងួត ដូច WaterZone.isDry
  bool get isDry => moisture.value < moisture.min;

  /// ចំនួនខ្វះពី target: 28 ទល់ 35 → 7។ ០ បើមិនស្ងួត
  double get moistureShortfall => isDry ? moisture.min - moisture.value : 0;
}

class SoilToday {
  const SoilToday(this.zones);

  final List<SoilZone> zones;

  SoilZone? zoneById(String id) {
    for (final z in zones) {
      if (z.id == id) return z;
    }
    return null;
  }

  /// តំបន់ដំបូងដែលត្រូវការការថែទាំ បើមិនមានទេ តំបន់ដំបូង
  String? get defaultZoneId {
    for (final z in zones) {
      if (z.needsCare) return z.id;
    }
    return zones.isEmpty ? null : zones.first.id;
  }

  /// តំបន់ស្ងួត តម្រៀបស្ងួតខ្លាំងជាងគេមុន។ ស្មើគ្នាតម្រៀបតាមអក្សរតំបន់
  /// (sort របស់ Dart មិនធានាលំដាប់ស្មើគ្នា ដូច្នេះត្រូវមានលក្ខខណ្ឌទីពីរ)
  List<SoilZone> get dryZones {
    final dry = zones.where((z) => z.isDry).toList();
    dry.sort((a, b) {
      final byShortfall = b.moistureShortfall.compareTo(a.moistureShortfall);
      return byShortfall != 0 ? byShortfall : a.letter.compareTo(b.letter);
    });
    return dry;
  }

  /// សីតុណ្ហភាពដីមធ្យម។ null បើគ្មានតំបន់
  double? get averageTemperature => zones.isEmpty
      ? null
      : zones.fold<double>(0, (sum, z) => sum + z.temperature.value) /
            zones.length;
}

class SoilSeries extends TrendSeries {
  const SoilSeries({
    required this.zoneId,
    required super.period,
    required super.reading,
    required super.points,
  });

  final String zoneId;
}
