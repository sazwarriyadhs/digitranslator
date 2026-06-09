import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/translation.dart';

class TranslationProvider extends ChangeNotifier {
  String _originalText = '';
  String _translatedText = '';
  String _sourceLanguage = 'en';
  String _targetLanguage = 'id';
  bool _isLoading = false;
  bool _isRecording = false;
  List<TranslationModel> _history = [];
  
  String get originalText => _originalText;
  String get translatedText => _translatedText;
  String get sourceLanguage => _sourceLanguage;
  String get targetLanguage => _targetLanguage;
  bool get isLoading => _isLoading;
  bool get isRecording => _isRecording;
  List<TranslationModel> get history => _history;
  
  void setOriginalText(String text) {
    _originalText = text;
    notifyListeners();
  }
  
  void setTranslatedText(String text) {
    _translatedText = text;
    notifyListeners();
  }
  
  void setSourceLanguage(String lang) {
    _sourceLanguage = lang;
    notifyListeners();
  }
  
  void setTargetLanguage(String lang) {
    _targetLanguage = lang;
    notifyListeners();
  }
  
  void setRecording(bool recording) {
    _isRecording = recording;
    notifyListeners();
  }
  
  void swapLanguages() {
    final temp = _sourceLanguage;
    _sourceLanguage = _targetLanguage;
    _targetLanguage = temp;
    notifyListeners();
  }
  
  void clearText() {
    _originalText = '';
    _translatedText = '';
    notifyListeners();
  }
  
  Future<void> translateText(String text) async {
    if (text.isEmpty) return;
    
    _originalText = text;
    _isLoading = true;
    notifyListeners();
    
    try {
      final result = await ApiService.translateText(text, _sourceLanguage, _targetLanguage);
      _translatedText = result['translated_text'] ?? 'Translation failed';
      
      final translation = TranslationModel(
        sourceText: _originalText,
        translatedText: _translatedText,
        sourceLang: _sourceLanguage,
        targetLang: _targetLanguage,
        timestamp: DateTime.now(),
      );
      _history.insert(0, translation);
      
      await ApiService.saveTranslation(translation.toJson());
    } catch (e) {
      _translatedText = 'Error: ${e.toString()}';
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  Future<void> loadHistory() async {
    try {
      final historyData = await ApiService.getHistory();
      _history = historyData.map((json) => TranslationModel.fromJson(json)).toList();
      notifyListeners();
    } catch (e) {}
  }
  
  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}
