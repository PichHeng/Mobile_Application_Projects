import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_radius.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/widgets/segmented_bar.dart';
import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/plant_health/presentation/plants_labels.dart';
import 'package:flutter/material.dart';

/// ប័ណ្ណសុខភាពរុក្ខជាតិ (ស្រដៀង HealthCard នៅ Overview តែមានបន្ថែមចំនួន ៣ ខាងក្រោម)
class HealthSummaryCard extends StatelessWidget {
  const HealthSummaryCard({
    super.key,
    required this.health,
    required this.changePts,
  });

  final PlantHealthSummary health;
  final int changePts;

  @override
  Widget build(BuildContext context) {
    final soft = AppColors.white.withValues(alpha: 0.7);
    final change = weekChange(changePts);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.forestInk,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Healthy plants',
                      style: AppType.label.copyWith(color: soft),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${health.healthyPercent}%',
                          style: AppType.metricValue.copyWith(
                            color: AppColors.white,
                            fontSize: 52,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        if (change.icon != null) ...[
                          Icon(change.icon, size: 14, color: soft),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            change.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.caption.copyWith(color: soft),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.eco_outlined, size: 36, color: soft),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedBar(
            segments: [
              BarSegment(health.healthy, AppColors.healthHealthy),
              BarSegment(health.watch, AppColors.healthWatch),
              BarSegment(health.attention, AppColors.healthAttenstion),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Count(value: health.healthy, label: 'Healthy'),
              _Count(value: health.watch, label: 'Watch'),
              _Count(value: health.attention, label: 'Attention'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: AppType.metricValue.copyWith(
            color: AppColors.white,
            fontSize: 28,
          ),
        ),
        Text(
          label,
          style: AppType.caption.copyWith(
            color: AppColors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
