import 'package:fitness_app/features/gen_ui/data/mock_gen_ui_service.dart';
import 'package:fitness_app/features/gen_ui/domain/models/gen_ui_block.dart';
import 'package:fitness_app/features/gen_ui/presentation/providers/gen_ui_providers.dart';
import 'package:fitness_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GenUiBlock JSON contract & dynamic engine', () {
    test('parses unknown type into UnknownGenUiBlock without crashing', () {
      final block = GenUiBlock.fromJson({
        'id': 'future_1',
        'type': 'flight_tracker_v2',
        'airline': 'Buddha Air',
      });

      expect(block, isA<UnknownGenUiBlock>());
      expect(block.type, 'flight_tracker_v2');
      expect(block.id, 'future_1');
    });

    test('parses custom destination, days, and budget dynamically', () async {
      final service = MockGenUiService(simulatedDelay: Duration.zero);

      final tokyo =
          await service.generateLayout('5-day trip to Tokyo under \$1200');
      final daysBlock = tokyo.blocks.whereType<DayAccordionBlock>().first;
      final budgetBlock = tokyo.blocks.whereType<BudgetOrStatCardBlock>().first;

      expect(tokyo.title, contains('Tokyo'));
      expect(daysBlock.days.length, 5);
      expect(budgetBlock.summaryValue, '\$1200');
    });

    test('hybrid prompt emits both DayAccordion and WorkoutTimer', () async {
      final service = MockGenUiService(simulatedDelay: Duration.zero);

      final hybrid = await service
          .generateLayout('4-day Bali trip with 15-min morning workouts');
      final timer = hybrid.blocks.whereType<WorkoutTimerBlock>().first;
      final days = hybrid.blocks.whereType<DayAccordionBlock>().first;

      expect(days.days.length, 4);
      expect(timer.durationSeconds, 15 * 60);
      expect(hybrid.domainTag, 'Travel + Fitness');
    });

    test('re-running same prompt produces a fresh Remix variation', () async {
      final service = MockGenUiService(simulatedDelay: Duration.zero);

      final first = await service.generateLayout('3-day weekend trip to Pokhara');
      final second =
          await service.generateLayout('3-day weekend trip to Pokhara');

      final firstHeader = first.blocks.whereType<HeaderCardBlock>().first;
      final secondHeader = second.blocks.whereType<HeaderCardBlock>().first;

      expect(first.id, isNot(equals(second.id)));
      expect(firstHeader.badge, isNot(contains('Remix')));
      expect(secondHeader.badge, contains('Remix #1'));
    });
  });

  testWidgets('Dashboard renders dynamic layout, checklist, and Remix',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          genUiRepositoryProvider.overrideWithValue(
            MockGenUiService(simulatedDelay: Duration.zero),
          ),
        ],
        child: const PulsePathGenUiApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PulsePath GenUI'), findsOneWidget);
    expect(find.text('3-day Pokhara trip'), findsOneWidget);

    await tester.tap(find.text('3-day Pokhara trip'));
    await tester.pumpAndSettle();

    expect(find.text('Pokhara Scenic Plan'), findsOneWidget);
    expect(find.text('3-Day Pokhara Itinerary'), findsOneWidget);
    expect(find.text('Estimated Budget Breakdown'), findsOneWidget);
    expect(find.text('2 / 6 completed'), findsOneWidget);

    // Scroll the checklist into view above the floating prompt bar, then tap.
    await tester.drag(find.byType(ListView), const Offset(0, -1400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Portable power bank & cable'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 6 completed'), findsOneWidget);

    // Scroll back up and trigger Remix to confirm dynamic regeneration.
    await tester.drag(find.byType(ListView), const Offset(0, 1400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remix'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Remix #1'), findsOneWidget);
  });
}
