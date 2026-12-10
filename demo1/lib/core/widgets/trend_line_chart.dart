import 'dart:math' as math;

import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/utils/axis_scale.dart';
import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/core/utils/reading_format.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// បន្ទាត់ដែលមានតំបន់ស្រមោល (target band)
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({
    super.key,
    required this.points,
    required this.bandMin,
    required this.bandMax,
    required this.xInterval,
    required this.xLabel,
    this.unit = '',
    this.height = 200,
    this.rangePadding = 0.5,
  });

  final List<ChartPoint> points;
  final double bandMin;
  final double bandMax;

  /// label អ័ក្ស X បង្ហាញត្រង់ minX + k × xInterval ហើយចំណុចចុងក្រោយមាន label ជានិច្ច
  final double xInterval;
  final String Function(double x) xLabel;
  final String unit;
  final double height;

  /// គម្លាតរបស់អ័ក្ស Y ធៀបនឹងទទឹងទិន្នន័យ (Climate 0.5, Soil 0.25)
  final double rangePadding;

  /// "60%" ប៉ុន្តែ "28 °C" (ឯកតា % ភ្ជាប់ជាប់ ឯកតាផ្សេងមានដកឃ្លា)
  String _topLabel(String text) {
    if (unit.isEmpty) return text;
    return unit == '%' ? '$text$unit' : '$text $unit';
  }

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return SizedBox(height: height);

    final ys = points.map((p) => p.y);
    final lo = math.min(ys.reduce(math.min), bandMin);
    final hi = math.max(ys.reduce(math.max), bandMax);
    final range = niceRange(lo, hi, pad: rangePadding);

    final minX = points.first.x;
    final lastX = points.last.x;
    final maxX = lastX > minX ? lastX : minX + 1;

    final labelXs = axisLabelPositions(
      first: minX,
      last: lastX,
      interval: xInterval,
    );
    bool isLabelled(double x) => labelXs.any((p) => (p - x).abs() < 1e-6);

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: minX,
          maxX: maxX,
          minY: range.min,
          maxY: range.max,
          lineTouchData: LineTouchData(enabled: false),
          borderData: FlBorderData(show: false),
          rangeAnnotations: RangeAnnotations(
            horizontalRangeAnnotations: [
              HorizontalRangeAnnotation(
                y1: bandMin,
                y2: bandMax,
                color: AppColors.mintTint,
              ),
            ],
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: range.step,
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppColors.black.withValues(alpha: 0.06),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 52,
                interval: range.step,
                getTitlesWidget: (value, meta) {
                  final isTop = (value - range.max).abs() < 1e-9;
                  final text = formatReading(value);
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      isTop ? _topLabel(text) : text,
                      style: AppType.caption,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: xInterval,
                minIncluded: true,
                maxIncluded: true,
                getTitlesWidget: (value, meta) {
                  // បង្ហាញតែ label ដែលបានជ្រើសក្នុង axisLabelPositions
                  if (!isLabelled(value)) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(xLabel(value), style: AppType.caption),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [for (final p in points) FlSpot(p.x, p.y)],
              color: AppColors.primary,
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
