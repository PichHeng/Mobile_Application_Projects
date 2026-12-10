import 'package:demo1/core/utils/chart_point.dart';
import 'package:demo1/core/widgets/trend_line_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  required List<ChartPoint> points,
  required double interval,
  String unit = '',
  double bandMin = 35,
  double bandMax = 50,
  double padding = 0.25,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: TrendLineChart(
              points: points,
              bandMin: bandMin,
              bandMax: bandMax,
              xInterval: interval,
              xLabel: (x) => 't${x.round()}',
              unit: unit,
              rangePadding: padding,
            ),
          ),
        ),
      ),
    ),
  );
}

List<ChartPoint> _today() => [
  for (var m = 0; m <= 580; m += 5) ChartPoint(m.toDouble(), 40),
  const ChartPoint(581, 28),
];

void main() {
  testWidgets('today labels the start, the steps and the last sample', (
    tester,
  ) async {
    await _pump(tester, points: _today(), interval: 180);

    for (final label in ['t0', 't180', 't360', 't581']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('today hides the step label that is too close to the last', (
    tester,
  ) async {
    await _pump(tester, points: _today(), interval: 180);

    expect(find.text('t540'), findsNothing);
  });

  testWidgets('the week labels every other day', (tester) async {
    await _pump(
      tester,
      points: [for (var i = 0; i < 7; i++) ChartPoint(i.toDouble(), 40)],
      interval: 2,
    );

    for (final label in ['t0', 't2', 't4', 't6']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('t1'), findsNothing);
    expect(find.text('t3'), findsNothing);
  });

  testWidgets('the month labels the first, the steps and the last day', (
    tester,
  ) async {
    await _pump(
      tester,
      points: [for (var i = 0; i < 30; i++) ChartPoint(i.toDouble(), 40)],
      interval: 8,
    );

    for (final label in ['t0', 't8', 't16', 't29']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('t24'), findsNothing);
  });

  testWidgets('the top of a percent axis has no space before the sign', (
    tester,
  ) async {
    await _pump(tester, points: _today(), interval: 180, unit: '%');

    expect(find.text('60%'), findsOneWidget);
    expect(find.text('60 %'), findsNothing);
  });

  testWidgets('other units keep a space before the unit', (tester) async {
    await _pump(
      tester,
      points: [
        for (var m = 0; m <= 580; m += 5) ChartPoint(m.toDouble(), 24),
        const ChartPoint(581, 24.6),
      ],
      interval: 180,
      unit: '°C',
      bandMin: 22,
      bandMax: 26,
      padding: 0.5,
    );

    expect(find.text('28 °C'), findsOneWidget);
  });

  testWidgets('a single point still draws without errors', (tester) async {
    await _pump(tester, points: const [ChartPoint(0, 40)], interval: 180);

    expect(tester.takeException(), isNull);
  });
}
