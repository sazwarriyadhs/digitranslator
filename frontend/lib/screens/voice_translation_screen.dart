import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/translation_provider.dart';
import '../services/audio_service.dart';

class VoiceTranslationScreen extends StatefulWidget {
  const VoiceTranslationScreen({super.key});

  @override
  State<VoiceTranslationScreen> createState() => _VoiceTranslationScreenState();
}

class _VoiceTranslationScreenState extends State<VoiceTranslationScreen> {
  final TextEditingController _textController = TextEditingController();
  final AudioService _audioService = AudioService();
  
  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
  
  Future<void> _startRecording() async {
    final provider = Provider.of<TranslationProvider>(context, listen: false);
    provider.setRecording(true);
    
    final text = await _audioService.startRecording();
    if (text.isNotEmpty) {
      _textController.text = text;
      await provider.translateText(text);
    }
    
    provider.setRecording(false);
  }
  
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TranslationProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Translator'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _textController.clear();
              provider.clearText();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Language selector row
            Row(
              children: [
                Expanded(
                  child: _buildLanguageCard('From', provider.sourceLanguage, (lang) {
                    provider.setSourceLanguage(lang);
                    if (_textController.text.isNotEmpty) {
                      provider.translateText(_textController.text);
                    }
                  }),
                ),
                IconButton(
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () {
                    provider.swapLanguages();
                    if (_textController.text.isNotEmpty) {
                      provider.translateText(_textController.text);
                    }
                  },
                ),
                Expanded(
                  child: _buildLanguageCard('To', provider.targetLanguage, (lang) {
                    provider.setTargetLanguage(lang);
                    if (_textController.text.isNotEmpty) {
                      provider.translateText(_textController.text);
                    }
                  }),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Input text field
            Expanded(
              flex: 2,
              child: TextField(
                controller: _textController,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: 'Type or speak your text...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                onChanged: (value) => provider.translateText(value),
              ),
            ),
            const SizedBox(height: 16),
            // Voice recording button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: provider.isRecording ? null : _startRecording,
                icon: provider.isRecording
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.mic),
                label: Text(provider.isRecording ? 'Recording...' : 'Start Recording'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: provider.isRecording ? Colors.red : Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Translated result
            Expanded(
              flex: 1,
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.translate, color: Colors.blue),
                          const SizedBox(width: 8),
                          const Text('Translation', style: TextStyle(fontWeight: FontWeight.bold)),
                          const Spacer(),
                          if (provider.translatedText.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.volume_up),
                              onPressed: () => _audioService.playText(provider.translatedText, provider.targetLanguage),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(
                            provider.translatedText.isEmpty ? 'Translation will appear here...' : provider.translatedText,
                            style: TextStyle(fontSize: 16, color: provider.translatedText.isEmpty ? Colors.grey : Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLanguageCard(String label, String currentLang, Function(String) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: currentLang,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: const [
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'id', child: Text('Indonesian')),
            DropdownMenuItem(value: 'ja', child: Text('Japanese')),
            DropdownMenuItem(value: 'ko', child: Text('Korean')),
            DropdownMenuItem(value: 'zh', child: Text('Chinese')),
          ],
          onChanged: (value) => onChanged(value!),
        ),
      ],
    );
  }
}
