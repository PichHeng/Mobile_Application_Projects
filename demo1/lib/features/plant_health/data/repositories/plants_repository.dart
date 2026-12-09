import 'package:demo1/features/plant_health/data/models/plants_models.dart';

abstract class PlantsRepository {
  Future<PlantsToday> getToday();
}
