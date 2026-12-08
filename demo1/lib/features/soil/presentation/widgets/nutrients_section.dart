import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_radius.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/core/widgets/section_header.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/greenhouse/data/models/reading_level.dart';
import 'package:demo1/features/soil/data/models/nutrient.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/presentation/soil_labels.dart';
import 'package:flutter/material.dart';

class NutrientsSection extends StatelessWidget {
  const NutrientsSection({super.key, required this.zone});

  final SoilZone zone;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Nutrients at the roots',
          trailingText: 'mg/kg dry soil',
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < Nutrient.values.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _NutrientCard(
                  nutrient: Nutrient.values[i],
                  reading: zone.nutrient(Nutrient.values[i]),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(nutrientsNote, style: AppType.caption),
      ],
    );
  }
}

class _NutrientCard extends StatelessWidget {
  const _NutrientCard({required this.nutrient, required this.reading});

  final Nutrient nutrient;
  final RangedReading reading;

  @override
  Widget build(BuildContext context) {
    final level = levelOf(reading);
    final good = level == ReadingLevel.inRange;
    final tone = good ? AppColors.primary : AppColors.warning;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: good ? AppColors.mintTint : AppColors.creamAlert,
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: Text(
              nutrientSymbol(nutrient),
              style: AppType.bodyStrong.copyWith(
                color: good ? AppColors.forestInk : AppColors.warning,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(nutrientName(nutrient), style: AppType.label),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatReading(reading.value),
              maxLines: 1,
              style: AppType.metricValue.copyWith(fontSize: 30),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(nutrientTarget(reading), style: AppType.caption),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: good ? 0.25 : 0.35),
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              levelLabel(level),
              style: AppType.caption.copyWith(
                color: tone,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
