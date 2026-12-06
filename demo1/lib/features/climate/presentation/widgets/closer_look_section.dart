import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/core/widgets/trend_line_chart.dart';
import 'package:demo1/features/climate/data/models/climate_series.dart';
import 'package:demo1/features/climate/data/models/climate_trend.dart';
import 'package:demo1/features/climate/presentation/climate_labels.dart';
import 'package:demo1/features/climate/presentation/viewmodels/climate_chart_view_model.dart';
import 'package:demo1/features/resources/presentation/widgets/period_card.dart';
import 'package:demo1/features/resources/presentation/widgets/trend_value_row.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CloserLookSection extends StatelessWidget {
  const CloserLookSection({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClimateChartViewModel>();

    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('A closer look', style: AppType.section),
            ),
            PopupMenuButton<ClimateMetric>(
              tooltip: 'Choose a measurement',
              onSelected: vm.selectMetric,
              itemBuilder: (_) => [
                for (final m in ClimateMetric.values)
                  PopupMenuItem(value: m, child: Text(metricLabel(m))),
              ],
              child: SizedBox(
                height: 44,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      metricLabel(vm.metric),
                      style: AppType.chip.copyWith(
                        color: AppColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    const Icon(
                      Icons.expand_more,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        PeriodCard<ClimateSeries>(
          title: metricLabel(vm.metric),
          period: vm.period,
          onPeriodChanged: vm.selectPeriod,
          data: vm.series,
          hasError: vm.error != null,
          onRetry: vm.load,
          headerBuilder: (s) {
            final shown = shownValue(s);
            return TrendValueRow(
              value: shown == null ? '–' : formatReading(shown),
              suffix: valueSuffix(s),
              change: changeLine(s),
            );
          },
          chartBuilder: (s) => TrendLineChart(
            points: s.points,
            bandMin: s.reading.min,
            bandMax: s.reading.max,
            xInterval: xIntervalFor(s.period),
            xLabel: xLabelFor(s.period),
            unit: metricUnit(s.metric),
          ),
          captionBuilder: (s) => Row(
            children: [
              const Icon(Icons.circle, size: 8, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Shaded band: target ${rangeText(s.metric, s.reading)}',
                  style: AppType.caption,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
