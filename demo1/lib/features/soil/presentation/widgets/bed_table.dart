import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_radius.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/presentation/soil_labels.dart';
import 'package:flutter/material.dart';

class BedTable extends StatelessWidget {
  const BedTable({super.key, required this.today, required this.selectedId});

  final SoilToday today;
  final String selectedId;

  static const double _moistureWidth = 76;
  static const double _phWidth = 40;
  static const double _statusWidth = 84;

  @override
  Widget build(BuildContext context) {
    final head = AppType.caption.copyWith(fontSize: 11, letterSpacing: 0.6);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('ZONE', style: head)),
              SizedBox(
                width: _moistureWidth,
                child: Text(
                  'MOISTURE',
                  style: head,
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: _phWidth,
                child: Text('PH', style: head, textAlign: TextAlign.right),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: _statusWidth,
                child: Text('STATUS', style: head, textAlign: TextAlign.right),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(color: AppColors.mintTint, height: 1),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < today.zones.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            _BedRow(
              zone: today.zones[i],
              selected: today.zones[i].id == selectedId,
            ),
          ],
        ],
      ),
    );
  }
}

class _BedRow extends StatelessWidget {
  const _BedRow({required this.zone, required this.selected});

  final SoilZone zone;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    Color? warn(bool inRange) => inRange ? null : AppColors.warning;

    return Row(
      children: [
        Expanded(
          child: Text(
            tabLabel(zone),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: selected
                ? AppType.bodyStrong.copyWith(fontSize: 14)
                : AppType.body.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        SizedBox(
          width: BedTable._moistureWidth,
          child: Text(
            '${formatReading(zone.moisture.value)}%',
            textAlign: TextAlign.right,
            style: AppType.body.copyWith(color: warn(zone.moisture.isInRange)),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: BedTable._phWidth,
          child: Text(
            formatReading(zone.ph.value),
            textAlign: TextAlign.right,
            style: AppType.body.copyWith(color: warn(zone.ph.isInRange)),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: BedTable._statusWidth,
          child: Text(
            zoneStatusLabel(zone),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.caption.copyWith(
              color: zone.needsCare ? AppColors.warning : AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
