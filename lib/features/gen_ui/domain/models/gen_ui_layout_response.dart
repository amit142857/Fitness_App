import '../../../../core/utils/json_parser_helpers.dart';
import 'gen_ui_block.dart';

/// Root structured JSON response returned by a GenUI AI service.
class GenUiLayoutResponse {
  const GenUiLayoutResponse({
    required this.id,
    required this.prompt,
    required this.title,
    required this.domainTag,
    required this.createdAt,
    required this.blocks,
    this.isPinned = false,
  });

  final String id;
  final String prompt;
  final String title;
  final String domainTag;
  final DateTime createdAt;
  final List<GenUiBlock> blocks;
  final bool isPinned;

  GenUiLayoutResponse copyWith({
    bool? isPinned,
    List<GenUiBlock>? blocks,
  }) {
    return GenUiLayoutResponse(
      id: id,
      prompt: prompt,
      title: title,
      domainTag: domainTag,
      createdAt: createdAt,
      blocks: blocks ?? this.blocks,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  factory GenUiLayoutResponse.fromJson(Map<String, dynamic> json) {
    final blocksJson = JsonParserHelpers.readObjectList(json, 'blocks');
    final createdAtStr = JsonParserHelpers.readString(json, 'created_at');
    return GenUiLayoutResponse(
      id: JsonParserHelpers.readString(
        json,
        'id',
        fallback: DateTime.now().microsecondsSinceEpoch.toString(),
      ),
      prompt: JsonParserHelpers.readString(json, 'prompt'),
      title: JsonParserHelpers.readString(
        json,
        'title',
        fallback: 'Generated Dashboard',
      ),
      domainTag: JsonParserHelpers.readString(
        json,
        'domain_tag',
        fallback: 'General',
      ),
      createdAt: DateTime.tryParse(createdAtStr) ?? DateTime.now(),
      blocks: blocksJson.map(GenUiBlock.fromJson).toList(growable: false),
      isPinned: JsonParserHelpers.readBool(json, 'is_pinned'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'prompt': prompt,
        'title': title,
        'domain_tag': domainTag,
        'created_at': createdAt.toIso8601String(),
        'is_pinned': isPinned,
        'blocks': blocks.map((b) => b.toJson()).toList(growable: false),
      };
}
