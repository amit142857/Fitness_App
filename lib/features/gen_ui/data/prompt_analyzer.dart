/// Extracted structured intent and parameters from a free-form user prompt.
///
/// Used by `MockGenUiService` to procedurally assemble varied, context-aware
/// GenUI layouts instead of returning static templates.
enum PromptIntent {
  travel,
  trek,
  workout,
  yogaMobility,
  running,
  hybrid,
}

class ParsedPrompt {
  const ParsedPrompt({
    required this.rawPrompt,
    required this.intent,
    required this.subject,
    required this.days,
    required this.minutes,
    required this.budgetAmount,
    required this.currencySymbol,
    required this.difficulty,
    required this.pace,
    required this.equipment,
    required this.focusArea,
    required this.vibe,
    required this.groupType,
    required this.isLuxury,
    required this.isBudget,
  });

  final String rawPrompt;
  final PromptIntent intent;
  final String subject;
  final int days;
  final int minutes;
  final int budgetAmount;
  final String currencySymbol;
  final String difficulty;
  final String pace;
  final String equipment;
  final String focusArea;
  final String vibe;
  final String groupType;
  final bool isLuxury;
  final bool isBudget;

  static ParsedPrompt parse(String raw) {
    final cleaned = raw.trim();
    final lower = cleaned.toLowerCase();

    final hasTravel = _hasAny(lower, const [
      'trip',
      'travel',
      'visit',
      'itinerary',
      'vacation',
      'holiday',
      'weekend',
      'escape',
      'tour',
      'city',
      'beach',
      'flight',
      'pokhara',
      'tokyo',
      'kyoto',
      'bali',
      'goa',
      'paris',
      'london',
      'dubai',
      'bangkok',
      'kathmandu',
      'rome',
      'new york',
      'nyc',
      'singapore',
      'seoul',
    ]);

    final hasTrek = _hasAny(lower, const [
      'trek',
      'hike',
      'hiking',
      'trail',
      'mountain',
      'camp',
      'everest',
      'annapurna',
      'alpine',
      'summit',
      'backpack',
    ]);

    final hasRunning = _hasAny(lower, const [
      'run',
      'running',
      'jog',
      'sprint',
      'marathon',
      '5k',
      '10k',
      'half marathon',
    ]);

    final hasYoga = _hasAny(lower, const [
      'yoga',
      'stretch',
      'mobility',
      'flexibility',
      'pilates',
      'recovery',
      'cooldown',
      'meditat',
    ]);

    final hasWorkout = _hasAny(lower, const [
      'workout',
      'training',
      'exercise',
      'hiit',
      'cardio',
      'bodyweight',
      'dumbbell',
      'kettlebell',
      'barbell',
      'gym',
      'strength',
      'abs',
      'core',
      'upper body',
      'lower body',
      'leg day',
      'legs',
      'arms',
      'chest',
      'back',
      'push',
      'pull',
      'full body',
      'calisthenics',
      'burn',
    ]);

    final isFitnessAny = hasWorkout || hasRunning || hasYoga;
    final isTravelAny = hasTravel || hasTrek;

    final PromptIntent intent;
    if (isTravelAny && isFitnessAny) {
      intent = PromptIntent.hybrid;
    } else if (hasTrek) {
      intent = PromptIntent.trek;
    } else if (hasRunning && !hasWorkout) {
      intent = PromptIntent.running;
    } else if (hasYoga && !hasWorkout) {
      intent = PromptIntent.yogaMobility;
    } else if (hasWorkout) {
      intent = PromptIntent.workout;
    } else if (hasTravel) {
      intent = PromptIntent.travel;
    } else {
      // Smart default: if prompt mentions minutes -> workout, else travel plan.
      intent = RegExp(r'\b\d+\s*-?\s*(min|minute|mins)\b').hasMatch(lower)
          ? PromptIntent.workout
          : PromptIntent.travel;
    }

    final days = _extractDays(lower);
    final minutes = _extractMinutes(lower, intent);
    final (budgetAmount, currencySymbol, isLuxury, isBudget) =
        _extractBudget(lower, days, intent);
    final difficulty = _extractDifficulty(lower);
    final equipment = _extractEquipment(lower);
    final focusArea = _extractFocusArea(lower);
    final vibe = _extractVibe(lower, intent);
    final groupType = _extractGroupType(lower);
    final pace = _extractPace(lower);
    final subject = _extractSubject(cleaned, lower, intent, focusArea);

    return ParsedPrompt(
      rawPrompt: cleaned,
      intent: intent,
      subject: subject,
      days: days,
      minutes: minutes,
      budgetAmount: budgetAmount,
      currencySymbol: currencySymbol,
      difficulty: difficulty,
      pace: pace,
      equipment: equipment,
      focusArea: focusArea,
      vibe: vibe,
      groupType: groupType,
      isLuxury: isLuxury,
      isBudget: isBudget,
    );
  }

