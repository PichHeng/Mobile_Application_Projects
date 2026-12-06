import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/features/climate/data/models/climate_series.dart';
import 'package:demo1/features/climate/data/models/climate_trend.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/resources/presentation/trend_labels.dart';
import 'package:flutter/material.dart';

export 'package:demo1/features/resources/presentation/trend_labels.dart'
    show
        formatMinute,
        xLabelFor,
        xIntervalFor,
        changeAnchorX,
        sinceLabel,
        shownValue;

String metricLabel(ClimateMetric m) => switch (m) {
  ClimateMetric.temperature => 'Temperature',
  ClimateMetric.humidity => 'Humidity',
  ClimateMetric.light => 'Light · PPFD',
  ClimateMetric.co2 => 'Carbon dioxide',
};

IconData metricIcon(ClimateMetric m) => switch (m) {
  ClimateMetric.temperature => Icons.thermostat,
  ClimateMetric.humidity => Icons.water_drop_outlined,
  ClimateMetric.light => Icons.wb_sunny_outlined,
  ClimateMetric.co2 => Icons.air,
};

String metricUnit(ClimateMetric m) => switch (m) {
  ClimateMetric.temperature => '°C',
  ClimateMetric.humidity => '%',
  ClimateMetric.light => 'µmol/m²/s',
  ClimateMetric.co2 => 'ppm',
};

/// ខ្ញុំប្រើ "CO2" ធម្មតា ព្រោះមិនប្រាកដថា font មានអក្សរ ₂
String metricCaption(ClimateMetric m) => switch (m) {
  ClimateMetric.temperature => '°C · greenhouse average',
  ClimateMetric.humidity => '% RH · relative humidity',
  ClimateMetric.light => 'µmol/m²/s · at canopy',
  ClimateMetric.co2 => 'ppm · CO2 concentration',
};

/// "22–26 °C", "60–75% RH", "700–1,000 ppm"
String rangeText(ClimateMetric m, RangedReading r) {
  final range = '${formatReading(r.min)}–${formatReading(r.max)}';
  return m == ClimateMetric.humidity ? '$range% RH' : '$range ${metricUnit(m)}';
}

String targetText(ClimateTrend trend) =>
    'Target ${rangeText(trend.metric, trend.reading)}';

String trendsCaption(ClimateToday today) {
  final title = today.lastMinute < 12 * 60
      ? 'Morning trends'
      : "Today's trends";
  return '$title, ${formatMinute(today.firstMinute)}–'
      '${formatMinute(today.lastMinute)} · '
      '${today.sampleIntervalMinutes}-minute sample interval';
}

// ===== "A closer look" (ហៅមុខងារទូទៅ ជាមួយឯកតារបស់ metric) =====

String valueSuffix(ClimateSeries s) =>
    trendValueSuffix(s, metricUnit(s.metric));

({IconData? icon, String text})? changeLine(ClimateSeries s) =>
    trendChangeLine(s, metricUnit(s.metric));

// ===== Ventilation =====

/// អត្ថបទមកពី target ពិត មិនមែនអត្ថបទថេរ
String? ventilationText(ClimateToday today) {
  final temp = today.readingOf(ClimateMetric.temperature);
  final hum = today.readingOf(ClimateMetric.humidity);
  if (temp == null || hum == null) return null;

  if (!today.ventilationAuto) {
    return 'Ventilation is in Manual. Automatic fan control is off.';
  }
  return 'Ventilation is in Auto. Fans increase above '
      '${formatReading(temp.max)} °C or ${formatReading(hum.max)}% RH, '
      'helping protect a comfortable canopy.';
}
