import 'dart:math' as math;

import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';

/// ប្រវត្តិសំណើមដីរាយថ្ងៃ (7 ឬ 30 ថ្ងៃ) ដែលអាចទាយបាន មិនចៃដន្យ
///
/// - ដីស្ងួត: ចាប់ផ្តើមពីកណ្តាល target ហើយស្ងួតកាន់តែលឿនទៅរកតម្លៃបច្ចុប្បន្ន
/// - ដីផ្សេងទៀត: រលកតូចៗដែលស្ថិតក្នុង target ជានិច្ច
///
/// ចំណុចចុងក្រោយស្មើតម្លៃបច្ចុប្បន្នពិតប្រាកដជានិច្ច ដូច្នេះ chart និងលេខធំ
/// មិនអាចប្រាប់រឿងផ្សេងគ្នា
List<ChartPoint> soilHistory(SoilZone zone, int count) {
  assert(count >= 2, 'A history needs at least two points');

  final current = zone.moisture.value;
  final last = count - 1;

  if (zone.isDry) {
    final start = (zone.moisture.min + zone.moisture.max) / 2;
    return [
      for (var i = 0; i < count; i++)
        ChartPoint(i.toDouble(), _easeIn(start, current, i / last)),
    ];
  }

  // រលកត្រូវនៅក្នុង band ទោះតម្លៃបច្ចុប្បន្នជិតគែម ឬលើស band
  const amplitude = 1.5;
  final center = current
      .clamp(zone.moisture.min + amplitude, zone.moisture.max - amplitude)
      .toDouble();

  return [
    for (var i = 0; i < last; i++)
      ChartPoint(i.toDouble(), center + amplitude * math.sin(i * 0.9 + 1)),
    ChartPoint(last.toDouble(), current),
  ];
}

/// ធ្លាក់យឺតៗនៅដំបូង ហើយលឿនឡើងនៅចុង (t ពី 0 ដល់ 1)
double _easeIn(double from, double to, double t) => from + (to - from) * t * t;
