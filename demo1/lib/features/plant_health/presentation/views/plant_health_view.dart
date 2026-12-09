import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/widgets/app_button.dart';
import 'package:demo1/core/widgets/readings_footer.dart';
import 'package:demo1/core/widgets/screen_top_bar.dart';
import 'package:demo1/core/widgets/section_header.dart';
// import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/plant_health/data/repositories/plants_repository.dart';
import 'package:demo1/features/plant_health/presentation/plant_photos.dart';
import 'package:demo1/features/plant_health/presentation/plants_labels.dart';
import 'package:demo1/features/plant_health/presentation/viewmodels/plants_view_model.dart';
import 'package:demo1/features/plant_health/presentation/widgets/health_summary_card.dart';
import 'package:demo1/features/plant_health/presentation/widgets/next_steps_card.dart';
import 'package:demo1/features/plant_health/presentation/widgets/observation_card.dart';
import 'package:demo1/features/plant_health/presentation/widgets/zone_corners.dart';
import 'package:demo1/features/soil/data/repositories/soil_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class PlantHealthView extends StatelessWidget {
  const PlantHealthView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => PlantsViewModel(
        ctx.read<PlantsRepository>(),
        ctx.read<SoilRepository>(),
      )..load(),
      child: const _PlantsBody(),
    );
  }
}

class _PlantsBody extends StatelessWidget {
  const _PlantsBody();

  /// មុខងារដែលមិនទាន់មានទំព័រ
  void _soon(BuildContext context, String what) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$what is coming soon')));
  }

  List<NextStep> _steps(BuildContext context, PlantsViewModel vm) {
    final today = vm.today;
    if (today == null) return const [];

    final soilZone = vm.observationSoilZone;
    final rootsText = soilZone == null ? null : rootsStepText(soilZone);

    return [
      if (today.observation != null)
        const NextStep(
          icon: Icons.center_focus_strong_outlined,
          title: inspectTitle,
          body: inspectBody,
        ),
      if (soilZone != null && rootsText != null)
        NextStep(
          icon: Icons.spa_outlined,
          warm: true,
          title: rootsTitle,
          body: rootsText,
          linkLabel: reviewSoilLabel(soilZone),
          onLink: () => context.go('/soil'),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlantsViewModel>();
    final today = vm.today;

    return Scaffold(
      body: SafeArea(
        child: today == null
            ? _Placeholder(vm: vm)
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  const ScreenTopBar(),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Growing, beautifully', style: AppType.headline),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Plant visual & health · Greenhouse 01',
                    style: AppType.label,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      const Icon(
                        Icons.eco_outlined,
                        size: 20,
                        color: AppColors.forestInk,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          allZonesText(today),
                          style: AppType.bodyStrong,
                        ),
                      ),
                      Text(checkText(today.lastCheck), style: AppType.caption),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  HealthSummaryCard(
                    health: today.summary,
                    changePts: today.healthyPercentChange,
                  ),
                  if (today.observation != null &&
                      today.zoneById(today.observation!.zoneId) != null) ...[
                    const SizedBox(height: AppSpacing.xl),
                    SectionHeader(
                      title: 'A closer look',
                      actionLabel: 'Visual history',
                      onAction: () => _soon(context, 'Visual history'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ObservationCard(
                      observation: today.observation!,
                      zone: today.zoneById(today.observation!.zoneId)!,
                      photoAsset: observationPhotoAsset,
                      onOpenImage: () => _soon(context, 'The image viewer'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  const Text('Your next best steps', style: AppType.section),
                  const SizedBox(height: AppSpacing.md),
                  NextStepsCard(
                    steps: _steps(context, vm),
                    onLog: () => _soon(context, 'Logging an observation'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: 'In every growing corner',
                    trailingText: '${today.zones.length} zones',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ZoneCorners(
                    zones: today.zones,
                    onTap: (z) => _soon(context, 'The zone details'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(diagnosisNote, style: AppType.caption),
                  const SizedBox(height: AppSpacing.xl),
                  ReadingsFooter(time: vm.now),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.vm});

  final PlantsViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (vm.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load data', style: AppType.bodyStrong),
              const SizedBox(height: AppSpacing.md),
              AppButton(label: 'Try again', onPressed: () => vm.load()),
            ],
          ),
        ),
      );
    }
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}
