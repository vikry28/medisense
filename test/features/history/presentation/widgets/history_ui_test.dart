import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/features/history/presentation/cubit/history_cubit.dart';
import 'package:medisense_app/features/history/presentation/widgets/history_filter_card.dart';
import 'package:medisense_app/features/history/presentation/widgets/history_filter_sheet.dart';
import 'package:medisense_app/features/history/presentation/widgets/trend_tab.dart';
import 'package:medisense_app/features/measurements/domain/measurements_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockMeasurementsRepository extends Mock
    implements MeasurementsRepository {}

void main() {
  late _MockMeasurementsRepository repository;
  late HistoryCubit cubit;

  setUp(() {
    repository = _MockMeasurementsRepository();
    cubit = HistoryCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> pumpTrendTab(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider<HistoryCubit>.value(
          value: cubit,
          child: const Scaffold(body: TrendTab()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the supplied history HTML copy and chart', (
    WidgetTester tester,
  ) async {
    await pumpTrendTab(tester);

    expect(find.text('Filter by Time'), findsOneWidget);
    for (final String label in <String>['150', '130', '100', '70']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('133'), findsOneWidget);
    expect(find.text('80'), findsWidgets);
    expect(find.text('MEASUREMENT LIST'), findsOneWidget);
    expect(find.text('300 measurements taken'), findsOneWidget);
    expect(find.text('29 OCTOBER 2021'), findsOneWidget);

    expect(find.text('07:30'), findsOneWidget);
    expect(find.text('112/64'), findsOneWidget);
    expect(find.text('80'), findsWidgets);
    expect(find.text('Optimal Range'), findsOneWidget);
    expect(find.text('MediSense Smart Cuff v2'), findsOneWidget);

    expect(find.text('12:15'), findsOneWidget);
    expect(find.text('120/78'), findsOneWidget);
    expect(find.text('Normal Rest'), findsOneWidget);
    expect(find.text('SpO2: 99%'), findsOneWidget);

    expect(find.text('19:40'), findsOneWidget);
    expect(find.text('118/75'), findsOneWidget);
    expect(find.text('Post Evening Walk'), findsOneWidget);
    expect(find.text('SpO2: 98%'), findsOneWidget);
  });

  testWidgets('selecting another date updates the active tooltip', (
    WidgetTester tester,
  ) async {
    await pumpTrendTab(tester);

    expect(find.text('133'), findsOneWidget);
    await tester.tap(find.text('27'));
    await tester.pumpAndSettle();

    expect(find.text('112'), findsOneWidget);
    expect(find.text('133'), findsNothing);
  });

  testWidgets('filter card opens the date and time picker sheet', (
    WidgetTester tester,
  ) async {
    await pumpTrendTab(tester);

    await tester.tap(find.byType(HistoryFilterCard));
    await tester.pumpAndSettle();

    expect(find.text('Waktu Mulai'), findsOneWidget);
    expect(find.text('Waktu Selesai'), findsOneWidget);
    expect(find.text('Rentang cepat'), findsOneWidget);
    expect(find.text('Parameter'), findsOneWidget);
    expect(find.text('1 h'), findsOneWidget);
    expect(find.text('Terapkan'), findsOneWidget);
  });

  testWidgets('quick range chip changes selection when tapped', (
    WidgetTester tester,
  ) async {
    await pumpTrendTab(tester);

    await tester.tap(find.byType(HistoryFilterCard));
    await tester.pumpAndSettle();

    final Finder sixHours = find.byWidgetPredicate(
      (Widget widget) => widget is HistoryFilterChip && widget.label == '6 h',
    );
    expect(tester.widget<HistoryFilterChip>(sixHours).selected, isFalse);

    await tester.tap(sixHours);
    await tester.pumpAndSettle();

    expect(tester.widget<HistoryFilterChip>(sixHours).selected, isTrue);
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();
  });

  testWidgets('date field opens the native date picker', (
    WidgetTester tester,
  ) async {
    await pumpTrendTab(tester);

    await tester.tap(find.byType(HistoryFilterCard));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Waktu Mulai'));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
  });
}
