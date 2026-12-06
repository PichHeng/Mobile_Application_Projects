import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/greenhouse/data/models/reading_level.dart';
import 'package:demo1/features/resources/data/models/trend_series.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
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

/// "Next irrigation at 10:30" ឬ "Next irrigation tomorrow 10:30"
String nextIrrigationText(SoilZone z, DateTime now) {
  final next = z.nextIrrigation.nextOccurrence(now);
  final isToday =
      next.year == now.year && next.month == now.month && next.day == now.day;
  final time = z.nextIrrigation.format();
  return isToday
      ? 'Next irrigation at $time'
      : 'Next irrigation tomorrow $time';
}

/// "% VWC" ថ្ងៃនេះ ហើយ "% VWC avg" សម្រាប់ 7 ថ្ងៃ និងខែ
String soilValueSuffix(TrendSeries s) =>
    s.period == UsagePeriod.today ? '% VWC' : '% VWC avg';
