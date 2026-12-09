import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_radius.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/widgets/plant_photo.dart';
import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/plant_health/presentation/plant_photos.dart';
import 'package:demo1/features/plant_health/presentation/plants_labels.dart';
import 'package:flutter/material.dart';

class ZoneCorners extends StatelessWidget {
  const ZoneCorners({super.key, required this.zones, required this.onTap});

  final List<ZonePlants> zones;
  final ValueChanged<ZonePlants> onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final zone in zones)
            InkWell(
              onTap: () => onTap(zone),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: _Row(zone: zone),
              ),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.zone});

  final ZonePlants zone;

  @override
  Widget build(BuildContext context) {
    // ព្រមានតែពេលមាន attention (watch តែមួយមិនធ្វើឱ្យព្រមាន)
    final alarming = zone.health.attention > 0;

    return Row(
      children: [
        PlantPhoto(
          asset: zonePhoto(zone.zoneId),
          width: 56,
          height: 56,
          borderRadius: AppRadius.small,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(zoneRowTitle(zone), style: AppType.bodyStrong),
              Text(
                zoneCountsText(zone.health),
                style: AppType.caption.copyWith(
                  color: alarming ? AppColors.warning : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(plantCount(zone.total), style: AppType.caption),
        const SizedBox(width: AppSpacing.xs),
        const Icon(Icons.chevron_right, size: 20, color: AppColors.forestInk),
      ],
    );
  }
}
