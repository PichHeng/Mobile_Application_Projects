import 'package:flutter/material.dart';
import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';
import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/plant_health/presentation/plants_labels.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/soil_fixtures.dart';

PlantObservation _observation({int plants = 2}) => PlantObservation(
  zoneId: 'B',
  status: ObservationStatus.watch,
  title: 'A subtle change in color',
  finding: 'Mild yellowing on lower leaves',
  affectedPlants: plants,
  camera: 'B-01',
  capturedAt: const DailyTime(9, 20),
);

const _dry = RangedReading(value: 28, min: 35, max: 50);
const _highPh = RangedReading(value: 6.7, min: 5.8, max: 6.5);

void main() {
  test('one plant is singular and many are plural', () {
    expect(plantCount(1), '1 plant');
    expect(plantCount(0), '0 plants');
    expect(plantCount(124), '124 plants');
  });

  test('the check text uses a padded clock time', () {
    expect(checkText(const DailyTime(9, 20)), 'Check 09:20');
    expect(checkText(const DailyTime(9, 5)), 'Check 09:05');
  });

  test('a gain shows an up arrow and the design wording', () {
    final change = weekChange(3);

    expect(change.icon, Icons.arrow_upward);
    expect(change.text, '3 pts this week');
  });

  test('a loss shows a down arrow and a single point is singular', () {
    expect(weekChange(-1).icon, Icons.arrow_downward);
    expect(weekChange(-1).text, '1 pt this week');
  });

  test('no change has no arrow', () {
    final change = weekChange(0);

    expect(change.icon, isNull);
    expect(change.text, 'No change this week');
  });

  test('the observation texts match the design', () {
    final o = _observation();

    expect(
      observationBody(o),
      'Mild yellowing on lower leaves in 2 plants. Compare with soil '
      'moisture and nutrients before deciding on treatment.',
    );
    expect(observationFooter(o), 'Camera B-01 · Today, 09:20');
    expect(observationStatusLabel(o.status), 'Watch');
    expect(observationStatusLabel(ObservationStatus.attention), 'Attention');
  });

  test('one affected plant is singular in the observation', () {
    expect(observationBody(_observation(plants: 1)), contains('in 1 plant.'));
  });

  test('the zone chip and row title match the design', () {
    const zone = ZonePlants(
      zoneId: 'B',
      name: 'Tomatoes',
      health: PlantHealthSummary(healthy: 1, watch: 0, attention: 0),
    );

    expect(zoneChipText(zone), 'Zone B · Tomatoes');
    expect(zoneRowTitle(zone), 'B · Tomatoes');
  });

  test('the counts skip groups that are zero', () {
    expect(
      zoneCountsText(
        const PlantHealthSummary(healthy: 54, watch: 2, attention: 0),
      ),
      '54 healthy · 2 watch',
    );
    expect(
      zoneCountsText(
        const PlantHealthSummary(healthy: 36, watch: 6, attention: 2),
      ),
      '36 healthy · 6 watch · 2 attention',
    );
    expect(
      zoneCountsText(
        const PlantHealthSummary(healthy: 24, watch: 0, attention: 0),
      ),
      '24 healthy',
    );
  });

  test('no plants at all has its own text', () {
    expect(
      zoneCountsText(
        const PlantHealthSummary(healthy: 0, watch: 0, attention: 0),
      ),
      'No plants yet',
    );
  });

  test('the roots step matches the design for a dry zone', () {
    final zone = makeZone(letter: 'B', moisture: _dry, ph: _highPh);

    expect(
      rootsStepText(zone),
      'Zone B is dry at 28% VWC, with pH 6.7. Confirm the readings and '
      'check irrigation.',
    );
    expect(reviewSoilLabel(zone), 'Review Zone B soil');
  });

  test('a zone that is only off on pH gets a pH step', () {
    final zone = makeZone(letter: 'A', ph: _highPh);

    expect(
      rootsStepText(zone),
      'Zone A pH is 6.7, outside its 5.8–6.5 target. Confirm the reading '
      'before adjusting feed.',
    );
  });

  test('a healthy zone has no roots step', () {
    expect(rootsStepText(makeZone()), isNull);
  });

  test('a dry zone wins over a pH problem in the same zone', () {
    final text = rootsStepText(makeZone(moisture: _dry, ph: _highPh))!;

    expect(text, contains('is dry at'));
  });

  test('the notes mention that observations are not a diagnosis', () {
    expect(diagnosisNote, contains('not a diagnosis'));
    expect(inspectTitle, 'Inspect the lower leaves');
    expect(rootsTitle, 'Start with the roots');
  });
}
