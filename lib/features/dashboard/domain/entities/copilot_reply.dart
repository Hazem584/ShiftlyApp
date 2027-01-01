class CopilotReply {
  const CopilotReply({
    required this.answer,
    required this.intent,
    this.highlights = const [],
    this.suggestions = const [],
    this.usedAiModel = false,
  });

  final String answer;
  final String intent;
  final List<({String label, String value})> highlights;
  final List<String> suggestions;
  final bool usedAiModel;

  factory CopilotReply.fromJson(Map<String, Object?> json) {
    final rawHighlights = json['highlights'];
    final highlights = rawHighlights is List
        ? rawHighlights
              .whereType<Map<Object?, Object?>>()
              .map(
                (item) => (
                  label: (item['label'] ?? '').toString(),
                  value: (item['value'] ?? '').toString(),
                ),
              )
              .toList(growable: false)
        : const <({String label, String value})>[];
    final rawSuggestions = json['suggestions'];
    final suggestions = rawSuggestions is List
        ? rawSuggestions.map((e) => e.toString()).toList(growable: false)
        : const <String>[];
    return CopilotReply(
      answer: (json['answer'] ?? '').toString(),
      intent: (json['intent'] ?? 'SUMMARY').toString(),
      highlights: highlights,
      suggestions: suggestions,
      usedAiModel: json['usedAiModel'] == true,
    );
  }
}
