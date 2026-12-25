import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/gen_ui_block.dart';
import 'budget_or_stat_card_widget.dart';
import 'checklist_card_widget.dart';
import 'day_accordion_widget.dart';
import 'header_card_widget.dart';
import 'unknown_block_card.dart';
import 'workout_timer_widget.dart';

/// Exhaustive switch dispatcher that maps typed [GenUiBlock] models into real
/// interactive Flutter widgets with staggered entrance animations.
class GenUiRenderer extends StatelessWidget {
  const GenUiRenderer({super.key, required this.blocks});

  final List<GenUiBlock> blocks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          _buildBlock(blocks[i])
              .animate(key: ValueKey(blocks[i].id))
              .fadeIn(delay: (i * 80).ms, duration: 360.ms)
              .slideY(
                begin: 0.08,
                end: 0,
                delay: (i * 80).ms,
                duration: 380.ms,
                curve: Curves.easeOutCubic,
              ),
          if (i < blocks.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _buildBlock(GenUiBlock block) {
    return switch (block) {
      final HeaderCardBlock b => HeaderCardWidget(key: ValueKey(b.id), block: b),
      final DayAccordionBlock b =>
        DayAccordionWidget(key: ValueKey(b.id), block: b),
      final WorkoutTimerBlock b =>
        WorkoutTimerWidget(key: ValueKey(b.id), block: b),
      final ChecklistCardBlock b =>
        ChecklistCardWidget(key: ValueKey(b.id), block: b),
      final BudgetOrStatCardBlock b =>
        BudgetOrStatCardWidget(key: ValueKey(b.id), block: b),
      final UnknownGenUiBlock b =>
        UnknownBlockCard(key: ValueKey(b.id), block: b),
    };
  }
}
