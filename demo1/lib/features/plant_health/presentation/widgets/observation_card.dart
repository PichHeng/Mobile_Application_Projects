import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_radius.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/widgets/plant_photo.dart';
import 'package:demo1/core/widgets/status_chip.dart';
import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/plant_health/presentation/plants_labels.dart';
import 'package:flutter/material.dart';

class ObservationCard extends StatelessWidget {
  const ObservationCard({
    super.key,
    required this.observation,
    required this.zone,
    required this.onOpenImage,
    this.photoAsset,
  });

  final PlantObservation observation;
  final ZonePlants zone;
  final VoidCallback onOpenImage;
  final String? photoAsset;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              PlantPhoto(asset: photoAsset, height: 220, borderRadius: 0),
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.forestInk,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    zoneChipText(zone),
                    style: AppType.chip.copyWith(color: AppColors.white),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Material(
                  color: AppColors.white,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Open image',
                    onPressed: onOpenImage,
                    icon: const Icon(
                      Icons.open_in_full,
                      size: 18,
                      color: AppColors.forestInk,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(observation.title, style: AppType.bodyStrong),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusChip(
                      label: observationStatusLabel(observation.status),
                      tone: ChipTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(observationBody(observation), style: AppType.body),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        observationFooter(observation),
                        style: AppType.caption,
                      ),
                    ),
                    TextButton(
                      onPressed: onOpenImage,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(0, 44),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Open image',
                            style: AppType.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward, size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
