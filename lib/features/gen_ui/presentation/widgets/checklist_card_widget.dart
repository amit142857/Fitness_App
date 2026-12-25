import 'package:material_ui/material_ui.dart';

import '../../domain/models/gen_ui_block.dart';

/// Interactive packing list or gear checklist card with a live progress bar.
class ChecklistCardWidget extends StatefulWidget {
  const ChecklistCardWidget({super.key, required this.block});

  final ChecklistCardBlock block;

  @override
  State<ChecklistCardWidget> createState() => _ChecklistCardWidgetState();
}

class _ChecklistCardWidgetState extends State<ChecklistCardWidget> {
  final Set<String> _checkedIds = <String>{};

  @override
  void initState() {
    super.initState();
    for (final item in widget.block.items) {
      if (item.isChecked) _checkedIds.add(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = widget.block.items.length;
    final done = _checkedIds.length;
    final progress = total > 0 ? done / total : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.checklist_rounded, color: colors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.block.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: done == total && total > 0
                        ? colors.primary
                        : colors.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$done / $total completed',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: done == total && total > 0
                          ? colors.onPrimary
                          : colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.block.subtitle.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                widget.block.subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: colors.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(height: 10),
            ...widget.block.items.map((item) {
              final isChecked = _checkedIds.contains(item.id);
              return CheckboxListTile(
                value: isChecked,
                onChanged: (_) => _toggleItem(item.id),
                contentPadding: const EdgeInsets.symmetric(horizontal: 2),
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: Text(
                  item.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    decoration: isChecked ? TextDecoration.lineThrough : null,
                    color: isChecked
                        ? colors.onSurfaceVariant
                        : colors.onSurface,
                  ),
                ),
                secondary: item.category.isNotEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.category,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      )
                    : null,
              );
            }),
          ],
        ),
      ),
    );
  }

  void _toggleItem(String id) {
    setState(() {
      if (_checkedIds.contains(id)) {
        _checkedIds.remove(id);
      } else {
        _checkedIds.add(id);
      }
    });
  }
}
