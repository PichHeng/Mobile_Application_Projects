import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/core/widgets/trend_line_chart.dart';
import 'package:demo1/features/resources/presentation/trend_labels.dart';
import 'package:demo1/features/resources/presentation/widgets/period_card.dart';
import 'package:demo1/features/resources/presentation/widgets/trend_value_row.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/presentation/soil_labels.dart';
import 'package:demo1/features/soil/presentation/viewmodels/soil_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SoilMoistureCard extends StatelessWidget {
  const SoilMoistureCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SoilViewModel>();
    final chart = vm.chart;
    final zone = vm.selectedZone;

    return PeriodCard<SoilSeries>(
      title: 'Soil moisture',
      period: chart.period,
      onPeriodChanged: chart.selectPeriod,
      data: chart.series,
      hasError: chart.error != null,
      onRetry: chart.load,
      headerBuilder: (s) {
        final shown = shownValue(s);
        return TrendValueRow(
          value: shown == null ? '–' : formatReading(shown),
          suffix: soilValueSuffix(s),
          change: trendChangeLine(s, 'pts'),
        );
      },
      chartBuilder: (s) => TrendLineChart(
        points: s.points,
        bandMin: s.reading.min,
        bandMax: s.reading.max,
        xInterval: xIntervalFor(s.period),
        xLabel: xLabelFor(s.period),
        unit: '%',
        rangePadding: 0.25,
      ),
      captionBuilder: (s) {
        final irrigation = zone == null
            ? ''
            : ' · ${nextIrrigationText(zone, vm.now)}';
        return Row(
          children: [
            const Icon(Icons.circle, size: 8, color: AppColors.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${moistureTargetText(s.reading)}$irrigation',
                style: AppType.caption,
              ),
            ),
          ],
        );
      },
    );
  }
}
