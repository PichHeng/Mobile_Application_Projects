import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:flutter/material.dart';

/// "1 plant", "124 plants"
String plantCount(int n) => n == 1 ? '1 plant' : '$n plants';

/// "All zones · 124 plants"
String allZonesText(PlantsToday today) =>
    'All zones · ${plantCount(today.totalPlants)}';

/// "Check 09:20"
String checkText(DailyTime time) => 'Check ${time.format()}';

/// "↑ 3 pts this week" (icon ញែកដោយឡែក)
({IconData? icon, String text}) weekChange(int pts) {
  if (pts == 0) return (icon: null, text: 'No change this week');

  final abs = pts.abs();
  return (
    icon: pts > 0 ? Icons.arrow_upward : Icons.arrow_downward,
    text: '$abs ${abs == 1 ? 'pt' : 'pts'} this week',
  );
}

String observationStatusLabel(ObservationStatus s) => switch (s) {
  ObservationStatus.watch => 'Watch',
  ObservationStatus.attention => 'Attention',
};

/// "Zone B · Tomatoes"
String zoneChipText(ZonePlants z) => 'Zone ${z.zoneId} · ${z.name}';

/// "Mild yellowing on lower leaves in 2 plants. Compare with ..."
String observationBody(PlantObservation o) =>
    '${o.finding} in ${plantCount(o.affectedPlants)}. '
    'Compare with soil moisture and nutrients before deciding on treatment.';

/// "Camera B-01 · Today, 09:20"
String observationFooter(PlantObservation o) =>
    'Camera ${o.camera} · Today, ${o.capturedAt.format()}';

// ===== Your next best steps =====

const String inspectTitle = 'Inspect the lower leaves';
const String inspectBody =
    'Check the undersides for pests and note whether yellowing is spreading.';
const String rootsTitle = 'Start with the roots';

/// null មានន័យថាដីមិនបង្ហាញបញ្ហា ដូច្នេះមិនមានជំហាន "roots"
String? rootsStepText(SoilZone z) {
  final ph = formatReading(z.ph.value);

  if (z.isDry) {
    return 'Zone ${z.letter} is dry at ${formatReading(z.moisture.value)}% '
        'VWC, with pH $ph. Confirm the readings and check irrigation.';
  }
  if (!z.ph.isInRange) {
    final range = '${formatReading(z.ph.min)}–${formatReading(z.ph.max)}';
    return 'Zone ${z.letter} pH is $ph, outside its $range target. '
        'Confirm the reading before adjusting feed.';
  }
  return null;
}

/// "Review Zone B soil"
String reviewSoilLabel(SoilZone z) => 'Review Zone ${z.letter} soil';

// ===== In every growing corner =====

/// "A · Leafy greens"
String zoneRowTitle(ZonePlants z) => '${z.zoneId} · ${z.name}';

/// "36 healthy · 6 watch · 2 attention" (រំលងផ្នែកដែលជាសូន្យ)
String zoneCountsText(PlantHealthSummary h) {
  final parts = [
    if (h.healthy > 0) '${h.healthy} healthy',
    if (h.watch > 0) '${h.watch} watch',
    if (h.attention > 0) '${h.attention} attention',
  ];
  return parts.isEmpty ? 'No plants yet' : parts.join(' · ');
}

const String diagnosisNote =
    'Visual observations are cues, not a diagnosis. Confirm changes with an '
    'in-person check before treating plants.';
