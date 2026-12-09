import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';

/// បូកសុខភាពរុក្ខជាតិរបស់តំបន់ជាច្រើនទៅជាសរុបតែមួយ
PlantHealthSummary summarizeHealth(Iterable<PlantHealthSummary> parts) {
  var healthy = 0;
  var watch = 0;
  var attention = 0;
  for (final p in parts) {
    healthy += p.healthy;
    watch += p.watch;
    attention += p.attention;
  }
  return PlantHealthSummary(
    healthy: healthy,
    watch: watch,
    attention: attention,
  );
}

class ZonePlants {
  const ZonePlants({
    required this.zoneId,
    required this.name,
    required this.health,
  });

  /// អក្សរតំបន់ ដូចគ្នានឹង SoilZone.id
  final String zoneId;
  final String name;
  final PlantHealthSummary health;

  int get total => health.total;

  /// មានរុក្ខជាតិត្រូវតាមដាន ឬត្រូវការការយកចិត្តទុកដាក់
  bool get hasConcern => health.watch + health.attention > 0;
}

enum ObservationStatus { watch, attention }

class PlantObservation {
  const PlantObservation({
    required this.zoneId,
    required this.status,
    required this.title,
    required this.finding,
    required this.affectedPlants,
    required this.camera,
    required this.capturedAt,
  });

  final String zoneId;
  final ObservationStatus status;

  /// "A subtle change in color"
  final String title;

  /// "Mild yellowing on lower leaves"
  final String finding;
  final int affectedPlants;

  /// "B-01"
  final String camera;

  /// ម៉ោងថ្ងៃនេះ
  final DailyTime capturedAt;
}

class PlantsToday {
  const PlantsToday({
    required this.zones,
    required this.lastWeekHealthyPercent,
    required this.lastCheck,
    this.observation,
  });

  final List<ZonePlants> zones;
  final int lastWeekHealthyPercent;
  final DailyTime lastCheck;

  /// null មានន័យថាគ្មានការសង្កេតពិសេស
  final PlantObservation? observation;

  PlantHealthSummary get summary => summarizeHealth(zones.map((z) => z.health));

  int get totalPlants => summary.total;

  /// +3 មានន័យថាសុខភាពប្រសើរឡើង ៣ ពិន្ទុធៀបនឹងសប្តាហ៍មុន
  int get healthyPercentChange =>
      summary.healthyPercent - lastWeekHealthyPercent;

  ZonePlants? zoneById(String id) {
    for (final z in zones) {
      if (z.zoneId == id) return z;
    }
    return null;
  }
}
