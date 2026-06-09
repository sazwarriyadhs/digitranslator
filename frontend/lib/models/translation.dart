class TranslationModel {
  final String sourceText;
  final String translatedText;
  final String sourceLang;
  final String targetLang;
  final DateTime timestamp;
  
  TranslationModel({
    required this.sourceText,
    required this.translatedText,
    required this.sourceLang,
    required this.targetLang,
    required this.timestamp,
  });
  
  factory TranslationModel.fromJson(Map<String, dynamic> json) {
    return TranslationModel(
      sourceText: json['source_text'] ?? json['sourceText'],
      translatedText: json['translated_text'] ?? json['translatedText'],
      sourceLang: json['source_lang'] ?? json['sourceLang'],
      targetLang: json['target_lang'] ?? json['targetLang'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'source_text': sourceText,
      'translated_text': translatedText,
      'source_lang': sourceLang,
      'target_lang': targetLang,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}