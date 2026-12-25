import '../../../../core/utils/json_parser_helpers.dart';

/// Polymorphic UI block emitted by the AI backend and rendered into a native
/// Flutter widget by `GenUiRenderer`.
sealed class GenUiBlock {
  const GenUiBlock({required this.id, required this.type});

  final String id;
  final String type;

  Map<String, dynamic> toJson();

  factory GenUiBlock.fromJson(Map<String, dynamic> json) {
    final type = JsonParserHelpers.readString(json, 'type', fallback: 'unknown');
    final id = JsonParserHelpers.readString(json, 'id', fallback: '${type}_0');

    return switch (type) {
      'header_card' => HeaderCardBlock.fromJson(id, json),
      'day_accordion' => DayAccordionBlock.fromJson(id, json),
      'workout_timer' => WorkoutTimerBlock.fromJson(id, json),
      'checklist_card' => ChecklistCardBlock.fromJson(id, json),
      'budget_or_stat_card' => BudgetOrStatCardBlock.fromJson(id, json),
      _ => UnknownGenUiBlock(id: id, type: type, rawJson: json),
    };
  }
}

/// Quick-stat chip shown inside a [HeaderCardBlock].
class QuickStatChip {
  const QuickStatChip({
    required this.label,
    required this.value,
    this.iconName = 'info',
  });

  final String label;
  final String value;
  final String iconName;

  factory QuickStatChip.fromJson(Map<String, dynamic> json) {
    return QuickStatChip(
      label: JsonParserHelpers.readString(json, 'label'),
      value: JsonParserHelpers.readString(json, 'value'),
      iconName: JsonParserHelpers.readString(json, 'icon', fallback: 'info'),
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'value': value,
        'icon': iconName,
      };
}

/// 1. Hero summary header card with badge and quick-stat chips.
final class HeaderCardBlock extends GenUiBlock {
  const HeaderCardBlock({
    required super.id,
    required this.title,
    required this.subtitle,
    required this.badge,
    this.stats = const [],
  }) : super(type: 'header_card');

  final String title;
  final String subtitle;
  final String badge;
  final List<QuickStatChip> stats;

  factory HeaderCardBlock.fromJson(String id, Map<String, dynamic> json) {
    final statObjects = JsonParserHelpers.readObjectList(json, 'stats');
    return HeaderCardBlock(
      id: id,
      title: JsonParserHelpers.readString(json, 'title', fallback: 'Generated Plan'),
      subtitle: JsonParserHelpers.readString(json, 'subtitle'),
      badge: JsonParserHelpers.readString(json, 'badge', fallback: 'AI Plan'),
      stats: statObjects.map(QuickStatChip.fromJson).toList(growable: false),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'badge': badge,
        'stats': stats.map((e) => e.toJson()).toList(growable: false),
      };
}

/// A timed stop inside an itinerary day.
class ItineraryStop {
  const ItineraryStop({
    required this.id,
    required this.time,
    required this.title,
    required this.note,
    this.iconName = 'place',
    this.isDone = false,
  });

  final String id;
  final String time;
  final String title;
  final String note;
  final String iconName;
  final bool isDone;

  ItineraryStop copyWith({bool? isDone}) => ItineraryStop(
        id: id,
        time: time,
        title: title,
        note: note,
        iconName: iconName,
        isDone: isDone ?? this.isDone,
      );

