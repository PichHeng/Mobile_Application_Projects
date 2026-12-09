import 'package:demo1/features/plant_health/data/models/plants_models.dart';
import 'package:demo1/features/plant_health/data/repositories/plants_repository.dart';
import 'package:demo1/features/resources/presentation/viewmodels/period_report_view_model.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/data/repositories/soil_repository.dart';
import 'package:flutter/foundation.dart';

class PlantsViewModel extends ChangeNotifier {
  PlantsViewModel(this._plants, this._soil, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final PlantsRepository _plants;
  final SoilRepository _soil;
  final DateTime Function() _clock;

  PlantsToday? _today;
  SoilToday? _soilToday;
  bool _isLoading = true;
  ReportError? _error;
  bool _disposed = false;
  int _requestId = 0;

  PlantsToday? get today => _today;
  bool get isLoading => _isLoading;
  ReportError? get error => _error;
  DateTime get now => _clock();

  /// តំបន់ដីរបស់ការសង្កេត។ null បើគ្មានការសង្កេត ឬទិន្នន័យដីផ្ទុកមិនបាន
  SoilZone? get observationSoilZone {
    final observation = _today?.observation;
    if (observation == null) return null;
    return _soilToday?.zoneById(observation.zoneId);
  }

  Future<void> load() async {
    final requestId = ++_requestId;
    _isLoading = true;
    _error = null;
    notifyListeners();

    // ទិន្នន័យដីជាបន្ទាប់បន្សំ៖ បរាជ័យក្លាយជា null មិនធ្វើឱ្យទំព័រខូច។
    // ត្រូវភ្ជាប់ការចាប់កំហុសភ្លាមៗ ព្រោះបើមិនដូច្នេះ future នេះអាចបរាជ័យ
    // មុនយើង await វា ហើយ Dart រាយការណ៍ "unhandled error"
    final soilFuture = _soil.getToday().then<SoilToday?>(
      (v) => v,
      onError: (_) => null,
    );

    try {
      final today = await _plants.getToday();
      final soil = await soilFuture;
      if (requestId != _requestId) return;
      _today = today;
      _soilToday = soil;
    } catch (_) {
      if (requestId != _requestId) return;
      _error = ReportError.network;
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}
