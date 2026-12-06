import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_radius.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/widgets/app_button.dart';
import 'package:demo1/core/widgets/pill_tabs.dart';
import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:flutter/material.dart';

/// សំបកប័ណ្ណដែលមាន tab Today / 7 days / Month ប្រើដោយ Energy, Water,
/// Fertilizer, Climate និង Soil។ ខុសគ្នាត្រង់ header, chart, caption និងបាតប័ណ្ណ
/// ដែលអ្នកប្រើផ្តល់ជា builder ហើយវាទទួលទិន្នន័យ T ពេលមានតែប៉ុណ្ណោះ
class PeriodCard<T> extends StatelessWidget {
  const PeriodCard({
    super.key,
    required this.title,
    required this.period,
    required this.onPeriodChanged,
    required this.data,
    required this.hasError,
    required this.onRetry,
    required this.headerBuilder,
    required this.chartBuilder,
    this.captionBuilder,
    this.footerBuilder,
    this.loadingHeight = 260,
  });

  final String title;
  final UsagePeriod period;
  final ValueChanged<UsagePeriod> onPeriodChanged;

  /// null មានន័យថាកំពុងផ្ទុក
  final T? data;
  final bool hasError;
  final VoidCallback onRetry;
  final double loadingHeight;

  final Widget Function(T data) headerBuilder;
  final Widget Function(T data) chartBuilder;
  final Widget? Function(T data)? captionBuilder;
  final Widget? Function(T data)? footerBuilder;

  static const _periods = [
    UsagePeriod.today,
    UsagePeriod.week,
    UsagePeriod.month,
  ];

  @override
  Widget build(BuildContext context) {
    final d = data;
    final caption = d == null ? null : captionBuilder?.call(d);
    final footer = d == null ? null : footerBuilder?.call(d);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppType.bodyStrong)),
              SizedBox(
                width: 210,
                child: PillTabs(
                  compact: true,
                  labels: const ['Today', '7 days', 'Month'],
                  selectedIndex: _periods.indexOf(period),
                  onChanged: (i) => onPeriodChanged(_periods[i]),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (hasError)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Could not load data', style: AppType.bodyStrong),
                const SizedBox(height: AppSpacing.md),
                AppButton(label: 'Try again', onPressed: onRetry),
              ],
            )
          else if (d == null)
            SizedBox(
              height: loadingHeight,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else ...[
            headerBuilder(d),
            const SizedBox(height: AppSpacing.lg),
            chartBuilder(d),
            if (caption != null) ...[
              const SizedBox(height: AppSpacing.sm),
              caption,
            ],
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.md),
              footer,
            ],
          ],
        ],
      ),
    );
  }
}
