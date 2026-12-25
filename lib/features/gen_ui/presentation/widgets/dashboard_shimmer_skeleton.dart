import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Skeleton shimmer placeholders with live step copy shown while generating UI.
class DashboardShimmerSkeleton extends StatefulWidget {
  const DashboardShimmerSkeleton({super.key});

  @override
  State<DashboardShimmerSkeleton> createState() =>
      _DashboardShimmerSkeletonState();
}

class _DashboardShimmerSkeletonState extends State<DashboardShimmerSkeleton> {
  static const List<String> _stages = [
    'Analyzing prompt intent & constraints…',
    'Selecting native Flutter widget schema…',
    'Composing interactive dashboard layout…',
  ];

  int _stageIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 340), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_stageIndex < _stages.length - 1) {
        setState(() => _stageIndex++);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final baseColor = colors.surfaceContainerHighest.withValues(alpha: 0.72);
    final shimmerColor = colors.surface.withValues(alpha: 0.75);

    Widget box({double height = 16, double? width, double radius = 12}) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, left: 4),
          child: Row(
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    _stages[_stageIndex],
                    key: ValueKey(_stageIndex),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    box(height: 24, width: 120, radius: 999),
                    const SizedBox(height: 16),
                    box(height: 28, width: double.infinity),
                    const SizedBox(height: 10),
                    box(height: 14, width: 240),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        box(height: 44, width: 100, radius: 14),
                        const SizedBox(width: 8),
                        box(height: 44, width: 100, radius: 14),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    box(height: 20, width: 180),
                    const SizedBox(height: 14),
                    box(height: 54, width: double.infinity, radius: 14),
                    const SizedBox(height: 10),
                    box(height: 54, width: double.infinity, radius: 14),
                    const SizedBox(height: 10),
                    box(height: 54, width: double.infinity, radius: 14),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    box(height: 20, width: 160),
                    const SizedBox(height: 14),
                    box(height: 10, width: double.infinity, radius: 999),
                    const SizedBox(height: 14),
                    box(height: 10, width: double.infinity, radius: 999),
                  ],
                ),
              ),
            ),
          ],
        )
            .animate(onPlay: (controller) => controller.repeat())
            .shimmer(duration: 1200.ms, color: shimmerColor),
      ],
    );
  }
}
