import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/greenhouse/data/models/reading_level.dart';
import 'package:flutter_test/flutter_test.dart';

RangedReading _r(double value, double min, double max) =>
    RangedReading(value: value, min: min, max: max);

void main() {
  test('inside the target is in range, boundaries included', () {
    expect(levelOf(_r(40, 35, 50)), ReadingLevel.inRange);
    expect(levelOf(_r(35, 35, 50)), ReadingLevel.inRange);
    expect(levelOf(_r(50, 35, 50)), ReadingLevel.inRange);
  });

  test('the design pH 6.7 against 5.8 to 6.5 is slightly high', () {
    expect(levelOf(_r(6.7, 5.8, 6.5)), ReadingLevel.slightlyHigh);
  });

  test('the design nitrogen 112 against 120 to 180 is slightly low', () {
    expect(levelOf(_r(112, 120, 180)), ReadingLevel.slightlyLow);
  });

  test('the design moisture 28 against 35 to 50 is slightly low', () {
    expect(levelOf(_r(28, 35, 50)), ReadingLevel.slightlyLow);
  });

  test('far above or below the target is high or low', () {
    expect(levelOf(_r(8.0, 5.8, 6.5)), ReadingLevel.high);
    expect(levelOf(_r(10, 35, 50)), ReadingLevel.low);
  });

  test('exactly half the width away is still slight', () {
    expect(levelOf(_r(15, 0, 10)), ReadingLevel.slightlyHigh);
    expect(levelOf(_r(-5, 0, 10)), ReadingLevel.slightlyLow);
  });

  test('just past half the width is no longer slight', () {
    expect(levelOf(_r(15.1, 0, 10)), ReadingLevel.high);
    expect(levelOf(_r(-5.1, 0, 10)), ReadingLevel.low);
  });

  test('a stricter fraction makes more readings count as high or low', () {
    final reading = _r(6.7, 5.8, 6.5);

    expect(levelOf(reading, slightFraction: 0.1), ReadingLevel.high);
  });
}
