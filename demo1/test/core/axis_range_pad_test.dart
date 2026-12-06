import 'package:demo1/core/utils/axis_scale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'moisture 28 to 50 with a tighter pad gives the design axis 20 to 60',
    () {
      final range = niceRange(28, 50, pad: 0.25);

      expect(range.min, closeTo(20, 1e-9));
      expect(range.max, closeTo(60, 1e-9));
      expect(range.step, closeTo(20, 1e-9));
    },
  );

  test('the default pad still gives the climate axis 20 to 28', () {
    final range = niceRange(22, 26);

    expect(range.min, closeTo(20, 1e-9));
    expect(range.max, closeTo(28, 1e-9));
  });

  test('a tighter pad never loses the data it must contain', () {
    for (final (lo, hi) in [(28.0, 50.0), (35.0, 50.0), (22.0, 26.0)]) {
      final range = niceRange(lo, hi, pad: 0.25);

      expect(range.min <= lo, true, reason: 'min for ($lo, $hi)');
      expect(range.max >= hi, true, reason: 'max for ($lo, $hi)');
    }
  });
}
