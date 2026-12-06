import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/resources/presentation/widgets/period_card.dart';
import 'package:flutter/material.dart';

/// ប័ណ្ណ "usage" ដែលប្រើដោយ Energy, Water និង Fertilizer
class UsageCard extends StatelessWidget {
  const UsageCard({
    super.key,
    required this.title,
    required this.period,
    required this.onPeriodChanged,
    required this.series,
    required this.hasError,
    required this.onRetry,
    required this.unit,
    required this.chartBuilder,
    this.trailingBuilder,
    this.captionBuilder,
    this.footerBuilder,
    this.loadingHeight = 260,
  });

  final String title;
  final UsagePeriod period;
  final ValueChanged<UsagePeriod> onPeriodChanged;

  /// null មានន័យថាកំពុងផ្ទុក
  final UsageSeries? series;
  final bool hasError;
  final VoidCallback onRetry;
  final String unit;
  final double loadingHeight;

  final Widget Function(UsageSeries series) chartBuilder;
  final Widget? Function(UsageSeries series)? trailingBuilder;
  final String? Function(UsageSeries series)? captionBuilder;
  final Widget? Function(UsageSeries series)? footerBuilder;

  @override
  Widget build(BuildContext context) {
    return PeriodCard<UsageSeries>(
      title: title,
      period: period,
      onPeriodChanged: onPeriodChanged,
      data: series,
      hasError: hasError,
      onRetry: onRetry,
      loadingHeight: loadingHeight,
      headerBuilder: (s) =>
          _Header(series: s, unit: unit, trailing: trailingBuilder?.call(s)),
      chartBuilder: chartBuilder,
      captionBuilder: (s) {
        final text = captionBuilder?.call(s);
        return text == null ? null : Text(text, style: AppType.caption);
      },
      footerBuilder: footerBuilder,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.series,
    required this.unit,
    required this.trailing,
  });

  final UsageSeries series;
  final String unit;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(formatReading(series.total), style: AppType.metricValue),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    unit,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}
