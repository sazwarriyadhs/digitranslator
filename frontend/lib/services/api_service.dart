import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:8988/api/v2';
  
  // Mock login untuk development
  static Future<Map<String, dynamic>> login(String email, String password) async {
    print('⚠️ DEVELOPMENT MODE: Using mock login');
    return {
      'success': true,
      'token': 'dev_mock_token_12345',
      'user': {
        'id': 1,
        'email': email,
        'name': 'Development User',
        'plan': 'enterprise'
      }
    };
  }
  
  // Mock translation untuk development
  static Future<Map<String, dynamic>> translateText(
    String text, 
    String sourceLang, 
    String targetLang
  ) async {
    print('⚠️ DEVELOPMENT MODE: Mock translation');
    
    // Simulasi delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Mock translations
    final mockTranslations = {
      'en_id': 'Halo, ini adalah terjemahan mock',
      'en_ja': 'こんにちは、これはモック翻訳です',
      'en_ko': '안녕하세요, 이것은 모의 번역입니다',
      'en_zh': '你好，这是一个模拟翻译',
      'id_en': 'Hello, this is a mock translation',
      'default': 'This is a mock translation (development mode)'
    };
    
    final key = '$sourceLang-$targetLang';
    final translatedText = mockTranslations[key] ?? mockTranslations['default'] ?? text;
    
    return {
      'success': true,
      'translated_text': translatedText,
      'source_lang': sourceLang,
      'target_lang': targetLang,
      'original_text': text
    };
  }
  
  static Future<bool> healthCheck() async {
    return true; // Mock: selalu return true
  }
  
  static Future<List<dynamic>> getHistory() async {
    return []; // Mock: empty history
  }
  
  static Future<bool> saveTranslation(Map<String, dynamic> translation) async {
    return true; // Mock: selalu sukses
  }
  
  static Future<void> logout() async {
    // Mock: do nothing
  }
  
  static Future<Map<String, dynamic>> register(String email, String password, String fullName) async {
    return {'success': true};
  }
  
  static Future<Map<String, dynamic>> speechToText(List<int> audioBytes) async {
    return {'text': 'Mock transcription: Hello world', 'success': true};
  }
  
  static Future<List<int>> textToSpeech(String text, String language) async {
    return []; // Mock: return empty bytes
  }
}
