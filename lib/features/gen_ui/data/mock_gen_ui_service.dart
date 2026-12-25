import 'dart:math';

import '../domain/models/gen_ui_layout_response.dart';
import '../domain/repositories/gen_ui_repository.dart';
import 'prompt_analyzer.dart';

/// Dynamic local GenUI engine that parses real intent, duration, budget,
/// destination, equipment, and intensity from ANY prompt and procedurally
/// composes varied, interactive native widget layouts.
///
/// Zero API keys required — every payload is still emitted as raw JSON and
/// parsed through [GenUiLayoutResponse.fromJson] to validate the real contract.
class MockGenUiService implements GenUiRepository {
  MockGenUiService({
    this.simulatedDelay = const Duration(milliseconds: 950),
  });

  final Duration simulatedDelay;
  final Map<String, int> _promptSeedCounts = <String, int>{};
  int _counter = 0;

  @override
  Future<GenUiLayoutResponse> generateLayout(String prompt) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    _counter++;
    final trimmed = prompt.trim();
    final key = trimmed.toLowerCase();
    final variation = _promptSeedCounts.update(key, (v) => v + 1, ifAbsent: () => 0);

    final parsed = ParsedPrompt.parse(trimmed);
    final seed = key.hashCode ^ (variation * 7919) ^ (_counter * 17);
    final rng = Random(seed);
    final now = DateTime.now();
    final id = 'plan_${now.microsecondsSinceEpoch}_$_counter';

    final payload = switch (parsed.intent) {
      PromptIntent.hybrid => _buildHybridPayload(
          id: id,
          parsed: parsed,
          variation: variation,
          rng: rng,
          createdAt: now,
        ),
      PromptIntent.travel => _buildTravelPayload(
          id: id,
          parsed: parsed,
          variation: variation,
          rng: rng,
          createdAt: now,
        ),
      PromptIntent.trek => _buildTrekPayload(
          id: id,
          parsed: parsed,
          variation: variation,
          rng: rng,
          createdAt: now,
        ),
      PromptIntent.running => _buildRunningPayload(
          id: id,
          parsed: parsed,
          variation: variation,
          rng: rng,
          createdAt: now,
        ),
      PromptIntent.yogaMobility || PromptIntent.workout => _buildWorkoutPayload(
          id: id,
          parsed: parsed,
          variation: variation,
          rng: rng,
          createdAt: now,
        ),
    };

