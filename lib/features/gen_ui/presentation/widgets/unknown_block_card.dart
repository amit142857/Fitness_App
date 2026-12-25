import 'package:material_ui/material_ui.dart';

import '../../domain/models/gen_ui_block.dart';

/// Graceful fallback card rendered when the AI emits an unknown widget `type`.
class UnknownBlockCard extends StatelessWidget {
  const UnknownBlockCard({super.key, required this.block});

  final UnknownGenUiBlock block;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      color: colors.errorContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.extension_off_rounded,
              color: colors.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Unsupported widget block',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Received type "${block.type}". Update the app to render this component.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onErrorContainer.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
