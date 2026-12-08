import 'package:demo1/features/greenhouse/data/mock/mock_soil.dart';
import 'package:demo1/features/resources/data/models/daily_time.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';

/// បញ្ជីតំបន់តែមួយ ដែល Soil, Water, កាលវិភាគស្រោចទឹក និង Overview អានពី។
/// ចំណាំ: ម៉ោងស្រោចទឹកនៅទីនេះ ដើម្បីងាយក្នុង mock។ ពេលមាន backend
/// កាលវិភាគស្រោចទឹកជាម្ចាស់ម៉ោង ហើយ Soil អានពីវា
const List<SoilZone> mockSoilZones = [
  SoilZone(
    letter: 'A',
    name: 'Leafy greens',
    shortName: 'Greens',
    bedName: 'Leafy greens bed',
    probe: 'S-A01',
    depthCm: 15,
    moisture: mockSoilMoistureA,
    temperature: mockSoilTempA,
    ph: mockSoilPhA,
    nitrogen: mockSoilNitrogenA,
    phosphorus: mockSoilPhosphorusA,
    potassium: mockSoilPotassiumA,
    nextIrrigation: DailyTime(11, 0),
  ),
  SoilZone(
    letter: 'B',
    name: 'Tomatoes',
    shortName: 'Tomatoes',
    bedName: 'Tomato bed',
    probe: 'S-B02',
    depthCm: 15,
    moisture: mockSoilMoistureB,
    temperature: mockSoilTempB,
    ph: mockSoilPhB,
    nitrogen: mockSoilNitrogenB,
    phosphorus: mockSoilPhosphorusB,
    potassium: mockSoilPotassiumB,
    nextIrrigation: DailyTime(10, 30),
  ),
  SoilZone(
    letter: 'C',
    name: 'Herbs',
    shortName: 'Herbs',
    bedName: 'Herb bed',
    probe: 'S-C01',
    depthCm: 15,
    moisture: mockSoilMoistureC,
    temperature: mockSoilTempC,
    ph: mockSoilPhC,
    nitrogen: mockSoilNitrogenC,
    phosphorus: mockSoilPhosphorusC,
    potassium: mockSoilPotassiumC,
    nextIrrigation: DailyTime(11, 30),
  ),
];
