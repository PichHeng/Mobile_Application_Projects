import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';

enum Nutrient { nitrogen, phosphorus, potassium }

extension SoilZoneNutrients on SoilZone {
  RangedReading nutrient(Nutrient n) => switch (n) {
    Nutrient.nitrogen => nitrogen,
    Nutrient.phosphorus => phosphorus,
    Nutrient.potassium => potassium,
  };
}
