import '../domain/models/gen_ui_layout_response.dart';
import '../domain/repositories/gen_ui_repository.dart';

/// Deterministic local mock service so the app works immediately with zero API
/// keys. Every response is constructed as a raw JSON map and parsed through
/// [GenUiLayoutResponse.fromJson] to validate the real schema contract.
class MockGenUiService implements GenUiRepository {
  MockGenUiService({
    this.simulatedDelay = const Duration(milliseconds: 950),
  });

  final Duration simulatedDelay;
  int _counter = 0;

  @override
  Future<GenUiLayoutResponse> generateLayout(String prompt) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    _counter++;
    final trimmed = prompt.trim();
    final lower = trimmed.toLowerCase();
    final now = DateTime.now();
    final id = 'plan_${now.microsecondsSinceEpoch}_$_counter';

    final Map<String, dynamic> payload;
    if (_isPokharaOrTripPrompt(lower)) {
      payload = _buildPokharaTripJson(id: id, prompt: trimmed, createdAt: now);
    } else if (_isRunningPrompt(lower)) {
      payload = _buildRunningPlanJson(id: id, prompt: trimmed, createdAt: now);
    } else if (_isWorkoutPrompt(lower)) {
      payload = _buildBodyweightWorkoutJson(
        id: id,
        prompt: trimmed,
        createdAt: now,
      );
    } else if (_isTrekOrPackingPrompt(lower)) {
      payload = _buildTrekPackingJson(id: id, prompt: trimmed, createdAt: now);
    } else {
      payload = _buildGenericFallbackJson(
        id: id,
        prompt: trimmed,
        createdAt: now,
      );
    }

