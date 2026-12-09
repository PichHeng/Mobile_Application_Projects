import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/plant_health/presentation/widgets/health_summary_card.dart';
import 'package:demo1/features/plant_health/presentation/widgets/next_steps_card.dart';
import 'package:demo1/features/plant_health/presentation/widgets/observation_card.dart';
import 'package:demo1/features/plant_health/presentation/widgets/zone_corners.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

const _zoneB = ZonePlants(
  zoneId: 'B',
  name: 'Tomatoes',
  health: PlantHealthSummary(healthy: 36, watch: 6, attention: 2),
);

const _observation = PlantObservation(
  zoneId: 'B',
  status: ObservationStatus.watch,
  title: 'A subtle change in color',
  finding: 'Mild yellowing on lower leaves',
  affectedPlants: 2,
  camera: 'B-01',
  capturedAt: DailyTime(9, 20),
);

void main() {
  group('HealthSummaryCard', () {
    testWidgets('shows the percent, the change and the three counts', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const HealthSummaryCard(
            health: PlantHealthSummary(healthy: 114, watch: 8, attention: 2),
            changePts: 3,
          ),
        ),
      );

      expect(find.text('92%'), findsOneWidget);
      expect(find.text('3 pts this week'), findsOneWidget);
      expect(find.text('114'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Healthy'), findsOneWidget);
      expect(find.text('Watch'), findsOneWidget);
      expect(find.text('Attention'), findsOneWidget);
    });

    testWidgets('no plants does not crash', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const HealthSummaryCard(
            health: PlantHealthSummary(healthy: 0, watch: 0, attention: 0),
            changePts: 0,
          ),
        ),
      );

      expect(find.text('0%'), findsOneWidget);
      expect(find.text('No change this week'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('ObservationCard', () {
    testWidgets('shows the zone chip, the status and the texts', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ObservationCard(
            observation: _observation,
            zone: _zoneB,
            onOpenImage: () {},
          ),
        ),
      );

      expect(find.text('Zone B · Tomatoes'), findsOneWidget);
      expect(find.text('A subtle change in color'), findsOneWidget);
      expect(find.text('Watch'), findsOneWidget);
      expect(find.textContaining('in 2 plants.'), findsOneWidget);
      expect(find.text('Camera B-01 · Today, 09:20'), findsOneWidget);
    });

    testWidgets('both open controls call onOpenImage', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          ObservationCard(
            observation: _observation,
            zone: _zoneB,
            onOpenImage: () => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Open image'));
      await tester.tap(find.byTooltip('Open image'));

      expect(taps, 2);
    });
  });

  group('NextStepsCard', () {
    testWidgets('shows each step and the log button', (tester) async {
      var logs = 0;
      var links = 0;
      await tester.pumpWidget(
        _wrap(
          NextStepsCard(
            onLog: () => logs++,
            steps: [
              const NextStep(
                icon: Icons.visibility_outlined,
                title: 'Inspect the lower leaves',
                body: 'First body',
              ),
              NextStep(
                icon: Icons.spa_outlined,
                warm: true,
                title: 'Start with the roots',
                body: 'Second body',
                linkLabel: 'Review Zone B soil',
                onLink: () => links++,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Inspect the lower leaves'), findsOneWidget);
      expect(find.text('Start with the roots'), findsOneWidget);

      await tester.tap(find.text('Review Zone B soil'));
      await tester.tap(find.text('Log an observation'));

      expect(links, 1);
      expect(logs, 1);
    });

    testWidgets('with no steps it says nothing needs attention', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(NextStepsCard(steps: const [], onLog: () {})),
      );

      expect(
        find.text('Nothing needs your attention right now.'),
        findsOneWidget,
      );
      expect(find.text('Log an observation'), findsOneWidget);
    });
  });

  group('ZoneCorners', () {
    final zones = [
      const ZonePlants(
        zoneId: 'A',
        name: 'Leafy greens',
        health: PlantHealthSummary(healthy: 54, watch: 2, attention: 0),
      ),
      _zoneB,
      const ZonePlants(
        zoneId: 'C',
        name: 'Herbs',
        health: PlantHealthSummary(healthy: 24, watch: 0, attention: 0),
      ),
    ];

    testWidgets('lists each zone with its counts and total', (tester) async {
      await tester.pumpWidget(_wrap(ZoneCorners(zones: zones, onTap: (_) {})));

      expect(find.text('A · Leafy greens'), findsOneWidget);
      expect(find.text('54 healthy · 2 watch'), findsOneWidget);
      expect(find.text('56 plants'), findsOneWidget);
      expect(find.text('B · Tomatoes'), findsOneWidget);
      expect(find.text('36 healthy · 6 watch · 2 attention'), findsOneWidget);
      expect(find.text('44 plants'), findsOneWidget);
      expect(find.text('24 healthy'), findsOneWidget);
    });

    testWidgets('tapping a row reports that zone', (tester) async {
      ZonePlants? tapped;
      await tester.pumpWidget(
        _wrap(ZoneCorners(zones: zones, onTap: (z) => tapped = z)),
      );

      await tester.tap(find.text('B · Tomatoes'));

      expect(tapped?.zoneId, 'B');
    });
  });
}
