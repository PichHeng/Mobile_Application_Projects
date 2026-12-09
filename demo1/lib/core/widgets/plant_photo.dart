import 'package:demo1/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// រូបថតពី asset។ បើគ្មាន asset ឬឯកសារបាត់ បង្ហាញប្រអប់ជំនួស
class PlantPhoto extends StatelessWidget {
  const PlantPhoto({
    super.key,
    this.asset,
    this.width,
    this.height,
    this.borderRadius = 16,
  });

  final String? asset;
  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final path = asset;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: path == null
            ? const _Placeholder()
            : Image.asset(
                path,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const _Placeholder(),
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.mintTint,
      child: Center(
        child: Icon(Icons.spa_outlined, color: AppColors.primary, size: 28),
      ),
    );
  }
}
