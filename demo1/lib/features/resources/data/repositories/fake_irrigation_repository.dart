import 'package:demo1/features/greenhouse/data/mock/mock_soil_zones.dart';
import 'package:demo1/features/resources/data/models/irrigation_schedule.dart';
import 'package:demo1/features/resources/data/models/water_io.dart';
import 'package:demo1/features/resources/data/repositories/irrigation_repository.dart';

class FakeIrrigationRepository implements IrrigationRepository {
  // រយៈពេលស្រោចទឹក (នាទី) តាមតំបន់ ហើយ B 6 នាទី = 36 L ត្រូវនឹង design
  static const Map<String, int> _minutes = {'A': 8, 'B': 6, 'C': 4};
  static const double _litresPerMinute = 6;

  @override
  Future<IrrigationSnapshot> getSnapshot() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return IrrigationSnapshot(
      inputs: const WaterInputs(
        reservoirLitres: 620,
        reservoirCapacityLitres: 1000,
        linePressureBar: 2.1,
        flowLitresPerMin: 0,
      ),
      outputs: const [
        OutputDef(
          id: 'pump',
          title: 'Main irrigation pump',
          code: 'OUT 01 · P-01',
        ),
        OutputDef(
          id: 'valve_b',
          title: 'Zone B valve',
          code: 'OUT 03 · V-B · Tomatoes',
        ),
      ],
      schedule: IrrigationSchedule([
        for (final z in mockSoilZones)
          ScheduledCycle(
            zoneName: 'Zone ${z.letter}',
            cropName: z.name,
            hour: z.nextIrrigation.hour,
            minute: z.nextIrrigation.minute,
            durationMinutes: _minutes[z.letter] ?? 5,
            litresPerMinute: _litresPerMinute,
          ),
      ]),
    );
  }
}
