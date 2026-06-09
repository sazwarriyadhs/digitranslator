import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'api_service.dart';

class AudioService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  
  Future<String> startRecording() async {
    if (await _recorder.hasPermission()) {
      final path = '${DateTime.now().millisecondsSinceEpoch}.wav';
      await _recorder.start(const RecordConfig(), path: path);
      
      // Simulate recording for 3 seconds
      await Future.delayed(const Duration(seconds: 3));
      
      final pathData = await _recorder.stop();
      // TODO: Implement actual speech to text
      return 'Hello, this is a test recording';
    }
    return '';
  }
  
  Future<void> playText(String text, String language) async {
    final audioData = await ApiService.textToSpeech(text, language);
    // TODO: Play audio data
  }
  
  void dispose() {
    _recorder.dispose();
    _player.dispose();
  }
}
