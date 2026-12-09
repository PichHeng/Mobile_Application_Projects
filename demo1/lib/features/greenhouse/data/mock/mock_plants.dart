import 'package:demo1/features/greenhouse/data/models/overview_summary.dart';

// សុខភាពរុក្ខជាតិតាមតំបន់ ពី design។ បូក = 114 / 8 / 2 ដូច Overview
// ទំព័រ Overview និង Plants ប្រើទិន្នន័យតែមួយនេះ
const Map<String, PlantHealthSummary> mockZoneHealth = {
  'A': PlantHealthSummary(healthy: 54, watch: 2, attention: 0),
  'B': PlantHealthSummary(healthy: 36, watch: 6, attention: 2),
  'C': PlantHealthSummary(healthy: 24, watch: 0, attention: 0),
};

// សុខភាព 89% សប្តាហ៍មុន → "↑ 3 pts this week" ពេល 92%
const int mockLastWeekHealthyPercent = 89;
