import 'package:demo1/features/greenhouse/data/models/greenhouse_climate.dart';

// ទិន្នន័យដី។ តម្លៃ Zone B មកពី design ហើយ A និង C ជាការប៉ាន់ស្មាន
// (នៅក្នុង target ទាំងអស់ ត្រូវនឹង "In range" ក្នុងតារាង)

// ===== សំណើមដី (% VWC) target 35–50 =====
const mockSoilMoistureA = RangedReading(value: 42, min: 35, max: 50);
const mockSoilMoistureB = RangedReading(value: 28, min: 35, max: 50);
const mockSoilMoistureC = RangedReading(value: 38, min: 35, max: 50);

// ===== សីតុណ្ហភាពដី (°C) target 18–24 =====
const mockSoilTempA = RangedReading(value: 21.2, min: 18, max: 24);
const mockSoilTempB = RangedReading(value: 20.8, min: 18, max: 24);
const mockSoilTempC = RangedReading(value: 21.5, min: 18, max: 24);

// ===== pH target 5.8–6.5 =====
const mockSoilPhA = RangedReading(value: 6.2, min: 5.8, max: 6.5);
const mockSoilPhB = RangedReading(value: 6.7, min: 5.8, max: 6.5);
const mockSoilPhC = RangedReading(value: 6.3, min: 5.8, max: 6.5);

// ===== N-P-K (mg/kg) =====
const mockSoilNitrogenA = RangedReading(value: 140, min: 120, max: 180);
const mockSoilNitrogenB = RangedReading(value: 112, min: 120, max: 180);
const mockSoilNitrogenC = RangedReading(value: 150, min: 120, max: 180);

const mockSoilPhosphorusA = RangedReading(value: 38, min: 30, max: 50);
const mockSoilPhosphorusB = RangedReading(value: 36, min: 30, max: 50);
const mockSoilPhosphorusC = RangedReading(value: 40, min: 30, max: 50);

const mockSoilPotassiumA = RangedReading(value: 195, min: 180, max: 250);
const mockSoilPotassiumB = RangedReading(value: 184, min: 180, max: 250);
const mockSoilPotassiumC = RangedReading(value: 200, min: 180, max: 250);
