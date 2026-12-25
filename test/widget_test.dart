import 'package:fitness_app/features/gen_ui/data/mock_gen_ui_service.dart';
import 'package:fitness_app/features/gen_ui/domain/models/gen_ui_block.dart';
import 'package:fitness_app/features/gen_ui/presentation/providers/gen_ui_providers.dart';
import 'package:fitness_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GenUiBlock JSON contract', () {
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

    test('MockGenUiService returns rich Pokhara travel and workout layouts',
        () async {
      final service = MockGenUiService(simulatedDelay: Duration.zero);

      final trip = await service.generateLayout('3-day weekend trip to Pokhara');
      expect(trip.blocks.any((b) => b is HeaderCardBlock), isTrue);
      expect(trip.blocks.any((b) => b is DayAccordionBlock), isTrue);
      expect(trip.blocks.any((b) => b is BudgetOrStatCardBlock), isTrue);
      expect(trip.blocks.any((b) => b is ChecklistCardBlock), isTrue);

      final workout =
          await service.generateLayout('20-min bodyweight home workout');
      expect(workout.blocks.any((b) => b is HeaderCardBlock), isTrue);
      expect(workout.blocks.any((b) => b is WorkoutTimerBlock), isTrue);
      expect(workout.blocks.any((b) => b is BudgetOrStatCardBlock), isTrue);
      expect(workout.blocks.any((b) => b is ChecklistCardBlock), isTrue);
    });
  });

  testWidgets('Dashboard renders suggestion chip layout interactively',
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

    expect(find.text('Pokhara Lakeside & Sarangkot'), findsOneWidget);
    expect(find.text('Day-by-Day Itinerary'), findsOneWidget);
    expect(find.text('Estimated Budget Breakdown'), findsOneWidget);
    expect(find.text('2 / 6 completed'), findsOneWidget);

    // Scroll the checklist into view above the floating prompt bar, then tap.
    await tester.drag(find.byType(ListView), const Offset(0, -1400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Portable power bank'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 6 completed'), findsOneWidget);
  });
}
