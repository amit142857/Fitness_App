import '../../../core/errors/gen_ui_exception.dart';
import '../domain/models/gen_ui_layout_response.dart';
import '../domain/repositories/gen_ui_repository.dart';

/// Stub implementation showing how to wire Gemini, Firebase AI Logic, or OpenAI
/// into the same [GenUiRepository] contract.
///
/// Replace the body of [generateLayout] with your HTTP / SDK call that sends
/// [systemPromptTemplate] and decodes the returned JSON into
/// [GenUiLayoutResponse.fromJson].
class RemoteGenUiService implements GenUiRepository {
  const RemoteGenUiService({this.apiKey});

  final String? apiKey;

  /// System prompt template enforcing the exact GenUI JSON schema contract.
  static const String systemPromptTemplate = '''
You are PulsePath GenUI, an AI travel and fitness dashboard planner.
Return ONLY valid JSON matching the schema below — no markdown fences, no prose.

{
  "id": "string",
  "prompt": "original user prompt",
  "title": "short dashboard title",
  "domain_tag": "Travel | Fitness | Wellness",
  "created_at": "ISO-8601 timestamp",
  "blocks": [
    // Supported block types:
    // 1. "header_card": { id, type, title, subtitle, badge, stats: [{label, value, icon}] }
    // 2. "day_accordion": { id, type, title, days: [{day_label, title, initially_expanded, stops: [{id, time, title, note, icon, is_done}]}] }
    // 3. "workout_timer": { id, type, title, duration_seconds, intensity_label, exercises: [{id, name, prescription, rest_note, is_completed}] }
    // 4. "checklist_card": { id, type, title, subtitle, items: [{id, label, category, is_checked}] }
    // 5. "budget_or_stat_card": { id, type, title, summary_label, summary_value, icon, metrics: [{label, value_label, progress, caption}] }
  ]
}
''';

  @override
  Future<GenUiLayoutResponse> generateLayout(String prompt) async {
    if (apiKey == null || apiKey!.trim().isEmpty) {
      throw const GenUiUnconfiguredException();
    }

    // Example integration point:
    // final response = await http.post(... body: {'system': systemPromptTemplate, 'prompt': prompt});
    // return GenUiLayoutResponse.fromJson(jsonDecode(response.body));
    throw const GenUiUnconfiguredException(
      'RemoteGenUiService is a stub. Plug in Gemini, Firebase AI Logic, or OpenAI to enable live generation.',
    );
  }
}
