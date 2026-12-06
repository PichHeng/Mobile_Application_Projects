import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:demo1/features/resources/data/models/trend_series.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:flutter/material.dart';

/// 581 -> "09:41"
String formatMinute(int minute) =>
    DailyTime(minute ~/ 60, minute % 60).format();

const _weekdays = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

/// label អ័ក្ស X: ថ្ងៃនេះជាម៉ោង, 7 ថ្ងៃជាឈ្មោះថ្ងៃ, ខែជាលេខថ្ងៃ
String Function(double x) xLabelFor(UsagePeriod p) => switch (p) {
  UsagePeriod.today => (x) => formatMinute(x.round()),
  UsagePeriod.week => (x) => _weekdays[x.round().clamp(0, 6).toInt()],
  UsagePeriod.month => (x) => '${x.round() + 1}',
};

/// label បង្ហាញត្រង់ x = 0, interval, 2×interval...
double xIntervalFor(UsagePeriod p) => switch (p) {
  UsagePeriod.today => 180,
  UsagePeriod.week => 2,
  UsagePeriod.month => 8,
};

bool _pastSix(TrendSeries s) => s.points.isNotEmpty && s.points.last.x >= 360;

/// ថ្ងៃនេះប្រៀបធៀបនឹង 06:00 (ឬ 00:00 បើមុនម៉ោង 06:00)។ ផ្សេងទៀតប្រៀបធៀបនឹងចំណុចដំបូង
double changeAnchorX(TrendSeries s) {
  if (s.points.isEmpty) return 0;
  if (s.period == UsagePeriod.today && _pastSix(s)) return 360;
  return s.points.first.x;
}

String sinceLabel(TrendSeries s) => switch (s.period) {
  UsagePeriod.today => _pastSix(s) ? '06:00' : '00:00',
  UsagePeriod.week => '7 days ago',
  UsagePeriod.month => '30 days ago',
};

/// លេខធំ: ថ្ងៃនេះជាតម្លៃបច្ចុប្បន្ន ផ្សេងទៀតជាមធ្យម
double? shownValue(TrendSeries s) =>
    s.period == UsagePeriod.today ? s.reading.value : s.average;

String trendValueSuffix(TrendSeries s, String unit) =>
    '$unit ${s.period == UsagePeriod.today ? 'now' : 'avg'}';

/// "↑ 1.2 °C since 06:00" (icon ញែកដោយឡែក)
({IconData? icon, String text})? trendChangeLine(TrendSeries s, String unit) {
  final change = s.changeSince(changeAnchorX(s));
  if (change == null) return null;

  // បង្គត់មួយខ្ទង់ ដើម្បីកុំឱ្យ 0.04 បង្ហាញជា "0.0 °C"
  final rounded = (change.abs() * 10).round() / 10;
  final since = sinceLabel(s);

  if (rounded == 0) return (icon: null, text: 'No change since $since');

  return (
    icon: change > 0 ? Icons.arrow_upward : Icons.arrow_downward,
    text: '${formatReading(rounded)} $unit since $since',
  );
}
