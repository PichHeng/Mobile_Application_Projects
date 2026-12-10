import 'package:demo1/core/utils/axis_scale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('today shows 00:00, 03:00, 06:00 and the last sample, not 09:00', () {
    expect(axisLabelPositions(first: 0, last: 581, interval: 180), [
      0,
      180,
      360,
      581,
    ]);
  });

  test('the week keeps its four labels because the last is on a step', () {
    expect(axisLabelPositions(first: 0, last: 6, interval: 2), [0, 2, 4, 6]);
  });

  test('the month drops the label that is too close to the last one', () {
    expect(axisLabelPositions(first: 0, last: 29, interval: 8), [0, 8, 16, 29]);
  });

  test('a last point exactly on a step adds nothing', () {
    expect(axisLabelPositions(first: 0, last: 9, interval: 3), [0, 3, 6, 9]);
  });

  test('a label far enough from the last one is kept', () {
    expect(axisLabelPositions(first: 0, last: 100, interval: 40), [
      0,
      40,
      80,
      100,
    ]);
  });

  test('a label too close to the last one is dropped', () {
    expect(axisLabelPositions(first: 0, last: 95, interval: 40), [0, 40, 95]);
  });

  test('the first label is never dropped', () {
    final positions = axisLabelPositions(first: 0, last: 5, interval: 100);

    expect(positions, [0, 5]);
  });

  test('a single point has a single label', () {
    expect(axisLabelPositions(first: 5, last: 5, interval: 2), [5]);
  });

  test('a last before the first is treated as a single point', () {
    expect(axisLabelPositions(first: 5, last: 1, interval: 2), [5]);
  });

  test('a zero or negative interval falls back to first and last', () {
    expect(axisLabelPositions(first: 0, last: 10, interval: 0), [0, 10]);
    expect(axisLabelPositions(first: 0, last: 10, interval: -3), [0, 10]);
  });

  test('positions always start at first, end at last and increase', () {
    for (final (first, last, interval) in [
      (0.0, 581.0, 180.0),
      (0.0, 6.0, 2.0),
      (0.0, 29.0, 8.0),
      (3.0, 50.0, 7.0),
      (0.0, 1.0, 0.3),
    ]) {
      final positions = axisLabelPositions(
        first: first,
        last: last,
        interval: interval,
      );

      expect(positions.first, first, reason: '($first, $last, $interval)');
      expect(positions.last, last, reason: '($first, $last, $interval)');
      for (var i = 1; i < positions.length; i++) {
        expect(positions[i] > positions[i - 1], true);
      }
    }
  });
}
