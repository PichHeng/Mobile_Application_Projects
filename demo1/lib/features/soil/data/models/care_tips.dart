import 'package:demo1/features/soil/data/models/soil_models.dart';

enum CareTip { checkDrippers, confirmPh }

/// ដំបូន្មានតាមស្ថានភាពពិតរបស់តំបន់ មិនមែនតាមឈ្មោះតំបន់
/// - សំណើមក្រោម target → ពិនិត្យ dripper (សំណើមលើស target មិនមែនបញ្ហាស្ងួត)
/// - pH ក្រៅ target → បញ្ជាក់ pH មុនកែជី
List<CareTip> careTipsFor(SoilZone zone) => [
  if (zone.isDry) CareTip.checkDrippers,
  if (!zone.ph.isInRange) CareTip.confirmPh,
];
