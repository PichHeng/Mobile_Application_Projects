import 'package:demo1/features/climate/data/models/climate_trend.dart';
import 'package:demo1/features/resources/data/models/trend_series.dart';

class ClimateSeries extends TrendSeries {
  const ClimateSeries({
    required this.metric,
    required super.period,
    required super.reading,
    required super.points,
  });

  final ClimateMetric metric;
}
