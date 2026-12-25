import '../models/gen_ui_layout_response.dart';

/// Abstraction for generating structured GenUI layouts from natural language.
///
/// Swap [MockGenUiService] with a remote implementation backed by Gemini,
/// Firebase AI Logic, or OpenAI without touching presentation code.
abstract interface class GenUiRepository {
  Future<GenUiLayoutResponse> generateLayout(String prompt);
}
