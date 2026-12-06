import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/resources/presentation/viewmodels/period_report_view_model.dart';
import 'package:demo1/features/soil/data/models/soil_models.dart';
import 'package:demo1/features/soil/data/repositories/soil_repository.dart';

class SoilChartViewModel extends PeriodReportViewModel<SoilSeries> {
  SoilChartViewModel(this._repository);

  final SoilRepository _repository;

  String? _zoneId;

  String? get zoneId => _zoneId;
  SoilSeries? get series => data;

  @override
  Future<SoilSeries> fetch(UsagePeriod period) {
    final id = _zoneId;
    if (id == null) throw StateError('No zone selected');
    return _repository.getMoistureSeries(id, period);
  }

  Future<void> selectZone(String id) async {
    if (id == _zoneId && error == null) return;
    _zoneId = id;
    await refresh();
  }
}
