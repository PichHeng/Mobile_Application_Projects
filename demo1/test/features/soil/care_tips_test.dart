import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/soil/data/models/care_tips.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/soil_fixtures.dart';

RangedReading _moisture(double v) => RangedReading(value: v, min: 35, max: 50);
RangedReading _ph(double v) => RangedReading(value: v, min: 5.8, max: 6.5);

void main() {
  test('a healthy zone gets no tips', () {
    expect(careTipsFor(makeZone()), isEmpty);
  });

  test('dry soil gets the drippers tip', () {
    expect(careTipsFor(makeZone(moisture: _moisture(28))), [
      CareTip.checkDrippers,
    ]);
  });

  test('wet soil does not get the drippers tip', () {
    expect(careTipsFor(makeZone(moisture: _moisture(60))), isEmpty);
  });

  test('moisture exactly at the minimum is not dry', () {
    expect(careTipsFor(makeZone(moisture: _moisture(35))), isEmpty);
  });

  test('a pH outside its target gets the pH tip, high or low', () {
    expect(careTipsFor(makeZone(ph: _ph(6.7))), [CareTip.confirmPh]);
    expect(careTipsFor(makeZone(ph: _ph(5.4))), [CareTip.confirmPh]);
  });

  test('a pH exactly on a limit gets no tip', () {
    expect(careTipsFor(makeZone(ph: _ph(6.5))), isEmpty);
    expect(careTipsFor(makeZone(ph: _ph(5.8))), isEmpty);
  });

  test('Zone B in the design gets both tips, drippers first', () {
    final zone = makeZone(moisture: _moisture(28), ph: _ph(6.7));

    expect(careTipsFor(zone), [CareTip.checkDrippers, CareTip.confirmPh]);
  });

  test('tips depend on the readings, not on the zone letter', () {
    final dryA = makeZone(letter: 'A', moisture: _moisture(20));

    expect(careTipsFor(dryA), [CareTip.checkDrippers]);
  });
}
