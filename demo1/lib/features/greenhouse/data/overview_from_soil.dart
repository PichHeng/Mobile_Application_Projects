import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';

/// "At the roots": សីតុណ្ហភាពដីរបស់តំបន់ដែលស្ងួតខ្លាំងជាងគេ
/// បើគ្មានតំបន់ស្ងួត ប្រើសីតុណ្ហភាពមធ្យម ហើយ lowMoistureZone ជា null
///
/// គ្មានតំបន់ទាល់តែសោះ បោះ StateError ព្រោះបង្ហាញ "0 °C" ជាលេខក្លែងក្លាយ
RootsInsight rootsFrom(SoilToday today) {
  final average = today.averageTemperature;
  if (average == null) {
    throw StateError('Cannot summarise the roots without any soil zone');
  }

  final dry = today.dryZones;
  if (dry.isEmpty) return RootsInsight(soilTemperature: average);

  final driest = dry.first;
  return RootsInsight(
    soilTemperature: driest.temperature.value,
    lowMoistureZone: 'Zone ${driest.letter}',
  );
}

/// alert មួយក្នុងមួយតំបន់ស្ងួត ស្ងួតខ្លាំងជាងគេមុន
List<MoistureAlert> alertsFrom(SoilToday today, DateTime now) => [
  for (final zone in today.dryZones)
    MoistureAlert(
      zoneName: 'Zone ${zone.letter}',
      bedName: zone.bedName,
      moisture: zone.moisture.value,
      targetMin: zone.moisture.min,
      targetMax: zone.moisture.max,
      nextIrrigation: zone.nextIrrigation.nextOccurrence(now),
    ),
];