    return GenUiLayoutResponse.fromJson(payload);
  }

  // ---------------------------------------------------------------------------
  // 1. Travel Layout
  // ---------------------------------------------------------------------------
  Map<String, dynamic> _buildTravelPayload({
    required String id,
    required ParsedPrompt parsed,
    required int variation,
    required Random rng,
    required DateTime createdAt,
  }) {
    final days = _buildDestinationDays(parsed, variation, rng);
    final budget = _buildBudgetBlock(id: id, parsed: parsed, rng: rng);
    final checklist = _buildTravelChecklistBlock(id: id, parsed: parsed, rng: rng);
    final secondaryBlocks = variation.isOdd
        ? [days, checklist, budget]
        : [days, budget, checklist];

    final badgeSuffix = variation > 0 ? ' • Remix #$variation' : '';
    final tierLabel = parsed.isLuxury
        ? 'Luxury'
        : parsed.isBudget
            ? 'Budget-Friendly'
            : parsed.vibe;

    return {
      'id': id,
      'prompt': parsed.rawPrompt,
      'title': '${parsed.days}-Day ${parsed.subject} Escape',
      'domain_tag': 'Travel',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': '${parsed.subject} ${parsed.vibe} Plan',
          'subtitle':
              'Dynamically assembled ${parsed.days}-day ${tierLabel.toLowerCase()} itinerary tailored for ${parsed.groupType.toLowerCase()} travel with a ${parsed.pace.toLowerCase()} rhythm.',
          'badge': 'Travel • ${parsed.days} Days$badgeSuffix',
          'stats': [
            {
              'label': 'Budget',
              'value': '${parsed.currencySymbol}${parsed.budgetAmount}',
              'icon': 'wallet',
            },
            {'label': 'Pace', 'value': parsed.pace, 'icon': 'speed'},
            {'label': 'Vibe', 'value': tierLabel, 'icon': 'sunny'},
          ],
        },
        ...secondaryBlocks,
      ],
    };
  }

  // ---------------------------------------------------------------------------
  // 2. Trek Layout
  // ---------------------------------------------------------------------------
  Map<String, dynamic> _buildTrekPayload({
    required String id,
    required ParsedPrompt parsed,
    required int variation,
    required Random rng,
    required DateTime createdAt,
  }) {
    final days = _buildTrekDays(parsed, rng);
    final weightKg = (4.5 + (parsed.days * 0.7) + rng.nextDouble() * 0.8)
        .toStringAsFixed(1);
    final elevation = 1800 + (parsed.days * 320) + (rng.nextInt(4) * 150);

    return {
      'id': id,
      'prompt': parsed.rawPrompt,
      'title': '${parsed.days}-Day ${parsed.subject} Trek',
      'domain_tag': 'Travel',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': '${parsed.subject} Trail Kit',
          'subtitle':
              'Route pacing, pack checklist, and budget estimate tuned for a ${parsed.difficulty.toLowerCase()} ${parsed.days}-day alpine push.',
          'badge': 'Trek • ${parsed.days} Days',
          'stats': [
            {'label': 'Pack Weight', 'value': '$weightKg kg', 'icon': 'speed'},
            {
              'label': 'Est. Spend',
              'value': '${parsed.currencySymbol}${parsed.budgetAmount}',
              'icon': 'wallet',
            },
            {'label': 'Peak Alt.', 'value': '${elevation}m', 'icon': 'sunny'},
          ],
        },
        days,
        _buildTrekChecklistBlock(id: id, parsed: parsed, rng: rng),
        _buildBudgetBlock(id: id, parsed: parsed, rng: rng),
      ],
    };
  }

  // ---------------------------------------------------------------------------
  // 3. Workout / Yoga / Mobility Layout
  // ---------------------------------------------------------------------------
  Map<String, dynamic> _buildWorkoutPayload({
    required String id,
    required ParsedPrompt parsed,
    required int variation,
    required Random rng,
    required DateTime createdAt,
  }) {
    final isYoga = parsed.intent == PromptIntent.yogaMobility;
    final durationSeconds = parsed.minutes * 60;
    final kcalPerMin = switch (parsed.difficulty) {
      'Advanced' => isYoga ? 4.5 : 13.0,
      'Beginner' => isYoga ? 3.0 : 8.0,
      _ => isYoga ? 3.8 : 11.0,
    };
    final estCalories = (parsed.minutes * kcalPerMin).round();
    final exerciseCount = (parsed.minutes / 4).round().clamp(4, 9);
    final exercises = _selectExercises(
      parsed: parsed,
      count: exerciseCount,
      rng: rng,
    );
    final intensityLabel = isYoga
        ? 'Slow nasal breath'
        : switch (parsed.difficulty) {
            'Advanced' => '45s work / 15s rest',
            'Beginner' => '30s work / 30s rest',
            _ => '40s work / 20s rest',
          };

    final focusMetrics = _buildFitnessMetrics(
      parsed: parsed,
      estCalories: estCalories,
      rng: rng,
    );
    final prepChecklist = _buildWorkoutChecklist(id: id, parsed: parsed, rng: rng);
    final badgeSuffix = variation > 0 ? ' • Remix #$variation' : '';

    return {
      'id': id,
      'prompt': parsed.rawPrompt,
      'title': '${parsed.minutes}-Min ${parsed.subject} Session',
      'domain_tag': 'Fitness',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': '${parsed.equipment} ${parsed.subject}',
          'subtitle':
              'Custom ${parsed.minutes}-minute ${parsed.difficulty.toLowerCase()} session with $exerciseCount targeted movements and live interval tracking.',
          'badge':
              'Fitness • ${isYoga ? 'Mobility' : parsed.focusArea}$badgeSuffix',
          'stats': [
            {
              'label': 'Duration',
              'value': '${parsed.minutes} min',
              'icon': 'timer',
            },
            {
              'label': 'Level',
              'value': parsed.difficulty,
              'icon': 'fitness',
            },
            {
              'label': 'Est. Burn',
              'value': '~$estCalories kcal',
              'icon': 'fire',
            },
          ],
        },
        {
          'id': '${id}_timer',
          'type': 'workout_timer',
          'title': isYoga ? 'Guided Flow Timer' : 'Live Circuit Timer',
          'duration_seconds': durationSeconds,
          'intensity_label': intensityLabel,
          'exercises': exercises,
        },
        focusMetrics,
        prepChecklist,
      ],
    };
  }

  // ---------------------------------------------------------------------------
  // 4. Running Plan Layout
  // ---------------------------------------------------------------------------
  Map<String, dynamic> _buildRunningPayload({
    required String id,
    required ParsedPrompt parsed,
    required int variation,
    required Random rng,
    required DateTime createdAt,
  }) {
    final dayCount = parsed.days.clamp(2, 7);
    final baseKm = parsed.difficulty == 'Advanced'
        ? 6.0
        : parsed.difficulty == 'Beginner'
            ? 2.5
            : 4.0;
    final totalKm = (baseKm * dayCount * 0.85).round();

    final runDays = List<Map<String, dynamic>>.generate(dayCount, (index) {
      final isRest = index == 2 && dayCount >= 4;
      final isLong = index == dayCount - 1;
      final distance = (baseKm + (isLong ? 1.5 : index * 0.3)).toStringAsFixed(1);
      final title = isRest
          ? 'Active Mobility & Recovery'
          : isLong
              ? 'Long Easy Run ($distance km)'
              : index.isEven
                  ? 'Aerobic Base ($distance km)'
                  : 'Strides & Cadence Drill';
      return {
        'day_label': 'Day ${index + 1}',
        'title': title,
        'initially_expanded': index == 0,
        'stops': isRest
            ? [
                {
                  'id': '${id}_r_${index}_1',
                  'time': '06:45 AM',
                  'title': '90/90 Hip & Thoracic Flow',
                  'note': '15 min slow movement to reset joints.',
                  'icon': 'self_improvement',
                  'is_done': false,
                },
              ]
            : [
                {
                  'id': '${id}_r_${index}_1',
                  'time': '06:30 AM',
                  'title': 'Warm-up leg swings & ankle circles',
                  'note': '5 min dynamic prep before stepping out.',
                  'icon': 'fitness_center',
                  'is_done': false,
                },
                {
                  'id': '${id}_r_${index}_2',
                  'time': '06:35 AM',
                  'title': index.isEven
                      ? 'Steady $distance km conversational run'
                      : 'Run 4 min / brisk walk 1 min × ${parsed.minutes ~/ 5}',
                  'note': 'Keep breathing smooth and shoulders dropped.',
                  'icon': 'directions_run',
                  'is_done': false,
                },
              ],
      };
    });

    return {
      'id': id,
      'prompt': parsed.rawPrompt,
      'title': '$dayCount-Day Running & Mobility Plan',
      'domain_tag': 'Fitness',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': '${parsed.subject} Plan',
          'subtitle':
              'Progressive $dayCount-day running block pairing aerobic base work with joint-friendly cooldown flows.',
          'badge': 'Fitness • $dayCount Days',
          'stats': [
            {'label': 'Volume', 'value': '$totalKm km', 'icon': 'speed'},
            {'label': 'Daily Time', 'value': '${parsed.minutes} min', 'icon': 'timer'},
            {'label': 'Level', 'value': parsed.difficulty, 'icon': 'fitness'},
          ],
        },
        {
          'id': '${id}_days',
          'type': 'day_accordion',
          'title': '$dayCount-Day Run Schedule',
          'days': runDays,
        },
        {
          'id': '${id}_timer',
          'type': 'workout_timer',
          'title': 'Post-Run Mobility Timer',
          'duration_seconds': 480,
          'intensity_label': 'Easy recovery',
          'exercises': _selectExercises(
            parsed: ParsedPrompt(
              rawPrompt: parsed.rawPrompt,
              intent: PromptIntent.yogaMobility,
              subject: 'Mobility',
              days: parsed.days,
              minutes: 8,
              budgetAmount: parsed.budgetAmount,
              currencySymbol: parsed.currencySymbol,
              difficulty: parsed.difficulty,
              pace: parsed.pace,
              equipment: 'Bodyweight',
              focusArea: 'Mobility & Flow',
              vibe: parsed.vibe,
              groupType: parsed.groupType,
              isLuxury: parsed.isLuxury,
              isBudget: parsed.isBudget,
            ),
            count: 4,
            rng: rng,
          ),
        },
        _buildFitnessMetrics(
          parsed: parsed,
          estCalories: totalKm * 62,
          rng: rng,
        ),
      ],
    };
  }

  // ---------------------------------------------------------------------------
  // 5. Hybrid Travel + Fitness Layout
  // ---------------------------------------------------------------------------
  Map<String, dynamic> _buildHybridPayload({
    required String id,
    required ParsedPrompt parsed,
    required int variation,
    required Random rng,
    required DateTime createdAt,
  }) {
    final days = _buildDestinationDays(parsed, variation, rng);
    final exercises = _selectExercises(
      parsed: parsed,
      count: 4,
      rng: rng,
    );

    return {
      'id': id,
      'prompt': parsed.rawPrompt,
      'title': '${parsed.days}-Day Active ${parsed.subject} Plan',
      'domain_tag': 'Travel + Fitness',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': 'Active ${parsed.subject} Escape',
          'subtitle':
              'Combined travel itinerary with a hotel-room ${parsed.minutes}-min ${parsed.equipment.toLowerCase()} workout so you stay energized on the road.',
          'badge': 'Hybrid • ${parsed.days} Days',
          'stats': [
            {
              'label': 'Budget',
              'value': '${parsed.currencySymbol}${parsed.budgetAmount}',
              'icon': 'wallet',
            },
            {'label': 'Daily Sweat', 'value': '${parsed.minutes} min', 'icon': 'timer'},
            {'label': 'Level', 'value': parsed.difficulty, 'icon': 'fitness'},
          ],
        },
        days,
        {
          'id': '${id}_timer',
          'type': 'workout_timer',
          'title': 'Travel Morning Workout',
          'duration_seconds': parsed.minutes * 60,
          'intensity_label': '40s work / 20s rest',
          'exercises': exercises,
        },
        _buildBudgetBlock(id: id, parsed: parsed, rng: rng),
        _buildTravelChecklistBlock(id: id, parsed: parsed, rng: rng),
      ],
    };
  }

  // ---------------------------------------------------------------------------
  // Procedural Builders & Content Pools
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _buildDestinationDays(
    ParsedPrompt parsed,
    int variation,
    Random rng,
  ) {
    final lowerSubject = parsed.subject.toLowerCase();
    final curated = _curatedStopsFor(lowerSubject);
    final pool = curated ?? _proceduralStopsForVibe(parsed.subject, parsed.vibe);

    // Rotate starting offset on each variation so remix feels genuinely fresh.
    final rotated = List<Map<String, String>>.from(pool);
    if (rotated.length > 2) {
      final shift = (variation * 2) % rotated.length;
      final head = rotated.sublist(0, shift);
      rotated
        ..removeRange(0, shift)
        ..addAll(head);
    }

    final timeSlots = ['08:30 AM', '12:15 PM', '03:45 PM', '07:00 PM'];
    final dayThemes = [
      'Arrival & Local Highlights',
      'Signature Views & Culture',
      'Hidden Gems & Slow Food',
      'Outdoor Adventure Loop',
      'Markets, Craft & Sunset',
      'Neighborhood Deep Dive',
      'Farewell Brunch & Wrap-Up',
    ];

    final days = List<Map<String, dynamic>>.generate(parsed.days, (dayIdx) {
      final stopsPerDay = parsed.pace == 'High Energy'
          ? 4
          : parsed.pace == 'Relaxed'
              ? 2
              : 3;
      final stops = List<Map<String, dynamic>>.generate(stopsPerDay, (sIdx) {
        final item = rotated[(dayIdx * stopsPerDay + sIdx) % rotated.length];
        return {
          'id': 'stop_${parsed.subject.hashCode}_${dayIdx}_${sIdx}_$variation',
          'time': timeSlots[sIdx % timeSlots.length],
          'title': item['title']!,
          'note': item['note']!,
          'icon': item['icon']!,
          'is_done': false,
        };
      });

      return {
        'day_label': 'Day ${dayIdx + 1}',
        'title': dayThemes[dayIdx % dayThemes.length],
        'initially_expanded': dayIdx == 0,
        'stops': stops,
      };
    });

    return {
      'id': 'days_${parsed.subject.hashCode}_$variation',
      'type': 'day_accordion',
      'title': '${parsed.days}-Day ${parsed.subject} Itinerary',
      'days': days,
    };
  }

  Map<String, dynamic> _buildTrekDays(ParsedPrompt parsed, Random rng) {
    final stages = [
      ('Trailhead Check-in & Warm-Up Walk', 'Start slow, verify permits, and dial in pack straps.', 'hiking'),
      ('Ridgeline Climb & Teahouse Stop', 'Refill electrolytes every hour on steep switchbacks.', 'wb_twilight'),
      ('Panoramic Summit Push', 'Pre-dawn start for crisp mountain visibility.', 'wb_twilight'),
      ('Alpine Valley Loop & Recovery', 'Gentle descent with hot soup stop by the river.', 'water'),
      ('Descent & Celebration Meal', 'Protect knees on steps using trekking poles.', 'restaurant'),
    ];

    final days = List<Map<String, dynamic>>.generate(parsed.days, (i) {
      final stage = stages[i % stages.length];
      return {
        'day_label': 'Day ${i + 1}',
        'title': stage.$1,
        'initially_expanded': i == 0,
        'stops': [
          {
            'id': 'tk_d_${i}_1',
            'time': '06:30 AM',
            'title': stage.$1,
            'note': stage.$2,
            'icon': stage.$3,
            'is_done': false,
          },
          {
            'id': 'tk_d_${i}_2',
            'time': '01:00 PM',
            'title': 'Trail lunch & hydration reset',
            'note': 'Target 1L water + salty snack before final stretch.',
            'icon': 'restaurant',
            'is_done': false,
          },
        ],
      };
    });

    return {
      'id': 'trek_days_${rng.nextInt(99999)}',
      'type': 'day_accordion',
      'title': 'Trail Stage Breakdown',
      'days': days,
    };
  }

  Map<String, dynamic> _buildBudgetBlock({
    required String id,
    required ParsedPrompt parsed,
    required Random rng,
  }) {
    final total = parsed.budgetAmount;
    final stayPct = parsed.isLuxury ? 0.50 : parsed.isBudget ? 0.36 : 0.44;
    final foodPct = 0.25;
    final actPct = 0.19;
    final stay = (total * stayPct).round();
    final food = (total * foodPct).round();
    final activities = (total * actPct).round();
    final transport = (total - stay - food - activities).clamp(0, total);
    final sym = parsed.currencySymbol;

    return {
      'id': '${id}_budget',
      'type': 'budget_or_stat_card',
      'title': 'Estimated Budget Breakdown',
      'summary_label': '${parsed.days}-Day Total Estimate',
      'summary_value': '$sym$total',
      'icon': 'wallet',
      'metrics': [
        {
          'label': 'Stay (${(parsed.days - 1).clamp(1, 14)} nights)',
          'value_label': '$sym$stay',
          'progress': (stay / total).clamp(0.05, 1.0),
          'caption': '${((stay / total) * 100).round()}% of total',
        },
        {
          'label': 'Food & Local Cafés',
          'value_label': '$sym$food',
          'progress': (food / total).clamp(0.05, 1.0),
          'caption': '${((food / total) * 100).round()}% of total',
        },
        {
          'label': 'Experiences & Entry',
          'value_label': '$sym$activities',
          'progress': (activities / total).clamp(0.05, 1.0),
          'caption': '${((activities / total) * 100).round()}% of total',
        },
        {
          'label': 'Local Transport',
          'value_label': '$sym$transport',
          'progress': (transport / total).clamp(0.05, 1.0),
          'caption': '${((transport / total) * 100).round()}% of total',
        },
      ],
    };
  }

  Map<String, dynamic> _buildFitnessMetrics({
    required ParsedPrompt parsed,
    required int estCalories,
    required Random rng,
  }) {
    int jitter(int base) => (base + rng.nextInt(15) - 7).clamp(35, 96);

    final primary = jitter(84);
    final secondary = jitter(74);
    final cardio = jitter(parsed.focusArea == 'HIIT Cardio' ? 92 : 70);
    final core = jitter(parsed.focusArea == 'Core & Abs' ? 94 : 68);

    return {
      'id': 'fit_metrics_${rng.nextInt(99999)}',
      'type': 'budget_or_stat_card',
      'title': 'Session Intensity Profile',
      'summary_label': 'Target Energy Output',
      'summary_value': '$estCalories kcal',
      'icon': 'fire',
      'metrics': [
        {
          'label': '${parsed.focusArea} Focus',
          'value_label': '$primary%',
          'progress': primary / 100,
          'caption': 'Primary training stimulus',
        },
        {
          'label': 'Cardio Output',
          'value_label': '$cardio%',
          'progress': cardio / 100,
          'caption': parsed.difficulty == 'Advanced' ? 'Zone 4 peaks' : 'Zone 2–3 average',
        },
        {
          'label': 'Mobility & Control',
          'value_label': '$secondary%',
          'progress': secondary / 100,
          'caption': 'Controlled tempo & range',
        },
        {
          'label': 'Core Stability',
          'value_label': '$core%',
          'progress': core / 100,
          'caption': 'Postural bracing throughout',
        },
      ],
    };
  }

  Map<String, dynamic> _buildTravelChecklistBlock({
    required String id,
    required ParsedPrompt parsed,
    required Random rng,
  }) {
    final isCoastal = parsed.vibe == 'Coastal';
    final items = <Map<String, dynamic>>[
      {'id': '${id}_c1', 'label': isCoastal ? 'Quick-dry swimwear & towel' : 'Lightweight breathable layer', 'category': 'Clothing', 'is_checked': true},
      {'id': '${id}_c2', 'label': 'Comfortable walking shoes', 'category': 'Footwear', 'is_checked': true},
      {'id': '${id}_c3', 'label': 'Polarized sunglasses & SPF 50', 'category': 'Sun', 'is_checked': false},
      {'id': '${id}_c4', 'label': 'Portable power bank & cable', 'category': 'Tech', 'is_checked': false},
      {'id': '${id}_c5', 'label': 'Reusable insulated bottle', 'category': 'Gear', 'is_checked': false},
      {'id': '${id}_c6', 'label': 'Offline maps + local cash', 'category': 'Essentials', 'is_checked': false},
    ];

    if (parsed.intent == PromptIntent.hybrid) {
      items.add({
        'id': '${id}_c7',
        'label': 'Compact travel workout attire',
        'category': 'Fitness',
        'is_checked': false,
      });
    }

    return {
      'id': '${id}_checklist',
      'type': 'checklist_card',
      'title': '${parsed.subject} Packing Checklist',
      'subtitle': 'Curated for ${parsed.days} days • ${parsed.vibe} vibe',
      'items': items,
    };
  }

  Map<String, dynamic> _buildTrekChecklistBlock({
    required String id,
    required ParsedPrompt parsed,
    required Random rng,
  }) {
    return {
      'id': '${id}_trek_list',
      'type': 'checklist_card',
      'title': 'Trail Gear Checklist',
      'subtitle': 'Check off each item before loading your pack',
      'items': [
        {'id': '${id}_t1', 'label': 'Moisture-wicking base layer', 'category': 'Clothing', 'is_checked': true},
        {'id': '${id}_t2', 'label': 'Packable rain & wind shell', 'category': 'Weather', 'is_checked': false},
        {'id': '${id}_t3', 'label': 'Broken-in trail boots', 'category': 'Footwear', 'is_checked': true},
        {'id': '${id}_t4', 'label': 'Headlamp + spare battery', 'category': 'Safety', 'is_checked': false},
        {'id': '${id}_t5', 'label': 'Electrolyte packets (${parsed.days * 2}×)', 'category': 'Hydration', 'is_checked': false},
        {'id': '${id}_t6', 'label': 'Blister tape & first-aid kit', 'category': 'Safety', 'is_checked': false},
      ],
    };
  }

  Map<String, dynamic> _buildWorkoutChecklist({
    required String id,
    required ParsedPrompt parsed,
    required Random rng,
  }) {
    final items = <Map<String, dynamic>>[
      {'id': '${id}_w1', 'label': 'Exercise mat or soft surface', 'category': 'Gear', 'is_checked': true},
      {'id': '${id}_w2', 'label': 'Chilled water bottle nearby', 'category': 'Hydration', 'is_checked': false},
      {'id': '${id}_w3', 'label': 'Small hand towel', 'category': 'Comfort', 'is_checked': false},
      {'id': '${id}_w4', 'label': 'Clear 2m × 2m floor area', 'category': 'Space', 'is_checked': false},
    ];
    if (parsed.equipment != 'Bodyweight') {
      items.insert(0, {
        'id': '${id}_w0',
        'label': '${parsed.equipment} set ready & warmed up',
        'category': 'Equipment',
        'is_checked': false,
      });
    }
    return {
      'id': '${id}_prep',
      'type': 'checklist_card',
      'title': 'Quick Setup Checklist',
      'subtitle': 'Prepare before tapping Start on the timer',
      'items': items,
    };
  }

  List<Map<String, dynamic>> _selectExercises({
    required ParsedPrompt parsed,
    required int count,
    required Random rng,
  }) {
    final pool = List<Map<String, String>>.from(
      _exercisePoolFor(parsed.focusArea, parsed.equipment),
    )..shuffle(rng);

    final sets = parsed.difficulty == 'Advanced'
        ? 4
        : parsed.difficulty == 'Beginner'
            ? 2
            : 3;

    return pool.take(count).indexed.map((entry) {
      final (idx, ex) = entry;
      final rx = ex['rx']!.replaceAll('{sets}', '$sets');
      return {
        'id': 'ex_${idx}_${rng.nextInt(9999)}',
        'name': ex['name']!,
        'prescription': rx,
        'rest_note': ex['note']!,
        'is_completed': false,
      };
    }).toList(growable: false);
  }

  List<Map<String, String>>? _curatedStopsFor(String lowerSubject) {
    if (lowerSubject.contains('pokhara')) {
      return const [
        {'title': 'Check in at Lakeside Stay', 'note': 'North Lakeside offers calmer mountain views.', 'icon': 'hotel'},
        {'title': 'Rowboat on Phewa Lake', 'note': 'Stop at Tal Barahi Temple island on return.', 'icon': 'kayaking'},
        {'title': 'Thakali dinner by the shore', 'note': 'Try the Mustang buckwheat & lentil set.', 'icon': 'restaurant'},
        {'title': 'Sarangkot Sunrise Viewpoint', 'note': 'Bring a light windbreaker before 7 AM.', 'icon': 'wb_twilight'},
        {'title': 'Davis Falls & Gupteshwor Cave', 'note': 'Grippy sandals help on misty stone steps.', 'icon': 'water'},
        {'title': 'World Peace Pagoda Hike', 'note': '35-min forested climb with valley vistas.', 'icon': 'hiking'},
        {'title': 'Himalayan pour-over coffee', 'note': 'Relaxed morning brew near Street 15.', 'icon': 'coffee'},
        {'title': 'Local tea & craft market', 'note': 'Pick up orthodox Ilam tea before leaving.', 'icon': 'shopping_bag'},
      ];
    }
    if (lowerSubject.contains('tokyo')) {
      return const [
        {'title': 'Senso-ji Temple morning walk', 'note': 'Arrive before 8:30 AM to beat crowds.', 'icon': 'place'},
        {'title': 'Tsukiji Outer Market lunch', 'note': 'Sample tamagoyaki & fresh sashimi skewers.', 'icon': 'restaurant'},
        {'title': 'Shibuya Sky sunset deck', 'note': 'Book timed entry a week ahead.', 'icon': 'wb_twilight'},
        {'title': 'Meiji Jingu forested stroll', 'note': 'Peaceful cedar path beside Harajuku.', 'icon': 'hiking'},
        {'title': 'Specialty kissaten coffee break', 'note': 'Try hand-drip dark roast in Shimokitazawa.', 'icon': 'coffee'},
        {'title': 'TeamLab digital art exhibit', 'note': 'Wear cuffed trousers for mirror rooms.', 'icon': 'sunny'},
        {'title': 'Shinjuku Omoide Yokocho dinner', 'note': 'Cozy yakitori alleys after dusk.', 'icon': 'restaurant'},
        {'title': 'Akihabara & stationery hunt', 'note': 'Great spot for tech accessories & notebooks.', 'icon': 'shopping_bag'},
      ];
    }
    if (lowerSubject.contains('bali')) {
      return const [
        {'title': 'Tegallalang Rice Terrace walk', 'note': 'Early golden light before tour buses.', 'icon': 'wb_twilight'},
        {'title': 'Ubud café & smoothie bowl', 'note': 'Fresh tropical breakfast overlooking palms.', 'icon': 'coffee'},
        {'title': 'Tirta Empul water temple', 'note': 'Sarongs are provided at the entrance.', 'icon': 'water'},
        {'title': 'Canggu beach sunset session', 'note': 'Catch surf sets along Batu Bolong.', 'icon': 'sunny'},
        {'title': 'Warung nasi campur dinner', 'note': 'Order sambal matah on the side.', 'icon': 'restaurant'},
        {'title': 'Coastal cliff viewpoint stroll', 'note': 'Bring sunscreen and refillable bottle.', 'icon': 'hiking'},
        {'title': 'Local artisan market browse', 'note': 'Handwoven bags & organic cacao.', 'icon': 'shopping_bag'},
      ];
    }
    if (lowerSubject.contains('goa')) {
      return const [
        {'title': 'Morning swim at Palolem Cove', 'note': 'Calm turquoise water before 10 AM.', 'icon': 'water'},
        {'title': 'Fontainhas Latin Quarter walk', 'note': 'Colorful Portuguese lanes & bakeries.', 'icon': 'place'},
        {'title': 'Beachfront seafood thali', 'note': 'Fresh catch with kokum sol kadhi.', 'icon': 'restaurant'},
        {'title': 'Chapora Fort golden hour', 'note': 'Sweeping views over Vagator coastline.', 'icon': 'wb_twilight'},
        {'title': 'Artisanal café & cold brew', 'note': 'Shaded courtyard spots in Assagao.', 'icon': 'coffee'},
        {'title': 'Sunset kayak in backwaters', 'note': 'Quiet mangroves away from main beaches.', 'icon': 'kayaking'},
      ];
    }
    if (lowerSubject.contains('paris')) {
      return const [
        {'title': 'Croissant & espresso on Left Bank', 'note': 'Grab a warm sidewalk table early.', 'icon': 'coffee'},
        {'title': 'Louvre highlight route', 'note': 'Focus on one wing to avoid fatigue.', 'icon': 'place'},
        {'title': 'Seine riverfront promenade', 'note': 'Walk past bookstalls toward Île Saint-Louis.', 'icon': 'water'},
        {'title': 'Montmartre sunset stairs', 'note': 'Street musicians and panoramic rooftops.', 'icon': 'wb_twilight'},
        {'title': 'Bistro dinner in Le Marais', 'note': 'Reserve ahead for cozy evening seating.', 'icon': 'restaurant'},
        {'title': 'Vintage boutiques & patisserie', 'note': 'Save room for pistachio éclairs.', 'icon': 'shopping_bag'},
      ];
    }
    return null;
  }

  List<Map<String, String>> _proceduralStopsForVibe(String place, String vibe) {
    return [
      {'title': 'Morning coffee & orientation in $place', 'note': 'Start near the historic center for easy walking.', 'icon': 'coffee'},
      {'title': 'Signature $vibe landmark walk', 'note': 'Best light and fewer crowds before midday.', 'icon': 'place'},
      {'title': 'Local neighborhood lunch', 'note': 'Ask hosts for the busiest family-run kitchen.', 'icon': 'restaurant'},
      {'title': 'Scenic viewpoint & golden hour', 'note': 'Arrive 40 min prior to sunset for best color.', 'icon': 'wb_twilight'},
      {'title': 'Waterfront or park afternoon stroll', 'note': 'Ideal pace reset between bigger stops.', 'icon': 'hiking'},
      {'title': 'Artisan market & souvenir browse', 'note': 'Carry small notes for independent stalls.', 'icon': 'shopping_bag'},
      {'title': 'Regional tasting dinner', 'note': 'Sample 2–3 local specialties family style.', 'icon': 'restaurant'},
      {'title': 'Morning bakery & neighborhood loop', 'note': 'Slow final stroll before heading back.', 'icon': 'sunny'},
    ];
  }

  List<Map<String, String>> _exercisePoolFor(String focusArea, String equipment) {
    final isWeighted = equipment == 'Dumbbells' || equipment == 'Kettlebell' || equipment == 'Gym';
    return switch (focusArea) {
      'Upper Body' => isWeighted
          ? const [
              {'name': 'Overhead Press', 'rx': '{sets} × 10 reps', 'note': 'Ribs down, press straight up'},
              {'name': 'Single-Arm Row', 'rx': '{sets} × 12 / arm', 'note': 'Pull elbow toward hip'},
              {'name': 'Floor / Bench Press', 'rx': '{sets} × 12 reps', 'note': 'Control the lower for 2s'},
              {'name': 'Lateral Raises', 'rx': '{sets} × 15 reps', 'note': 'Soft elbows, zero swing'},
              {'name': 'Hammer Curls', 'rx': '{sets} × 12 reps', 'note': 'Keep shoulders pinned back'},
              {'name': 'Push-Up Finisher', 'rx': '2 × max clean reps', 'note': 'Full chest-to-floor range'},
            ]
          : const [
              {'name': 'Pike Push-Ups', 'rx': '{sets} × 10 reps', 'note': 'Bias shoulders & upper chest'},
              {'name': 'Tempo Push-Ups', 'rx': '{sets} × 12 reps', 'note': '3-sec lower, crisp drive'},
              {'name': 'Diamond Push-Ups', 'rx': '{sets} × 8–10 reps', 'note': 'Tricep focus, elbows tucked'},
              {'name': 'Prone Y-T-W Raises', 'rx': '{sets} × 10 each', 'note': 'Fire upper back posture'},
              {'name': 'Plank Shoulder Taps', 'rx': '{sets} × 16 taps', 'note': 'Minimize hip sway'},
              {'name': 'Bear Crawl Hold', 'rx': '3 × 30 sec', 'note': 'Knees hovering 2cm off floor'},
            ],
      'Lower Body' => isWeighted
          ? const [
              {'name': 'Goblet Squats', 'rx': '{sets} × 12 reps', 'note': 'Elbows inside knees at bottom'},
              {'name': 'Romanian Deadlifts', 'rx': '{sets} × 12 reps', 'note': 'Hinge hips back, flat spine'},
              {'name': 'Split Squats', 'rx': '{sets} × 10 / leg', 'note': 'Tall torso, drive front heel'},
              {'name': 'Weighted Glute Bridge', 'rx': '{sets} × 15 reps', 'note': '1s squeeze at the top'},
              {'name': 'Standing Calf Raises', 'rx': '{sets} × 18 reps', 'note': 'Full stretch on bottom'},
            ]
          : const [
              {'name': 'Tempo Air Squats', 'rx': '{sets} × 15 reps', 'note': '3s down, pause 1s at bottom'},
              {'name': 'Alternating Reverse Lunges', 'rx': '{sets} × 10 / leg', 'note': 'Light knee tap control'},
              {'name': 'Single-Leg Glute Bridge', 'rx': '{sets} × 12 / leg', 'note': 'Hips level at top'},
              {'name': 'Cossack Squats', 'rx': '{sets} × 8 / side', 'note': 'Open hips & adductors'},
              {'name': 'Wall Sit Isometric', 'rx': '3 × 45 sec', 'note': 'Breathe steadily'},
              {'name': 'Jump Squats', 'rx': '{sets} × 10 reps', 'note': 'Land softly through midfoot'},
            ],
      'Core & Abs' => const [
          {'name': 'Hollow Body Hold', 'rx': '{sets} × 30 sec', 'note': 'Press lower back into floor'},
          {'name': 'Dead Bugs', 'rx': '{sets} × 10 / side', 'note': 'Move slow, exhale on reach'},
          {'name': 'Bicycle Crunches', 'rx': '{sets} × 16 reps', 'note': 'Rotate ribcage, not neck'},
          {'name': 'Side Plank Lift', 'rx': '{sets} × 35s / side', 'note': 'Stack hips & ankles'},
          {'name': 'Forearm Plank Saw', 'rx': '{sets} × 12 reps', 'note': 'Controlled forward glide'},
          {'name': 'Reverse Crunches', 'rx': '{sets} × 14 reps', 'note': 'Curl pelvis gently up'},
        ],
      'Mobility & Flow' => const [
          {'name': 'Cat-Cow Spine Wave', 'rx': '90 sec flow', 'note': 'Sync arch/round with breath'},
          {'name': '90/90 Hip Switches', 'rx': '{sets} × 8 / side', 'note': 'Tall chest, slow rotation'},
          {'name': 'World’s Greatest Stretch', 'rx': '{sets} × 5 / side', 'note': 'Open chest toward front knee'},
          {'name': 'Downward Dog Pedal', 'rx': '60 sec hold', 'note': 'Alternate heel drops'},
          {'name': 'Child’s Pose Side Reach', 'rx': '45s / side', 'note': 'Breathe wide into lats'},
          {'name': 'Wall Calf Stretch', 'rx': '45s / side', 'note': 'Keep rear heel flat'},
        ],
      _ => const [
          {'name': 'Jumping Jacks + Arm Circles', 'rx': '90 sec warm-up', 'note': 'Loosen shoulders & ankles'},
          {'name': 'Tempo Air Squats', 'rx': '{sets} × 15 reps', 'note': '3-sec lower, drive up'},
          {'name': 'Push-Ups (or Incline)', 'rx': '{sets} × 12 reps', 'note': 'Core braced, elbows 45°'},
          {'name': 'Reverse Lunges', 'rx': '{sets} × 10 / leg', 'note': 'Soft knee tap control'},
          {'name': 'Mountain Climbers', 'rx': '{sets} × 40 sec', 'note': 'Fast knee drive, flat hips'},
          {'name': 'Forearm Plank Hold', 'rx': '2 × 45 sec', 'note': 'Slow nasal exhale'},
          {'name': 'Burpee Step-Backs', 'rx': '{sets} × 8 reps', 'note': 'Smooth athletic rhythm'},
          {'name': 'Dead Bugs', 'rx': '{sets} × 10 / side', 'note': 'Keep low back grounded'},
        ],
    };
  }
}
