import 'package:demo1/features/resources/data/models/usage_series.dart';
import 'package:demo1/features/resources/presentation/widgets/period_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _card({
  String? data = 'DATA',
  bool hasError = false,
  ValueChanged<UsagePeriod>? onPeriodChanged,
  VoidCallback? onRetry,
  Widget? Function(String)? captionBuilder,
  Widget? Function(String)? footerBuilder,
}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: PeriodCard<String>(
          title: 'Test card',
          period: UsagePeriod.today,
          onPeriodChanged: onPeriodChanged ?? (_) {},
          data: data,
          hasError: hasError,
          onRetry: onRetry ?? () {},
          headerBuilder: (d) => Text('header $d'),
          chartBuilder: (d) => Text('chart $d'),
          captionBuilder: captionBuilder,
          footerBuilder: footerBuilder,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows a spinner while there is no data', (tester) async {
    await tester.pumpWidget(_card(data: null));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('header'), findsNothing);
    expect(find.textContaining('chart'), findsNothing);
  });

  testWidgets('hands the data to the header and the chart', (tester) async {
    await tester.pumpWidget(_card());

    expect(find.text('Test card'), findsOneWidget);
    expect(find.text('header DATA'), findsOneWidget);
    expect(find.text('chart DATA'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('an error shows Try again which calls onRetry', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      _card(data: null, hasError: true, onRetry: () => retries++),
    );

    expect(find.text('Could not load data'), findsOneWidget);
    expect(find.textContaining('chart'), findsNothing);

    await tester.tap(find.text('Try again'));

    expect(retries, 1);
  });

  testWidgets('an error wins even when old data is still present', (
    tester,
  ) async {
    await tester.pumpWidget(_card(hasError: true));

    expect(find.text('Could not load data'), findsOneWidget);
    expect(find.text('chart DATA'), findsNothing);
  });

  testWidgets('tapping Month reports the month period', (tester) async {
    UsagePeriod? chosen;
    await tester.pumpWidget(_card(onPeriodChanged: (p) => chosen = p));

    await tester.tap(find.text('Month'));

    expect(chosen, UsagePeriod.month);
  });

  testWidgets('optional parts appear when given', (tester) async {
    await tester.pumpWidget(
      _card(
        captionBuilder: (d) => Text('caption $d'),
        footerBuilder: (d) => Text('footer $d'),
      ),
    );

    expect(find.text('caption DATA'), findsOneWidget);
    expect(find.text('footer DATA'), findsOneWidget);
  });

  testWidgets('optional parts that return null are not shown', (tester) async {
    await tester.pumpWidget(
      _card(captionBuilder: (_) => null, footerBuilder: (_) => null),
    );

    expect(find.text('chart DATA'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
