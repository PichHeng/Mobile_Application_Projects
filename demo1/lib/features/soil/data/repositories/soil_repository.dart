import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';

abstract class SoilRepository {
  Future<SoilToday> getToday();
  Future<SoilSeries> getMoistureSeries(String zoneId, UsagePeriod period);
}
