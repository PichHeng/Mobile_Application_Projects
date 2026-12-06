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
