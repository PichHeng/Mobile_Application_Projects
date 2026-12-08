import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/soil/data/models/care_tips.dart';
import 'package:demo1/features/soil/data/models/nutrient.dart';
import 'package:demo1/features/soil/presentation/soil_labels.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/soil_fixtures.dart';

RangedReading _ph(double v) => RangedReading(value: v, min: 5.8, max: 6.5);

void main() {
  final morning = DateTime(2026, 6, 12, 9, 41);

  test('nutrient names and symbols match the design', () {
    expect(nutrientName(Nutrient.nitrogen), 'Nitrogen');
    expect(nutrientName(Nutrient.phosphorus), 'Phosphorus');
    expect(nutrientName(Nutrient.potassium), 'Potassium');
    expect(nutrientSymbol(Nutrient.nitrogen), 'N');
    expect(nutrientSymbol(Nutrient.phosphorus), 'P');
    expect(nutrientSymbol(Nutrient.potassium), 'K');
  });

  test('the nutrient target text matches the design', () {
    expect(
      nutrientTarget(const RangedReading(value: 112, min: 120, max: 180)),
      'Target 120–180',
    );
  });

  test('the care title names the zone', () {
    expect(careTitle(makeZone(letter: 'B')), 'Give Zone B a little care');
  });

  test('the tip titles match the design', () {
    expect(careTipTitle(CareTip.checkDrippers), 'Check the drippers first');
    expect(careTipTitle(CareTip.confirmPh), 'Confirm pH before adjusting feed');
  });

  test('before the cycle the drippers tip names the time', () {
    expect(
      careTipBody(CareTip.checkDrippers, makeZone(), morning),
      'Look for a blocked emitter or dry patch before the 10:30 '
      'irrigation cycle.',
    );
  });

  test('after the cycle the drippers tip says tomorrow', () {
    expect(
      careTipBody(
        CareTip.checkDrippers,
        makeZone(),
        DateTime(2026, 6, 12, 10, 45),
      ),
      "Look for a blocked emitter or dry patch before tomorrow's 10:30 "
      'irrigation cycle.',
    );
  });

  test('exactly at the cycle time counts as already started', () {
    expect(
      careTipBody(
        CareTip.checkDrippers,
        makeZone(),
        DateTime(2026, 6, 12, 10, 30),
      ),
      contains("tomorrow's"),
    );
  });

  test('the pH tip describes the real level', () {
    String body(double ph) =>
        careTipBody(CareTip.confirmPh, makeZone(ph: _ph(ph)), morning);

    expect(body(6.7), startsWith('A slightly high pH can affect'));
    expect(body(8.0), startsWith('A high pH can affect'));
    expect(body(5.5), startsWith('A slightly low pH can affect'));
    expect(body(5.0), startsWith('A low pH can affect'));
  });

  test('the pH tip matches the design text exactly for Zone B', () {
    expect(
      careTipBody(CareTip.confirmPh, makeZone(ph: _ph(6.7)), morning),
      'A slightly high pH can affect nutrient uptake. '
      'Take a manual sample and compare.',
    );
  });

  test('the nutrients note warns about probe estimates', () {
    expect(nutrientsNote, contains('probe estimates'));
    expect(nutrientsNote, contains('soil test'));
  });

  test('the zone can be read by nutrient', () {
    final zone = makeZone();

    expect(zone.nutrient(Nutrient.nitrogen), zone.nitrogen);
    expect(zone.nutrient(Nutrient.phosphorus), zone.phosphorus);
    expect(zone.nutrient(Nutrient.potassium), zone.potassium);
  });
}