  static bool _hasAny(String text, List<String> keywords) =>
      keywords.any(text.contains);

  static int _extractDays(String lower) {
    final dayMatch = RegExp(r'(\d+)\s*-?\s*(day|days|d\b)').firstMatch(lower);
    if (dayMatch != null) {
      final parsed = int.tryParse(dayMatch.group(1)!) ?? 3;
      return parsed.clamp(1, 7);
    }
    if (lower.contains('weekend')) return 3;
    if (lower.contains('two weeks') || lower.contains('2 weeks')) return 7;
    if (lower.contains('week')) return 5;
    if (lower.contains('overnight')) return 2;
    return 3;
  }

  static int _extractMinutes(String lower, PromptIntent intent) {
    final minMatch =
        RegExp(r'(\d+)\s*-?\s*(min|mins|minute|minutes)\b').firstMatch(lower);
    if (minMatch != null) {
      final parsed = int.tryParse(minMatch.group(1)!) ?? 20;
      return parsed.clamp(5, 90);
    }
    final hrMatch = RegExp(r'(\d+)\s*-?\s*(hr|hour|hours)\b').firstMatch(lower);
    if (hrMatch != null) {
      final hrs = int.tryParse(hrMatch.group(1)!) ?? 1;
      return (hrs * 60).clamp(15, 120);
    }
    return switch (intent) {
      PromptIntent.yogaMobility => 15,
      PromptIntent.running => 30,
      _ => 20,
    };
  }

  static (int, String, bool, bool) _extractBudget(
    String lower,
    int days,
    PromptIntent intent,
  ) {
    final isLuxury = _hasAny(lower, const ['luxury', 'boutique', '5-star', 'splurge', 'resort']);
    final isBudget = _hasAny(lower, const ['budget', 'cheap', 'backpacker', 'frugal', 'affordable', 'under']);

    String symbol = '\$';
    if (lower.contains('€') || lower.contains('eur')) {
      symbol = '€';
    } else if (lower.contains('£') || lower.contains('gbp')) {
      symbol = '£';
    } else if (lower.contains('₹') || lower.contains('inr')) {
      symbol = '₹';
    } else if (lower.contains('npr') || lower.contains('rs')) {
      symbol = 'Rs ';
    }

    final moneyMatch = RegExp(
      r'[\$€£₹]\s*([\d,]+)|under\s*[\$€£₹]?\s*([\d,]+)|budget\s*(?:of)?\s*[\$€£₹]?\s*([\d,]+)|([\d,]+)\s*(usd|eur|gbp|inr|npr)',
    ).firstMatch(lower);

    if (moneyMatch != null) {
      final digits = moneyMatch.group(1) ??
          moneyMatch.group(2) ??
          moneyMatch.group(3) ??
          moneyMatch.group(4);
      final parsed = int.tryParse((digits ?? '').replaceAll(',', ''));
      if (parsed != null && parsed >= 20) {
        return (parsed, symbol, isLuxury, isBudget);
      }
    }

    final perDay = intent == PromptIntent.trek
        ? (isLuxury ? 130 : isBudget ? 45 : 70)
        : (isLuxury ? 240 : isBudget ? 60 : 105);
    return (perDay * days, symbol, isLuxury, isBudget);
  }

  static String _extractDifficulty(String lower) {
    if (_hasAny(lower, const ['beginner', 'easy', 'gentle', 'starter', 'first time'])) {
      return 'Beginner';
    }
    if (_hasAny(lower, const ['advanced', 'intense', 'hard', 'beast', 'pro', 'brutal', 'extreme'])) {
      return 'Advanced';
    }
    return 'Intermediate';
  }

  static String _extractEquipment(String lower) {
    if (lower.contains('kettlebell')) return 'Kettlebell';
    if (lower.contains('dumbbell')) return 'Dumbbells';
    if (lower.contains('barbell') || lower.contains('gym')) return 'Gym';
    if (lower.contains('band')) return 'Resistance Band';
    return 'Bodyweight';
  }

