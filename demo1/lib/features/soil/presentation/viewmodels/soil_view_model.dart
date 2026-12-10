import 'package:demo1/features/resources/presentation/viewmodels/period_report_view_model.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/data/repositories/soil_repository.dart';
import 'package:demo1/features/soil/presentation/viewmodels/soil_chart_view_model.dart';
import 'package:flutter/foundation.dart';


class SoilViewModel extends ChangeNotifier {
  SoilViewModel(SoilRepository repository, {DateTime Function()? clock})
    : _repository = repository,
      _clock = clock ?? DateTime.now,
      chart = SoilChartViewModel(repository) {
    chart.addListener(notifyListeners);
  }

  final SoilRepository _repository;
  final DateTime Function() _clock;

  /// chart សំណើម។ ប្តូរពេលជ្រើស zone ឬ period
  final SoilChartViewModel chart;

  SoilToday? _today;
  String? _selectedId;
  bool _isLoading = true;
  ReportError? _error;
  bool _disposed = false;

  SoilToday? get today => _today;
  bool get isLoading => _isLoading;
  ReportError? get error => _error;
  DateTime get now => _clock();
  String? get selectedZoneId => _selectedId;

  SoilZone? get selectedZone {
    final t = _today;
    final id = _selectedId;
    if (t == null || id == null) return null;
    return t.zoneById(id);
  }

  int get selectedIndex {
    final i = _today?.zones.indexWhere((z) => z.id == _selectedId) ?? -1;
    return i < 0 ? 0 : i;
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final today = await _repository.getToday();
      _today = today;

      // រក្សា zone ដែលអ្នកប្រើបានជ្រើស (ពេលព្យាយាមម្តងទៀត) ប្រសិនបើនៅមាន
      final current = _selectedId;
      final keep = current == null ? null : today.zoneById(current);
      _selectedId = keep?.id ?? today.defaultZoneId;
    } catch (_) {
      _error = ReportError.network;
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    final id = _selectedId;
    if (_disposed || _error != null || id == null) return;
    await chart.selectZone(id);
  }

  Future<void> selectZone(String id) async {
    final t = _today;
    if (t == null || t.zoneById(id) == null) return;
    if (id == _selectedId) return;

    _selectedId = id;
    notifyListeners();
    await chart.selectZone(id);
  }

  @override
  void dispose() {
    _disposed = true;
    chart.removeListener(notifyListeners);
    chart.dispose();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}
