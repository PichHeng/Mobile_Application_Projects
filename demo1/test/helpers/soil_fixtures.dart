import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';

/// តំបន់សាកល្បង ដែលរាល់ការអានលំនាំដើមនៅក្នុង target
SoilZone makeZone({
  String letter = 'A',
  RangedReading moisture = const RangedReading(value: 42, min: 35, max: 50),
  RangedReading temperature = const RangedReading(value: 21, min: 18, max: 24),
  RangedReading ph = const RangedReading(value: 6.2, min: 5.8, max: 6.5),
  RangedReading nitrogen = const RangedReading(value: 140, min: 120, max: 180),
  RangedReading phosphorus = const RangedReading(value: 38, min: 30, max: 50),
  RangedReading potassium = const RangedReading(value: 195, min: 180, max: 250),
}) {
  return SoilZone(
    letter: letter,
    name: 'Zone $letter name',
    shortName: 'Short $letter',
    bedName: 'Bed $letter',
    probe: 'S-$letter',
    depthCm: 15,
    moisture: moisture,
    temperature: temperature,
    ph: ph,
    nitrogen: nitrogen,
    phosphorus: phosphorus,
    potassium: potassium,
    nextIrrigation: const DailyTime(10, 30),
  );
}