  static String _extractFocusArea(String lower) {
    if (_hasAny(lower, const ['upper body', 'arms', 'chest', 'shoulders', 'push'])) {
      return 'Upper Body';
    }
    if (_hasAny(lower, const ['lower body', 'leg', 'glute', 'squat'])) {
      return 'Lower Body';
    }
    if (_hasAny(lower, const ['core', 'abs', 'plank'])) {
      return 'Core & Abs';
    }
    if (_hasAny(lower, const ['back', 'pull', 'posture'])) {
      return 'Back & Posture';
    }
    if (_hasAny(lower, const ['hiit', 'cardio', 'fat burn', 'sweat'])) {
      return 'HIIT Cardio';
    }
    if (_hasAny(lower, const ['yoga', 'stretch', 'mobility', 'flexibility'])) {
      return 'Mobility & Flow';
    }
    if (_hasAny(lower, const ['run', 'jog', '5k', '10k', 'marathon'])) {
      return 'Running Endurance';
    }
    return 'Full Body';
  }

  static String _extractVibe(String lower, PromptIntent intent) {
    if (_hasAny(lower, const ['beach', 'coast', 'island', 'ocean'])) return 'Coastal';
    if (_hasAny(lower, const ['food', 'cafe', 'coffee', 'culinary', 'street food'])) return 'Foodie';
    if (_hasAny(lower, const ['culture', 'temple', 'museum', 'history'])) return 'Cultural';
    if (_hasAny(lower, const ['adventure', 'trek', 'hike', 'mountain'])) return 'Adventure';
    if (_hasAny(lower, const ['relax', 'chill', 'calm', 'spa', 'slow'])) return 'Relaxed';
    return switch (intent) {
      PromptIntent.trek => 'Alpine',
      PromptIntent.travel => 'Scenic',
      PromptIntent.hybrid => 'Active Travel',
      _ => 'Focused',
    };
  }

  static String _extractGroupType(String lower) {
    if (lower.contains('solo')) return 'Solo';
    if (_hasAny(lower, const ['couple', 'romantic', 'honeymoon', 'date'])) return 'Couple';
    if (_hasAny(lower, const ['family', 'kids', 'parents'])) return 'Family';
    if (_hasAny(lower, const ['friends', 'group', 'squad'])) return 'Friends';
    return 'Flexible';
  }

  static String _extractPace(String lower) {
    if (_hasAny(lower, const ['relax', 'slow', 'chill', 'easy'])) return 'Relaxed';
    if (_hasAny(lower, const ['packed', 'fast', 'intense', 'active'])) return 'High Energy';
    return 'Balanced';
  }

  static String _extractSubject(
    String cleaned,
    String lower,
    PromptIntent intent,
    String focusArea,
  ) {
    // Check known destinations first for crisp titles.
    const knownDestinations = {
      'pokhara': 'Pokhara',
      'tokyo': 'Tokyo',
      'kyoto': 'Kyoto',
      'bali': 'Bali',
      'goa': 'Goa',
      'kathmandu': 'Kathmandu',
      'paris': 'Paris',
      'london': 'London',
      'dubai': 'Dubai',
      'bangkok': 'Bangkok',
      'rome': 'Rome',
      'singapore': 'Singapore',
      'seoul': 'Seoul',
      'new york': 'New York',
      'nyc': 'New York',
      'reykjavik': 'Reykjavik',
      'lisbon': 'Lisbon',
      'everest': 'Everest Base Camp',
      'annapurna': 'Annapurna Circuit',
      'mustang': 'Upper Mustang',
    };
    for (final entry in knownDestinations.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }

    // Try extracting "trip to <Place>" / "visit <Place>" / "in <Place>".
    final toMatch = RegExp(
      r'(?:to|in|around|visit)\s+([a-zA-Z][a-zA-Z\s]{1,22}?)(?=\s+(?:under|with|for|budget|on|in|\$|€|£|₹|this|next)|[,.!?]|$)',
      caseSensitive: false,
    ).firstMatch(cleaned);
    if (toMatch != null) {
      final candidate = toMatch.group(1)!.trim();
      if (candidate.isNotEmpty && candidate.split(' ').length <= 3) {
        return _titleCase(candidate);
      }
    }

    return switch (intent) {
      PromptIntent.workout ||
      PromptIntent.yogaMobility ||
      PromptIntent.running =>
        focusArea,
      PromptIntent.trek => 'Mountain Ridge Trek',
      _ => cleaned.length <= 28
          ? _titleCase(cleaned)
          : '${_titleCase(cleaned.substring(0, 26).trim())}…',
    };
  }

  static String _titleCase(String input) {
    return input
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}
