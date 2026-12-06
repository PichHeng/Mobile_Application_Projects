import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:flutter/material.dart';

class TrendValueRow extends StatelessWidget {
  const TrendValueRow({
    super.key,
    required this.value,
    required this.suffix,
    this.change,
  });

  final String value;
  final String suffix;

  /// "↑ 1.2 °C since 06:00" ពី trendChangeLine
  final ({IconData? icon, String text})? change;

  @override
  Widget build(BuildContext context) {
    final change = this.change;

    return Row(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value, style: AppType.metricValue),
            const SizedBox(width: 6),
            Text(suffix, style: AppType.label),
          ],
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: change == null
                ? const SizedBox.shrink()
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (change.icon != null) ...[
                        Icon(change.icon, size: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                      ],
                      Flexible(
                        child: Text(
                          change.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
