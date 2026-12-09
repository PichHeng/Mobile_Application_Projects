import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_radius.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/widgets/icon_tile.dart';
import 'package:flutter/material.dart';

class NextStep {
  const NextStep({
    required this.icon,
    required this.title,
    required this.body,
    this.warm = false,
    this.linkLabel,
    this.onLink,
  });

  final IconData icon;
  final String title;
  final String body;

  /// ពណ៌ក្រែម/ត្នោត (ជំហានទាក់ទងបញ្ហា) ជំនួសពណ៌បៃតងស្រាល
  final bool warm;
  final String? linkLabel;
  final VoidCallback? onLink;
}

class NextStepsCard extends StatelessWidget {
  const NextStepsCard({super.key, required this.steps, required this.onLog});

  final List<NextStep> steps;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (steps.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                'Nothing needs your attention right now.',
                style: AppType.body,
              ),
            ),
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: AppSpacing.md),
              const Divider(color: AppColors.mintTint, height: 1),
              const SizedBox(height: AppSpacing.md),
            ],
            _StepRow(step: steps[i]),
          ],
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton.icon(
            onPressed: onLog,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Log an observation'),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step});

  final NextStep step;

  @override
  Widget build(BuildContext context) {
    final link = step.linkLabel;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(
          icon: step.icon,
          background: step.warm ? AppColors.creamAlert : AppColors.mintTint,
          color: step.warm ? AppColors.warning : AppColors.forestInk,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(step.title, style: AppType.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              Text(step.body, style: AppType.body),
              if (link != null)
                TextButton(
                  onPressed: step.onLink,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 44),
                    alignment: Alignment.centerLeft,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        link,
                        style: AppType.chip.copyWith(
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward, size: 14),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
