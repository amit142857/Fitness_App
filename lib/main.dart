import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/gen_ui/presentation/providers/gen_ui_providers.dart';
import 'features/gen_ui/presentation/screens/gen_ui_dashboard_screen.dart';

void main() {
  runApp(const ProviderScope(child: PulsePathGenUiApp()));
}

class PulsePathGenUiApp extends ConsumerWidget {
  const PulsePathGenUiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const GenUiDashboardScreen(),
    );
  }
}
