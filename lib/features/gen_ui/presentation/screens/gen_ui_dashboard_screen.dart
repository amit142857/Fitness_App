import 'dart:convert';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../providers/gen_ui_providers.dart';
import '../widgets/dashboard_shimmer_skeleton.dart';
import '../widgets/gen_ui_renderer.dart';
import '../widgets/recent_plans_sheet.dart';

/// Main Generative UI Travel & Fitness Dashboard screen.
class GenUiDashboardScreen extends ConsumerStatefulWidget {
  const GenUiDashboardScreen({super.key});

  @override
  ConsumerState<GenUiDashboardScreen> createState() =>
      _GenUiDashboardScreenState();
}

class _GenUiDashboardScreenState extends ConsumerState<GenUiDashboardScreen> {
  final TextEditingController _promptController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _promptController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSubmit([String? overridePrompt]) {
    final prompt = (overridePrompt ?? _promptController.text).trim();
    if (prompt.isEmpty) return;

    FocusScope.of(context).unfocus();
    _promptController.text = prompt;
    ref.read(genUiDashboardProvider.notifier).submitPrompt(prompt);

    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _openJsonInspector(Map<String, dynamic> json) {
    final pretty = const JsonEncoder.withIndent('  ').convert(json);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.62,
          maxChildSize: 0.9,
          builder: (context, controller) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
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
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(Icons.data_object_rounded,
                          color: colors.primary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Live GenUI JSON Payload',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colors.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: SingleChildScrollView(
                        controller: controller,
                        child: SelectableText(
                          pretty,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openRecentPlansSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(genUiDashboardProvider);
          final notifier = ref.read(genUiDashboardProvider.notifier);
          return RecentPlansSheet(
            plans: state.recentPlans,
            activePlanId: state.activeLayout?.id,
            onSelectPlan: notifier.selectPlan,
            onTogglePin: notifier.togglePin,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final state = ref.watch(genUiDashboardProvider);
    final activeLayout = state.activeLayout;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: colors.onPrimary,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    AppConstants.appTagline,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (activeLayout != null)
            IconButton(
              tooltip: activeLayout.isPinned ? 'Unpin plan' : 'Pin plan',
              onPressed: () => ref
                  .read(genUiDashboardProvider.notifier)
                  .togglePin(activeLayout.id),
              icon: Icon(
                activeLayout.isPinned
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
                color: activeLayout.isPinned ? colors.primary : null,
              ),
            ),
          IconButton(
            tooltip: 'Recent Plans',
            onPressed: _openRecentPlansSheet,
            icon: Badge(
              isLabelVisible: state.recentPlans.isNotEmpty,
              label: Text('${state.recentPlans.length}'),
              child: const Icon(Icons.bookmarks_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: () => ref
                .read(themeModeProvider.notifier)
                .toggle(theme.brightness),
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 176),
            children: [
              if (state.isLoading)
                const DashboardShimmerSkeleton()
              else if (state.errorMessage != null)
                _ErrorStateCard(
                  message: state.errorMessage!,
                  onRetry: state.lastPrompt != null
                      ? () => _handleSubmit(state.lastPrompt)
                      : null,
                )
              else if (activeLayout != null) ...[
                _ActivePlanMetaBar(
                  prompt: activeLayout.prompt,
                  blockCount: activeLayout.blocks.length,
                  onRemix: () => _handleSubmit(activeLayout.prompt),
                  onInspectJson: () => _openJsonInspector(activeLayout.toJson()),
                  onNewDashboard: () =>
                      ref.read(genUiDashboardProvider.notifier).clearActive(),
                ),
                const SizedBox(height: 12),
                GenUiRenderer(
                  key: ValueKey(activeLayout.id),
                  blocks: activeLayout.blocks,
                ),
              ] else
                _EmptyWelcomeState(onSelectSuggestion: _handleSubmit),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _FloatingPromptDock(
              controller: _promptController,
              isLoading: state.isLoading,
              onSubmit: _handleSubmit,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivePlanMetaBar extends StatelessWidget {
  const _ActivePlanMetaBar({
    required this.prompt,
    required this.blockCount,
    required this.onRemix,
    required this.onInspectJson,
    required this.onNewDashboard,
  });

  final String prompt;
  final int blockCount;
  final VoidCallback onRemix;
  final VoidCallback onInspectJson;
  final VoidCallback onNewDashboard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            '$blockCount widgets • "$prompt"',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Inspect JSON payload',
          onPressed: onInspectJson,
          icon: const Icon(Icons.data_object_rounded, size: 18),
          visualDensity: VisualDensity.compact,
        ),
        TextButton.icon(
          onPressed: onRemix,
          icon: const Icon(Icons.shuffle_rounded, size: 16),
          label: const Text('Remix'),
        ),
        IconButton(
          tooltip: 'New dashboard',
          onPressed: onNewDashboard,
          icon: const Icon(Icons.add_rounded, size: 18),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class _EmptyWelcomeState extends StatelessWidget {
  const _EmptyWelcomeState({required this.onSelectSuggestion});

  final ValueChanged<String> onSelectSuggestion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Demo Mode • Zero API Key Required',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Ask once.\nGet a live interactive dashboard.',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Instead of plain chat bubbles, PulsePath turns your travel or fitness prompt into real Flutter cards with timers, accordions, budgets, and checklists.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              _FeaturePill(icon: Icons.map_rounded, label: 'Day Accordions'),
              _FeaturePill(icon: Icons.timer_rounded, label: 'Live Timer'),
              _FeaturePill(icon: Icons.checklist_rounded, label: 'Checklists'),
              _FeaturePill(icon: Icons.analytics_rounded, label: 'Budget & Stats'),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            'Try a quick prompt',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...AppConstants.suggestionChips.take(2).map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onTap: () => onSelectSuggestion(item.prompt),
                      leading: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        child: Icon(
                          item.category == 'Fitness'
                              ? Icons.fitness_center_rounded
                              : Icons.explore_rounded,
                          color: colors.onPrimaryContainer,
                          size: 18,
                        ),
                      ),
                      title: Text(
                        item.prompt,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(item.category),
                      trailing: const Icon(Icons.arrow_forward_rounded, size: 18),
                    ),
                  ),
                ),
              ),
        ],
      ),
    ).animate().fadeIn(duration: 420.ms).slideY(begin: 0.05, end: 0);
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _ErrorStateCard extends StatelessWidget {
  const _ErrorStateCard({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Could not generate dashboard',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onErrorContainer,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onErrorContainer,
                  ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FloatingPromptDock extends StatelessWidget {
  const _FloatingPromptDock({
    required this.controller,
    required this.isLoading,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool isLoading;
  final ValueChanged<String?> onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.scaffoldBackgroundColor.withValues(alpha: 0),
            theme.scaffoldBackgroundColor.withValues(alpha: 0.94),
            theme.scaffoldBackgroundColor,
          ],
          stops: const [0.0, 0.28, 1.0],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: AppConstants.suggestionChips.map((chip) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: Icon(
                          chip.category == 'Fitness'
                              ? Icons.fitness_center_rounded
                              : Icons.explore_rounded,
                          size: 16,
                          color: colors.primary,
                        ),
                        label: Text(chip.label),
                        onPressed:
                            isLoading ? null : () => onSubmit(chip.prompt),
                      ),
                    );
                  }).toList(growable: false),
                ),
              ),
              const SizedBox(height: 10),
              Material(
                elevation: 4,
                shadowColor: Colors.black.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(24),
                color: colors.surface,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.65),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 20,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => onSubmit(null),
                          enabled: !isLoading,
                          decoration: const InputDecoration(
                            hintText:
                                'Plan a trip or workout (e.g. Pokhara weekend)...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Generate Dashboard',
                        onPressed: isLoading ? null : () => onSubmit(null),
                        icon: isLoading
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.onPrimary,
                                ),
                              )
                            : const Icon(Icons.arrow_upward_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