    return GenUiLayoutResponse.fromJson(payload);
  }

  bool _isPokharaOrTripPrompt(String p) =>
      p.contains('pokhara') ||
      p.contains('trip') ||
      p.contains('weekend') && p.contains('travel') ||
      p.contains('itinerary') ||
      p.contains('vacation');

  bool _isRunningPrompt(String p) =>
      p.contains('run') || p.contains('jog') || p.contains('mobility');

  bool _isWorkoutPrompt(String p) =>
      p.contains('workout') ||
      p.contains('bodyweight') ||
      p.contains('hiit') ||
      p.contains('fitness') ||
      p.contains('exercise') ||
      p.contains('gym');

  bool _isTrekOrPackingPrompt(String p) =>
      p.contains('trek') ||
      p.contains('hike') ||
      p.contains('packing') ||
      p.contains('mountain');

  Map<String, dynamic> _buildPokharaTripJson({
    required String id,
    required String prompt,
    required DateTime createdAt,
  }) {
    return {
      'id': id,
      'prompt': prompt,
      'title': '3-Day Pokhara Weekend Escape',
      'domain_tag': 'Travel',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': 'Pokhara Lakeside & Sarangkot',
          'subtitle':
              'Sunrise Annapurna views, peaceful Phewa Lake paddling, and relaxed café hopping across Lakeside.',
          'badge': 'Travel • 3 Days',
          'stats': [
            {'label': 'Budget', 'value': '\$240 est.', 'icon': 'wallet'},
            {'label': 'Pace', 'value': 'Balanced', 'icon': 'speed'},
            {'label': 'Best Window', 'value': 'Oct–Apr', 'icon': 'sunny'},
          ],
        },
        {
          'id': '${id}_days',
          'type': 'day_accordion',
          'title': 'Day-by-Day Itinerary',
          'days': [
            {
              'day_label': 'Day 1',
              'title': 'Lakeside Arrival & Golden Hour',
              'initially_expanded': true,
              'stops': [
                {
                  'id': 'p_d1_1',
                  'time': '01:00 PM',
                  'title': 'Check in at Lakeside Boutique Stay',
                  'note': 'Aim for North Lakeside for quieter mountain views.',
                  'icon': 'hotel',
                  'is_done': false,
                },
                {
                  'id': 'p_d1_2',
                  'time': '03:30 PM',
                  'title': 'Rowboat across Phewa Lake',
                  'note': 'Stop at Tal Barahi Temple island on your return.',
                  'icon': 'kayaking',
                  'is_done': false,
                },
                {
                  'id': 'p_d1_3',
                  'time': '06:30 PM',
                  'title': 'Thakali dinner by the shore',
                  'note': 'Ask for local Mustang buckwheat & lentil set.',
                  'icon': 'restaurant',
                  'is_done': false,
                },
              ],
            },
            {
              'day_label': 'Day 2',
              'title': 'Sarangkot Sunrise & Peace Pagoda',
              'initially_expanded': false,
              'stops': [
                {
                  'id': 'p_d2_1',
                  'time': '05:15 AM',
                  'title': 'Sunrise at Sarangkot Viewpoint',
                  'note': 'Bring a light windbreaker; clear skies peak before 7 AM.',
                  'icon': 'wb_twilight',
                  'is_done': false,
                },
                {
                  'id': 'p_d2_2',
                  'time': '11:00 AM',
                  'title': 'Davis Falls & Gupteshwor Cave',
                  'note': 'Wear grippy sandals—mist makes stone steps slick.',
                  'icon': 'water',
                  'is_done': false,
                },
                {
                  'id': 'p_d2_3',
                  'time': '04:00 PM',
                  'title': 'Hike up to World Peace Pagoda',
                  'note': '35-min forested trail with panoramic valley vistas.',
                  'icon': 'hiking',
                  'is_done': false,
                },
              ],
            },
            {
              'day_label': 'Day 3',
              'title': 'Morning Coffee & Departure',
              'initially_expanded': false,
              'stops': [
                {
                  'id': 'p_d3_1',
                  'time': '08:00 AM',
                  'title': 'Specialty pour-over & bakery breakfast',
                  'note': 'Try Himalayan single-origin beans near Street 15.',
                  'icon': 'coffee',
                  'is_done': false,
                },
                {
                  'id': 'p_d3_2',
                  'time': '10:30 AM',
                  'title': 'Pick up local tea & woven crafts',
                  'note': 'Leave room in your daypack before heading to airport.',
                  'icon': 'shopping_bag',
                  'is_done': false,
                },
              ],
            },
          ],
        },
        {
          'id': '${id}_budget',
          'type': 'budget_or_stat_card',
          'title': 'Estimated Budget Breakdown',
          'summary_label': 'Total 3-Day Estimate',
          'summary_value': '\$240',
          'icon': 'wallet',
          'metrics': [
            {
              'label': 'Stay (2 nights)',
              'value_label': '\$110',
              'progress': 0.46,
              'caption': '46% of total',
            },
            {
              'label': 'Food & Cafés',
              'value_label': '\$58',
              'progress': 0.24,
              'caption': '24% of total',
            },
            {
              'label': 'Activities & Boating',
              'value_label': '\$42',
              'progress': 0.18,
              'caption': '18% of total',
            },
            {
              'label': 'Local Transport',
              'value_label': '\$30',
              'progress': 0.12,
              'caption': '12% of total',
            },
          ],
        },
        {
          'id': '${id}_packing',
          'type': 'checklist_card',
          'title': 'Smart Packing Checklist',
          'subtitle': 'Light essentials for lake breezes & sunrise chill',
          'items': [
            {'id': 'pk_1', 'label': 'Lightweight windbreaker', 'category': 'Clothing', 'is_checked': true},
            {'id': 'pk_2', 'label': 'Grippy walking shoes', 'category': 'Footwear', 'is_checked': true},
            {'id': 'pk_3', 'label': 'Polarized sunglasses & SPF', 'category': 'Sun', 'is_checked': false},
            {'id': 'pk_4', 'label': 'Portable power bank', 'category': 'Tech', 'is_checked': false},
            {'id': 'pk_5', 'label': 'Reusable water bottle', 'category': 'Gear', 'is_checked': false},
            {'id': 'pk_6', 'label': 'Small NPR cash notes', 'category': 'Money', 'is_checked': false},
          ],
        },
      ],
    };
  }

  Map<String, dynamic> _buildBodyweightWorkoutJson({
    required String id,
    required String prompt,
    required DateTime createdAt,
  }) {
    return {
      'id': id,
      'prompt': prompt,
      'title': '20-Min Bodyweight Home Workout',
      'domain_tag': 'Fitness',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': 'No-Equipment Full Body Burn',
          'subtitle':
              'High-efficiency circuit mixing strength, core stability, and cardio intervals for small spaces.',
          'badge': 'Fitness • HIIT',
          'stats': [
            {'label': 'Duration', 'value': '20 min', 'icon': 'timer'},
            {'label': 'Level', 'value': 'Intermediate', 'icon': 'fitness'},
            {'label': 'Est. Burn', 'value': '~230 kcal', 'icon': 'fire'},
          ],
        },
        {
          'id': '${id}_timer',
          'type': 'workout_timer',
          'title': 'Guided Circuit Timer',
          'duration_seconds': 1200,
          'intensity_label': '40s work / 20s rest',
          'exercises': [
            {
              'id': 'ex_1',
              'name': 'Jumping Jacks + Arm Circles',
              'prescription': '2 min warm-up',
              'rest_note': 'Keep shoulders relaxed',
              'is_completed': false,
            },
            {
              'id': 'ex_2',
              'name': 'Tempo Air Squats',
              'prescription': '3 × 15 reps',
              'rest_note': '3-sec lower, drive up',
              'is_completed': false,
            },
            {
              'id': 'ex_3',
              'name': 'Push-Ups (or Incline)',
              'prescription': '3 × 12 reps',
              'rest_note': 'Core braced, elbows 45°',
              'is_completed': false,
            },
            {
              'id': 'ex_4',
              'name': 'Reverse Lunges',
              'prescription': '3 × 10 / leg',
              'rest_note': 'Light knee tap control',
              'is_completed': false,
            },
            {
              'id': 'ex_5',
              'name': 'Mountain Climbers',
              'prescription': '3 × 40 sec',
              'rest_note': 'Fast knee drive, flat hips',
              'is_completed': false,
            },
            {
              'id': 'ex_6',
              'name': 'Forearm Plank Hold',
              'prescription': '2 × 45 sec',
              'rest_note': 'Slow nasal exhale',
              'is_completed': false,
            },
          ],
        },
        {
          'id': '${id}_stats',
          'type': 'budget_or_stat_card',
          'title': 'Session Intensity Summary',
          'summary_label': 'Target Energy Output',
          'summary_value': '230 kcal',
          'icon': 'fire',
          'metrics': [
            {
              'label': 'Lower Body Strength',
              'value_label': '85%',
              'progress': 0.85,
              'caption': 'Quads, glutes & calves',
            },
            {
              'label': 'Cardio Output',
              'value_label': '78%',
              'progress': 0.78,
              'caption': 'Zone 3–4 average',
            },
            {
              'label': 'Upper Body & Push',
              'value_label': '65%',
              'progress': 0.65,
              'caption': 'Chest, delts & triceps',
            },
            {
              'label': 'Core Stability',
              'value_label': '72%',
              'progress': 0.72,
              'caption': 'Anti-extension focus',
            },
          ],
        },
        {
          'id': '${id}_prep',
          'type': 'checklist_card',
          'title': 'Quick Setup Checklist',
          'subtitle': 'Get your space ready before hitting Start',
          'items': [
            {'id': 'wp_1', 'label': 'Exercise mat or soft rug', 'category': 'Gear', 'is_checked': true},
            {'id': 'wp_2', 'label': 'Chilled water bottle nearby', 'category': 'Hydration', 'is_checked': false},
            {'id': 'wp_3', 'label': 'Small hand towel', 'category': 'Comfort', 'is_checked': false},
            {'id': 'wp_4', 'label': 'Clear 2m × 2m floor space', 'category': 'Space', 'is_checked': false},
          ],
        },
      ],
    };
  }

  Map<String, dynamic> _buildRunningPlanJson({
    required String id,
    required String prompt,
    required DateTime createdAt,
  }) {
    return {
      'id': id,
      'prompt': prompt,
      'title': '5-Day Morning Run & Mobility',
      'domain_tag': 'Fitness',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': 'Morning Runner Foundation',
          'subtitle':
              'Build aerobic consistency without knee fatigue by pairing short easy runs with daily hip & ankle mobility.',
          'badge': 'Fitness • 5 Days',
          'stats': [
            {'label': 'Weekly Volume', 'value': '14 km', 'icon': 'speed'},
            {'label': 'Daily Time', 'value': '25 min', 'icon': 'timer'},
            {'label': 'Difficulty', 'value': 'Beginner', 'icon': 'fitness'},
          ],
        },
        {
          'id': '${id}_days',
          'type': 'day_accordion',
          'title': '5-Day Schedule',
          'days': [
            {
              'day_label': 'Day 1',
              'title': 'Easy Run-Walk Interval',
              'initially_expanded': true,
              'stops': [
                {'id': 'r_1', 'time': '06:30 AM', 'title': 'Dynamic ankle & hip opener', 'note': '5 min leg swings & calf raises.', 'icon': 'fitness_center', 'is_done': false},
                {'id': 'r_2', 'time': '06:35 AM', 'title': 'Run 3 min / Walk 1 min × 5', 'note': 'Conversational pace throughout.', 'icon': 'directions_run', 'is_done': false},
              ],
            },
            {
              'day_label': 'Day 2',
              'title': 'Active Mobility Reset',
              'initially_expanded': false,
              'stops': [
                {'id': 'r_3', 'time': '06:45 AM', 'title': '90/90 hip flow & thoracic twist', 'note': 'Move slowly for 15 min.', 'icon': 'self_improvement', 'is_done': false},
              ],
            },
            {
              'day_label': 'Day 3',
              'title': 'Steady 3.5 km Aerobic Run',
              'initially_expanded': false,
              'stops': [
                {'id': 'r_4', 'time': '06:30 AM', 'title': 'Easy flat route', 'note': 'Finish feeling like you could do 1 km more.', 'icon': 'directions_run', 'is_done': false},
              ],
            },
          ],
        },
        {
          'id': '${id}_timer',
          'type': 'workout_timer',
          'title': 'Post-Run Mobility Timer',
          'duration_seconds': 480,
          'intensity_label': 'Easy recovery',
          'exercises': [
            {'id': 'rm_1', 'name': 'Kneeling Hip Flexor Stretch', 'prescription': '60s / side', 'rest_note': 'Squeeze rear glute', 'is_completed': false},
            {'id': 'rm_2', 'name': 'Wall Calf Stretch', 'prescription': '45s / side', 'rest_note': 'Heel flat', 'is_completed': false},
            {'id': 'rm_3', 'name': 'Hamstring Sweep Flow', 'prescription': '10 / side', 'rest_note': 'Smooth breathing', 'is_completed': false},
          ],
        },
        {
          'id': '${id}_stats',
          'type': 'budget_or_stat_card',
          'title': 'Weekly Focus Balance',
          'summary_label': 'Total Active Time',
          'summary_value': '125 min',
          'icon': 'analytics',
          'metrics': [
            {'label': 'Zone 2 Aerobic Base', 'value_label': '70%', 'progress': 0.70, 'caption': 'Builds endurance safely'},
            {'label': 'Joint Mobility', 'value_label': '20%', 'progress': 0.20, 'caption': 'Hips, ankles, calves'},
            {'label': 'Light Strides', 'value_label': '10%', 'progress': 0.10, 'caption': 'Neuromuscular pop'},
          ],
        },
      ],
    };
  }

  Map<String, dynamic> _buildTrekPackingJson({
    required String id,
    required String prompt,
    required DateTime createdAt,
  }) {
    return {
      'id': id,
      'prompt': prompt,
      'title': 'Weekend Mountain Trek Kit',
      'domain_tag': 'Travel',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': 'Alpine Day & Overnight Kit',
          'subtitle':
              'Ultra-light checklist and cost breakdown tailored for crisp mountain mornings and steep ridgelines.',
          'badge': 'Travel • Trek',
          'stats': [
            {'label': 'Pack Weight', 'value': '6.5 kg', 'icon': 'speed'},
            {'label': 'Est. Spend', 'value': '\$165', 'icon': 'wallet'},
            {'label': 'Elevation', 'value': '2,600m', 'icon': 'sunny'},
          ],
        },
        {
          'id': '${id}_checklist',
          'type': 'checklist_card',
          'title': 'Trail Gear Checklist',
          'subtitle': 'Check off each item as you pack your rucksack',
          'items': [
            {'id': 'tk_1', 'label': 'Moisture-wicking base layer', 'category': 'Clothing', 'is_checked': true},
            {'id': 'tk_2', 'label': 'Packable rain shell', 'category': 'Weather', 'is_checked': false},
            {'id': 'tk_3', 'label': 'Broken-in trail boots', 'category': 'Footwear', 'is_checked': true},
            {'id': 'tk_4', 'label': 'Headlamp + spare battery', 'category': 'Safety', 'is_checked': false},
            {'id': 'tk_5', 'label': 'Electrolyte packets (4×)', 'category': 'Nutrition', 'is_checked': false},
            {'id': 'tk_6', 'label': 'Blister tape & first-aid pouch', 'category': 'Safety', 'is_checked': false},
          ],
        },
        {
          'id': '${id}_budget',
          'type': 'budget_or_stat_card',
          'title': 'Weekend Trek Budget',
          'summary_label': 'Estimated Total',
          'summary_value': '\$165',
          'icon': 'wallet',
          'metrics': [
            {'label': 'Permits & Entry', 'value_label': '\$35', 'progress': 0.21, 'caption': 'Conservation fees'},
            {'label': 'Teahouse Stay', 'value_label': '\$50', 'progress': 0.30, 'caption': '1 mountain night'},
            {'label': 'Trail Meals & Tea', 'value_label': '\$45', 'progress': 0.27, 'caption': 'Hot meals + snacks'},
            {'label': 'Transport Shuttle', 'value_label': '\$35', 'progress': 0.22, 'caption': 'Round trip'},
          ],
        },
      ],
    };
  }

  Map<String, dynamic> _buildGenericFallbackJson({
    required String id,
    required String prompt,
    required DateTime createdAt,
  }) {
    final safePrompt = prompt.isEmpty ? 'Custom Travel & Fitness Plan' : prompt;
    return {
      'id': id,
      'prompt': safePrompt,
      'title': 'Custom Interactive Plan',
      'domain_tag': 'Smart Plan',
      'created_at': createdAt.toIso8601String(),
      'blocks': [
        {
          'id': '${id}_header',
          'type': 'header_card',
          'title': safePrompt,
          'subtitle':
              'Generated using the flexible GenUI fallback template. Connect a live LLM via RemoteGenUiService for tailored results.',
          'badge': 'Demo • GenUI',
          'stats': [
            {'label': 'Mode', 'value': 'Mock Local', 'icon': 'info'},
            {'label': 'Widgets', 'value': '4 Native', 'icon': 'analytics'},
            {'label': 'Status', 'value': 'Interactive', 'icon': 'speed'},
          ],
        },
        {
          'id': '${id}_checklist',
          'type': 'checklist_card',
          'title': 'Actionable Next Steps',
          'subtitle': 'Track your prep right inside this generated card',
          'items': [
            {'id': 'g_1', 'label': 'Confirm schedule window', 'category': 'Plan', 'is_checked': true},
            {'id': 'g_2', 'label': 'Set realistic budget or goal', 'category': 'Target', 'is_checked': false},
            {'id': 'g_3', 'label': 'Prepare required gear or notes', 'category': 'Prep', 'is_checked': false},
            {'id': 'g_4', 'label': 'Pin this plan to Recent Plans', 'category': 'Save', 'is_checked': false},
          ],
        },
        {
          'id': '${id}_metrics',
          'type': 'budget_or_stat_card',
          'title': 'Effort & Readiness Estimate',
          'summary_label': 'Readiness Score',
          'summary_value': '78%',
          'icon': 'analytics',
          'metrics': [
            {'label': 'Clarity of Goal', 'value_label': '82%', 'progress': 0.82, 'caption': 'Based on your prompt'},
            {'label': 'Time Efficiency', 'value_label': '74%', 'progress': 0.74, 'caption': 'Suggested cadence'},
            {'label': 'Ease of Setup', 'value_label': '90%', 'progress': 0.90, 'caption': 'Ready to start today'},
          ],
        },
      ],
    };
  }
}
