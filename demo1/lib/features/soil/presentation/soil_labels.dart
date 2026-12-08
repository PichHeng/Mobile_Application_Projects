import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/greenhouse/data/models/reading_level.dart';
import 'package:demo1/features/resources/data/models/trend_series.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/soil/data/models/care_tips.dart';
import 'package:demo1/features/soil/data/models/nutrient.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';

String levelLabel(ReadingLevel level) => switch (level) {
  ReadingLevel.low => 'Low',
  ReadingLevel.slightlyLow => 'Slightly low',
  ReadingLevel.inRange => 'In range',
  ReadingLevel.slightlyHigh => 'Slightly high',
  ReadingLevel.high => 'High',
};

String _range(RangedReading r) =>
    '${formatReading(r.min)}–${formatReading(r.max)}';

/// "Target 18–24 °C · In range"
String tempTargetText(RangedReading r) =>
    'Target ${_range(r)} °C · ${levelLabel(levelOf(r))}';

/// "Target 5.8–6.5 · Slightly high"
String phTargetText(RangedReading r) =>
    'Target ${_range(r)} · ${levelLabel(levelOf(r))}';

/// "Target 35–50% VWC"
String moistureTargetText(RangedReading r) => 'Target ${_range(r)}% VWC';

/// "A · Greens"
String tabLabel(SoilZone z) => '${z.letter} · ${z.shortName}';

/// "Zone B · Tomato bed"
String zoneTitle(SoilZone z) => 'Zone ${z.letter} · ${z.bedName}';

/// "Probe S-B02 · Depth 15 cm"
String zoneSubtitle(SoilZone z) => 'Probe ${z.probe} · Depth ${z.depthCm} cm';

String zoneStatusLabel(SoilZone z) => z.needsCare ? 'Needs care' : 'In range';

/// ម៉ោងស្រោចទឹកបន្ទាប់នៅថ្ងៃនេះឬអត់។ ស្មើពេលពិតប្រាកដ ចាត់ថាបានចាប់ផ្តើមហើយ
bool _isToday(SoilZone z, DateTime now) {
  final next = z.nextIrrigation.nextOccurrence(now);
  return next.year == now.year &&
      next.month == now.month &&
      next.day == now.day;
}

/// "Next irrigation at 10:30" ឬ "Next irrigation tomorrow 10:30"
String nextIrrigationText(SoilZone z, DateTime now) {
  final time = z.nextIrrigation.format();
  return _isToday(z, now)
      ? 'Next irrigation at $time'
      : 'Next irrigation tomorrow $time';
}

/// "% VWC" ថ្ងៃនេះ ហើយ "% VWC avg" សម្រាប់ 7 ថ្ងៃ និងខែ
String soilValueSuffix(TrendSeries s) =>
    s.period == UsagePeriod.today ? '% VWC' : '% VWC avg';

// ===== Nutrients =====

String nutrientName(Nutrient n) => switch (n) {
  Nutrient.nitrogen => 'Nitrogen',
  Nutrient.phosphorus => 'Phosphorus',
  Nutrient.potassium => 'Potassium',
};

String nutrientSymbol(Nutrient n) => switch (n) {
  Nutrient.nitrogen => 'N',
  Nutrient.phosphorus => 'P',
  Nutrient.potassium => 'K',
};

/// "Target 120–180"
String nutrientTarget(RangedReading r) => 'Target ${_range(r)}';

const String nutrientsNote =
    'N/P/K are probe estimates. Confirm with a soil test before '
    'changing the nutrient recipe.';

// ===== ដំបូន្មានថែទាំ =====

/// "Give Zone B a little care"
String careTitle(SoilZone z) => 'Give Zone ${z.letter} a little care';

String careTipTitle(CareTip tip) => switch (tip) {
  CareTip.checkDrippers => 'Check the drippers first',
  CareTip.confirmPh => 'Confirm pH before adjusting feed',
};

String careTipBody(CareTip tip, SoilZone zone, DateTime now) => switch (tip) {
  CareTip.checkDrippers => _drippersBody(zone, now),
  CareTip.confirmPh =>
    'A ${levelLabel(levelOf(zone.ph)).toLowerCase()} '
        'pH can affect nutrient uptake. '
        'Take a manual sample and compare.',
};

String _drippersBody(SoilZone zone, DateTime now) {
  final time = zone.nextIrrigation.format();
  return _isToday(zone, now)
      ? 'Look for a blocked emitter or dry patch before the $time '
            'irrigation cycle.'
      : 'Look for a blocked emitter or dry patch before tomorrow\'s $time '
            'irrigation cycle.';
}
