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
      label: '5-day morning runner plan',
      prompt: '5-day beginner morning running & mobility plan',
      category: 'Fitness',
    ),
    PromptSuggestion(
      label: 'Weekend trek packing list',
      prompt: 'Weekend mountain trek budget and packing checklist',
      category: 'Travel',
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
