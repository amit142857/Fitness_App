/// App-wide constants and quick-tap prompt suggestions for the GenUI dashboard.
abstract final class AppConstants {
  static const String appName = 'PulsePath GenUI';
  static const String appTagline = 'AI-generated native dashboards';

  static const List<PromptSuggestion> suggestionChips = [
    PromptSuggestion(
      label: '3-day Pokhara trip',
      prompt: '3-day weekend trip to Pokhara',
      category: 'Travel',
    ),
    PromptSuggestion(
      label: '20-min bodyweight workout',
      prompt: '20-min bodyweight home workout',
      category: 'Fitness',
    ),
    PromptSuggestion(
      label: '5-day Tokyo (\$1200)',
      prompt: '5-day trip to Tokyo under \$1200',
      category: 'Travel',
    ),
    PromptSuggestion(
      label: '30-min upper body',
      prompt: '30-min upper body dumbbell workout',
      category: 'Fitness',
    ),
    PromptSuggestion(
      label: 'Bali + morning workouts',
      prompt: '4-day Bali trip with 15-min morning workouts',
      category: 'Hybrid',
    ),
    PromptSuggestion(
      label: '15-min yoga mobility',
      prompt: '15-min beginner morning yoga mobility flow',
      category: 'Fitness',
    ),
  ];
}

class PromptSuggestion {
  const PromptSuggestion({
    required this.label,
    required this.prompt,
    required this.category,
  });

  final String label;
  final String prompt;
  final String category;
}