  factory ItineraryStop.fromJson(Map<String, dynamic> json) {
    return ItineraryStop(
      id: JsonParserHelpers.readString(json, 'id'),
      time: JsonParserHelpers.readString(json, 'time'),
      title: JsonParserHelpers.readString(json, 'title'),
      note: JsonParserHelpers.readString(json, 'note'),
      iconName: JsonParserHelpers.readString(json, 'icon', fallback: 'place'),
      isDone: JsonParserHelpers.readBool(json, 'is_done'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time,
        'title': title,
        'note': note,
        'icon': iconName,
        'is_done': isDone,
      };
}

/// A single collapsible day inside [DayAccordionBlock].
class ItineraryDay {
  const ItineraryDay({
    required this.dayLabel,
    required this.title,
    required this.stops,
    this.initiallyExpanded = false,
  });

  final String dayLabel;
  final String title;
  final List<ItineraryStop> stops;
  final bool initiallyExpanded;

  factory ItineraryDay.fromJson(Map<String, dynamic> json) {
    final stopsJson = JsonParserHelpers.readObjectList(json, 'stops');
    return ItineraryDay(
      dayLabel: JsonParserHelpers.readString(json, 'day_label', fallback: 'Day'),
      title: JsonParserHelpers.readString(json, 'title'),
      stops: stopsJson.map(ItineraryStop.fromJson).toList(growable: false),
      initiallyExpanded:
          JsonParserHelpers.readBool(json, 'initially_expanded'),
    );
  }

  Map<String, dynamic> toJson() => {
        'day_label': dayLabel,
        'title': title,
        'initially_expanded': initiallyExpanded,
        'stops': stops.map((e) => e.toJson()).toList(growable: false),
      };
}

/// 2. Expandable multi-day travel itinerary accordion.
final class DayAccordionBlock extends GenUiBlock {
  const DayAccordionBlock({
    required super.id,
    required this.title,
    required this.days,
  }) : super(type: 'day_accordion');

  final String title;
  final List<ItineraryDay> days;

  factory DayAccordionBlock.fromJson(String id, Map<String, dynamic> json) {
    final daysJson = JsonParserHelpers.readObjectList(json, 'days');
    return DayAccordionBlock(
      id: id,
      title: JsonParserHelpers.readString(json, 'title', fallback: 'Itinerary'),
      days: daysJson.map(ItineraryDay.fromJson).toList(growable: false),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'days': days.map((e) => e.toJson()).toList(growable: false),
      };
}

/// A single exercise entry inside [WorkoutTimerBlock].
class ExerciseItem {
  const ExerciseItem({
    required this.id,
    required this.name,
    required this.prescription,
    this.restNote = '',
    this.isCompleted = false,
  });

  final String id;
  final String name;
  final String prescription;
  final String restNote;
  final bool isCompleted;

  ExerciseItem copyWith({bool? isCompleted}) => ExerciseItem(
        id: id,
        name: name,
        prescription: prescription,
        restNote: restNote,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  factory ExerciseItem.fromJson(Map<String, dynamic> json) {
    return ExerciseItem(
      id: JsonParserHelpers.readString(json, 'id'),
      name: JsonParserHelpers.readString(json, 'name'),
      prescription: JsonParserHelpers.readString(json, 'prescription'),
      restNote: JsonParserHelpers.readString(json, 'rest_note'),
      isCompleted: JsonParserHelpers.readBool(json, 'is_completed'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'prescription': prescription,
        'rest_note': restNote,
        'is_completed': isCompleted,
      };
}

/// 3. Interactive workout card with a real countdown timer and exercise checklist.
final class WorkoutTimerBlock extends GenUiBlock {
  const WorkoutTimerBlock({
    required super.id,
    required this.title,
    required this.durationSeconds,
    required this.exercises,
    this.intensityLabel = 'Moderate',
  }) : super(type: 'workout_timer');

  final String title;
  final int durationSeconds;
  final String intensityLabel;
  final List<ExerciseItem> exercises;

  factory WorkoutTimerBlock.fromJson(String id, Map<String, dynamic> json) {
    final exercisesJson = JsonParserHelpers.readObjectList(json, 'exercises');
    final parsedSeconds = JsonParserHelpers.readInt(
      json,
      'duration_seconds',
      fallback: 1200,
    );
    return WorkoutTimerBlock(
      id: id,
      title: JsonParserHelpers.readString(
        json,
        'title',
        fallback: 'Guided Workout Timer',
      ),
      durationSeconds: parsedSeconds > 0 ? parsedSeconds : 60,
      intensityLabel: JsonParserHelpers.readString(
        json,
        'intensity_label',
        fallback: 'Moderate',
      ),
      exercises:
          exercisesJson.map(ExerciseItem.fromJson).toList(growable: false),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'duration_seconds': durationSeconds,
        'intensity_label': intensityLabel,
        'exercises': exercises.map((e) => e.toJson()).toList(growable: false),
      };
}

/// Single checkable item inside [ChecklistCardBlock].
class ChecklistEntry {
  const ChecklistEntry({
    required this.id,
    required this.label,
    this.category = '',
    this.isChecked = false,
  });

  final String id;
  final String label;
  final String category;
  final bool isChecked;

  ChecklistEntry copyWith({bool? isChecked}) => ChecklistEntry(
        id: id,
        label: label,
        category: category,
        isChecked: isChecked ?? this.isChecked,
      );

  factory ChecklistEntry.fromJson(Map<String, dynamic> json) {
    return ChecklistEntry(
      id: JsonParserHelpers.readString(json, 'id'),
      label: JsonParserHelpers.readString(json, 'label'),
      category: JsonParserHelpers.readString(json, 'category'),
      isChecked: JsonParserHelpers.readBool(json, 'is_checked'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'category': category,
        'is_checked': isChecked,
      };
}

/// 4. Interactive packing list or gear checklist with live progress tracking.
final class ChecklistCardBlock extends GenUiBlock {
  const ChecklistCardBlock({
    required super.id,
    required this.title,
    required this.subtitle,
    required this.items,
  }) : super(type: 'checklist_card');

  final String title;
  final String subtitle;
  final List<ChecklistEntry> items;

  factory ChecklistCardBlock.fromJson(String id, Map<String, dynamic> json) {
    final itemsJson = JsonParserHelpers.readObjectList(json, 'items');
    return ChecklistCardBlock(
      id: id,
      title: JsonParserHelpers.readString(json, 'title', fallback: 'Checklist'),
      subtitle: JsonParserHelpers.readString(json, 'subtitle'),
      items: itemsJson.map(ChecklistEntry.fromJson).toList(growable: false),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'items': items.map((e) => e.toJson()).toList(growable: false),
      };
}

/// Single metric bar inside [BudgetOrStatCardBlock].
class MetricStatItem {
  const MetricStatItem({
    required this.label,
    required this.valueLabel,
    required this.progress,
    this.caption = '',
  });

  final String label;
  final String valueLabel;
  /// Normalized ratio between 0.0 and 1.0.
  final double progress;
  final String caption;

  factory MetricStatItem.fromJson(Map<String, dynamic> json) {
    final rawProgress = JsonParserHelpers.readDouble(json, 'progress');
    return MetricStatItem(
      label: JsonParserHelpers.readString(json, 'label'),
      valueLabel: JsonParserHelpers.readString(json, 'value_label'),
      progress: rawProgress.clamp(0.0, 1.0),
      caption: JsonParserHelpers.readString(json, 'caption'),
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'value_label': valueLabel,
        'progress': progress,
        'caption': caption,
      };
}

/// 5. Budget breakdown or fitness telemetry metrics card with progress bars.
final class BudgetOrStatCardBlock extends GenUiBlock {
  const BudgetOrStatCardBlock({
    required super.id,
    required this.title,
    required this.summaryLabel,
    required this.summaryValue,
    required this.metrics,
    this.iconName = 'analytics',
  }) : super(type: 'budget_or_stat_card');

  final String title;
  final String summaryLabel;
  final String summaryValue;
  final String iconName;
  final List<MetricStatItem> metrics;

  factory BudgetOrStatCardBlock.fromJson(
    String id,
    Map<String, dynamic> json,
  ) {
    final metricsJson = JsonParserHelpers.readObjectList(json, 'metrics');
    return BudgetOrStatCardBlock(
      id: id,
      title: JsonParserHelpers.readString(json, 'title', fallback: 'Key Metrics'),
      summaryLabel: JsonParserHelpers.readString(json, 'summary_label'),
      summaryValue: JsonParserHelpers.readString(json, 'summary_value'),
      iconName:
          JsonParserHelpers.readString(json, 'icon', fallback: 'analytics'),
      metrics: metricsJson.map(MetricStatItem.fromJson).toList(growable: false),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'summary_label': summaryLabel,
        'summary_value': summaryValue,
        'icon': iconName,
        'metrics': metrics.map((e) => e.toJson()).toList(growable: false),
      };
}

/// Graceful fallback block when the AI emits an unsupported or newer `type`.
final class UnknownGenUiBlock extends GenUiBlock {
  const UnknownGenUiBlock({
    required super.id,
    required super.type,
    required this.rawJson,
  });

  final Map<String, dynamic> rawJson;

  @override
  Map<String, dynamic> toJson() => rawJson;
}
