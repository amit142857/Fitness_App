import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Skeleton shimmer placeholders displayed while the AI generates a layout.
class DashboardShimmerSkeleton extends StatelessWidget {
  const DashboardShimmerSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
        .shimmer(duration: 1200.ms, color: shimmerColor);
  }
}
