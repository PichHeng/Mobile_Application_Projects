import 'package:demo1/core/constants/app_colors.dart';
import 'package:demo1/core/constants/app_spacing.dart';
import 'package:demo1/core/theme/app_type.dart';
import 'package:demo1/core/utils/reading_format.dart';
import 'package:demo1/core/widgets/app_button.dart';
import 'package:demo1/core/widgets/metric_card.dart';
import 'package:demo1/core/widgets/pill_tabs.dart';
import 'package:demo1/core/widgets/readings_footer.dart';
import 'package:demo1/core/widgets/screen_top_bar.dart';
import 'package:demo1/core/widgets/section_header.dart';
import 'package:demo1/core/widgets/status_chip.dart';
import 'package:demo1/features/soil/data/models/care_tips.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/data/repositories/soil_repository.dart';
import 'package:demo1/features/soil/presentation/soil_labels.dart';
import 'package:demo1/features/soil/presentation/viewmodels/soil_view_model.dart';
import 'package:demo1/features/soil/presentation/widgets/bed_table.dart';
import 'package:demo1/features/soil/presentation/widgets/care_section.dart';
import 'package:demo1/features/soil/presentation/widgets/nutrients_section.dart';
import 'package:demo1/features/soil/presentation/widgets/soil_moisture_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class SoilView extends StatelessWidget {
  const SoilView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => SoilViewModel(ctx.read<SoilRepository>())..load(),
      child: const _SoilBody(),
    );
  }
}

class _SoilBody extends StatelessWidget {
  const _SoilBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SoilViewModel>();
    final today = vm.today;
    final zone = vm.selectedZone;

    return Scaffold(
      body: SafeArea(
        child: (today == null || zone == null)
            ? _Placeholder(vm: vm)
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  const ScreenTopBar(),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Good things take root', style: AppType.headline),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Soil monitoring · Root-zone conditions',
                    style: AppType.label,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PillTabs(
                    labels: [for (final z in today.zones) tabLabel(z)],
                    selectedIndex: vm.selectedIndex,
                    onChanged: (i) => vm.selectZone(today.zones[i].id),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _ZoneHeader(zone: zone),
                  const SizedBox(height: AppSpacing.md),
                  const SoilMoistureCard(),
                  const SizedBox(height: AppSpacing.md),
                  _TempPhRow(zone: zone),
                  const SizedBox(height: AppSpacing.xl),
                  NutrientsSection(zone: zone),
                  const SizedBox(height: AppSpacing.xl),
                  const SectionHeader(title: 'Every bed, at a glance'),
                  const SizedBox(height: AppSpacing.md),
                  BedTable(today: today, selectedId: zone.id),
                  if (careTipsFor(zone).isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    CareSection(
                      zone: zone,
                      now: vm.now,
                      onReview: () => context.go('/overview/resources/water'),
                    ),
                  ],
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

  final SoilViewModel vm;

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
    if (vm.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    return const Center(
      child: Text('No soil probes yet', style: AppType.bodyStrong),
    );
  }
}

class _ZoneHeader extends StatelessWidget {
  const _ZoneHeader({required this.zone});

  final SoilZone zone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(zoneTitle(zone), style: AppType.section),
              Text(zoneSubtitle(zone), style: AppType.caption),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        StatusChip(
          label: zoneStatusLabel(zone),
          tone: zone.needsCare ? ChipTone.warning : ChipTone.good,
        ),
      ],
    );
  }
}

class _TempPhRow extends StatelessWidget {
  const _TempPhRow({required this.zone});

  final SoilZone zone;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: MetricCard(
              label: 'Soil temperature',
              icon: Icons.thermostat,
              value: formatReading(zone.temperature.value),
              unit: '°C',
              targetText: tempTargetText(zone.temperature),
              isInRange: zone.temperature.isInRange,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: MetricCard(
              label: 'Soil pH',
              icon: Icons.science_outlined,
              value: formatReading(zone.ph.value),
              unit: 'pH',
              targetText: phTargetText(zone.ph),
              isInRange: zone.ph.isInRange,
            ),
          ),
        ],
      ),
    );
  }
}
