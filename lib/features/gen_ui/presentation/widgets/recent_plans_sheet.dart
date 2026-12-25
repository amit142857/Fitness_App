import 'package:material_ui/material_ui.dart';

import '../../domain/models/gen_ui_layout_response.dart';

/// Bottom sheet displaying pinned and recently generated GenUI dashboards.
class RecentPlansSheet extends StatelessWidget {
  const RecentPlansSheet({
    super.key,
    required this.plans,
    required this.activePlanId,
    required this.onSelectPlan,
    required this.onTogglePin,
  });

  final List<GenUiLayoutResponse> plans;
  final String? activePlanId;
  final ValueChanged<GenUiLayoutResponse> onSelectPlan;
  final ValueChanged<String> onTogglePin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.bookmarks_rounded, color: colors.primary, size: 22),
                const SizedBox(width: 8),
                Text(
                  'Recent Plans',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  '${plans.length} saved',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (plans.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'Generate a travel itinerary or workout to save it here.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: plans.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final plan = plans[index];
                    final isActive = plan.id == activePlanId;
                    return Material(
                      color: isActive
                          ? colors.primaryContainer.withValues(alpha: 0.45)
                          : colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isActive
                                ? colors.primary
                                : colors.outlineVariant.withValues(alpha: 0.4),
                          ),
                        ),
                        onTap: () {
                          onSelectPlan(plan);
                          Navigator.of(context).pop();
                        },
                        leading: CircleAvatar(
                          backgroundColor: plan.isPinned
                              ? colors.primary
                              : colors.surfaceContainerHighest,
                          foregroundColor: plan.isPinned
                              ? colors.onPrimary
                              : colors.onSurfaceVariant,
                          child: Icon(
                            plan.domainTag.toLowerCase() == 'fitness'
                                ? Icons.fitness_center_rounded
                                : Icons.explore_rounded,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          plan.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${plan.domainTag} • ${plan.blocks.length} widgets',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: plan.isPinned ? 'Unpin plan' : 'Pin plan',
                          icon: Icon(
                            plan.isPinned
                                ? Icons.push_pin_rounded
                                : Icons.push_pin_outlined,
                            color: plan.isPinned
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                          onPressed: () => onTogglePin(plan.id),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
