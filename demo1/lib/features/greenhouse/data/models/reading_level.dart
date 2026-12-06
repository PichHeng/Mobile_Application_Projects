import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';

enum ReadingLevel { low, slightlyLow, inRange, slightlyHigh, high }

/// ក្រៅ target ប៉ុន្តែចម្ងាយ ≤ [slightFraction] × ទទឹង target ជា "slightly"
/// ឧ. pH 6.7 ទល់ 5.8–6.5: ចម្ងាយ 0.2 ≤ 0.35 → slightlyHigh
ReadingLevel levelOf(RangedReading r, {double slightFraction = 0.5}) {
  if (r.isInRange) return ReadingLevel.inRange;

  final slight = (r.max - r.min) * slightFraction + 1e-9;

  if (r.value < r.min) {
    return r.min - r.value <= slight
        ? ReadingLevel.slightlyLow
        : ReadingLevel.low;
  }
  return r.value - r.max <= slight
      ? ReadingLevel.slightlyHigh
      : ReadingLevel.high;
}
