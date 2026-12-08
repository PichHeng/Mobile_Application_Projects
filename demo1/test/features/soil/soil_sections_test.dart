import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/presentation/widgets/bed_table.dart';
import 'package:demo1/features/soil/presentation/widgets/care_section.dart';
import 'package:demo1/features/soil/presentation/widgets/nutrients_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/soil_fixtures.dart';

const _dry = RangedReading(value: 28, min: 35, max: 50);
const _highPh = RangedReading(value: 6.7, min: 5.8, max: 6.5);
const _lowNitrogen = RangedReading(value: 112, min: 120, max: 180);

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

final _now = DateTime(2026, 6, 12, 9, 41);

void main() {
  group('NutrientsSection', () {
    testWidgets('shows the three nutrients with their values', (tester) async {
      await tester.pumpWidget(
        _wrap(NutrientsSection(zone: makeZone(nitrogen: _lowNitrogen))),
      );

      expect(find.text('Nutrients at the roots'), findsOneWidget);
      expect(find.text('mg/kg dry soil'), findsOneWidget);
      expect(find.text('Nitrogen'), findsOneWidget);
      expect(find.text('Phosphorus'), findsOneWidget);
      expect(find.text('Potassium'), findsOneWidget);
      expect(find.text('112'), findsOneWidget);
      expect(find.text('38'), findsOneWidget);
      expect(find.text('195'), findsOneWidget);
    });

    testWidgets('only the low nutrient is called slightly low', (tester) async {
      await tester.pumpWidget(
        _wrap(NutrientsSection(zone: makeZone(nitrogen: _lowNitrogen))),
      );

      expect(find.text('Slightly low'), findsOneWidget);
      expect(find.text('In range'), findsNWidgets(2));
    });

    testWidgets('shows the target of each nutrient', (tester) async {
      await tester.pumpWidget(_wrap(NutrientsSection(zone: makeZone())));

      expect(find.text('Target 120–180'), findsOneWidget);
      expect(find.text('Target 30–50'), findsOneWidget);
      expect(find.text('Target 180–250'), findsOneWidget);
    });

    testWidgets('shows the probe estimate warning', (tester) async {
      await tester.pumpWidget(_wrap(NutrientsSection(zone: makeZone())));

      expect(find.textContaining('probe estimates'), findsOneWidget);
    });

    testWidgets('a healthy zone has no slightly low label', (tester) async {
      await tester.pumpWidget(_wrap(NutrientsSection(zone: makeZone())));

      expect(find.text('Slightly low'), findsNothing);
      expect(find.text('In range'), findsNWidgets(3));
    });
  });

  group('BedTable', () {
    final today = SoilToday([
      makeZone(letter: 'A'),
      makeZone(letter: 'B', moisture: _dry, ph: _highPh),
      makeZone(letter: 'C'),
    ]);

    testWidgets('lists every zone with moisture and pH', (tester) async {
      await tester.pumpWidget(_wrap(BedTable(today: today, selectedId: 'B')));

      expect(find.text('A · Short A'), findsOneWidget);
      expect(find.text('B · Short B'), findsOneWidget);
      expect(find.text('C · Short C'), findsOneWidget);
      expect(find.text('28%'), findsOneWidget);
      expect(find.text('6.7'), findsOneWidget);
    });

    testWidgets('only the zone that needs care says so', (tester) async {
      await tester.pumpWidget(_wrap(BedTable(today: today, selectedId: 'B')));

      expect(find.text('Needs care'), findsOneWidget);
      expect(find.text('In range'), findsNWidgets(2));
    });

    testWidgets('shows the column headings', (tester) async {
      await tester.pumpWidget(_wrap(BedTable(today: today, selectedId: 'A')));

      for (final heading in ['ZONE', 'MOISTURE', 'PH', 'STATUS']) {
        expect(find.text(heading), findsOneWidget);
      }
    });
  });

  group('CareSection', () {
    testWidgets('a zone with dry soil and high pH shows both tips', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CareSection(
            zone: makeZone(letter: 'B', moisture: _dry, ph: _highPh),
            now: _now,
            onReview: () {},
          ),
        ),
      );

      expect(find.text('Give Zone B a little care'), findsOneWidget);
      expect(find.text('Check the drippers first'), findsOneWidget);
      expect(find.text('Confirm pH before adjusting feed'), findsOneWidget);
      expect(find.textContaining('before the 10:30'), findsOneWidget);
      expect(find.textContaining('slightly high pH'), findsOneWidget);
    });

    testWidgets('only the relevant tip is shown', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CareSection(
            zone: makeZone(ph: _highPh),
            now: _now,
            onReview: () {},
          ),
        ),
      );

      expect(find.text('Confirm pH before adjusting feed'), findsOneWidget);
      expect(find.text('Check the drippers first'), findsNothing);
    });

    testWidgets('the review button calls onReview', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          CareSection(
            zone: makeZone(moisture: _dry),
            now: _now,
            onReview: () => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Review water & irrigation'));

      expect(taps, 1);
    });

    testWidgets('a healthy zone shows nothing at all', (tester) async {
      await tester.pumpWidget(
        _wrap(CareSection(zone: makeZone(), now: _now, onReview: () {})),
      );

      expect(find.text('Give Zone A a little care'), findsNothing);
      expect(find.text('Review water & irrigation'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
