import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_radius.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/widgets/icon_tile.dart';
import 'package:demo1/features/soil/data/models/care_tips.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/presentation/soil_labels.dart';
import 'package:flutter/material.dart';

class CareSection extends StatelessWidget {
  const CareSection({
    super.key,
    required this.zone,
    required this.now,
    required this.onReview,
  });

  final SoilZone zone;
  final DateTime now;
  final VoidCallback onReview;

  static IconData _icon(CareTip tip) => switch (tip) {
    CareTip.checkDrippers => Icons.water_drop_outlined,
    CareTip.confirmPh => Icons.science_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final tips = careTipsFor(zone);
    if (tips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(careTitle(zone), style: AppType.section),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            children: [
              for (var i = 0; i < tips.length; i++) ...[
                if (i > 0) ...[
                  const SizedBox(height: AppSpacing.md),
                  const Divider(color: AppColors.mintTint, height: 1),
                  const SizedBox(height: AppSpacing.md),
                ],
                _TipRow(
                  icon: _icon(tips[i]),
                  title: careTipTitle(tips[i]),
                  body: careTipBody(tips[i], zone, now),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: onReview,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Review water & irrigation'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(
          icon: icon,
          background: AppColors.creamAlert,
          color: AppColors.warning,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppType.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              Text(body, style: AppType.body),
            ],
          ),
        ),
      ],
    );
  }
}
