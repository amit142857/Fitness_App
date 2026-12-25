import 'package:material_ui/material_ui.dart';

import '../../domain/models/gen_ui_block.dart';
import 'icon_mapper.dart';

/// Expandable day-by-day travel itinerary card with checkable stops.
class DayAccordionWidget extends StatefulWidget {
  const DayAccordionWidget({super.key, required this.block});

  final DayAccordionBlock block;

  @override
  State<DayAccordionWidget> createState() => _DayAccordionWidgetState();
}

class _DayAccordionWidgetState extends State<DayAccordionWidget> {
  final Set<String> _completedStopIds = <String>{};

  @override
  void initState() {
    super.initState();
    for (final day in widget.block.days) {
      for (final stop in day.stops) {
        if (stop.isDone) _completedStopIds.add(stop.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final totalStops = widget.block.days.fold<int>(
      0,
      (sum, day) => sum + day.stops.length,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
            child: Row(
              children: [
                Icon(Icons.map_rounded, color: colors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.block.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${_completedStopIds.length}/$totalStops done',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ...widget.block.days.map((day) {
            final dayDone = day.stops
                .where((stop) => _completedStopIds.contains(stop.id))
                .length;
            return Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: day.initiallyExpanded,
                tilePadding: const EdgeInsets.symmetric(horizontal: 18),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                leading: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    day.dayLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(
                  day.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '$dayDone of ${day.stops.length} stops completed',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                children: day.stops.map((stop) {
                  final isDone = _completedStopIds.contains(stop.id);
                  return ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onTap: () => _toggleStop(stop.id),
                    leading: CircleAvatar(
                      radius: 17,
                      backgroundColor: isDone
                          ? colors.primary.withValues(alpha: 0.14)
                          : colors.surfaceContainerHighest,
                      child: Icon(
                        mapGenUiIcon(stop.iconName),
                        size: 16,
                        color: isDone
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    title: Text(
                      '${stop.time} • ${stop.title}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                    subtitle: stop.note.isNotEmpty
                        ? Text(
                            stop.note,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          )
                        : null,
                    trailing: Checkbox(
                      value: isDone,
                      onChanged: (_) => _toggleStop(stop.id),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  );
                }).toList(growable: false),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _toggleStop(String id) {
    setState(() {
      if (_completedStopIds.contains(id)) {
        _completedStopIds.remove(id);
      } else {
        _completedStopIds.add(id);
      }
    });
  }
}
