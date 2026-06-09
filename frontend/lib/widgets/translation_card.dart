import 'package:flutter/material.dart';

class TranslationCard extends StatelessWidget {
  final String originalText;
  final String translatedText;
  final bool isStreaming;
  final bool isThinking;

  const TranslationCard({
    super.key,
    required this.originalText,
    required this.translatedText,
    this.isStreaming = false,
    this.isThinking = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Original Text Section
          Row(
            children: [
              Icon(Icons.text_fields, size: 16, color: Colors.grey.shade500),
              const SizedBox(width: 8),
              Text(
                'Original',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              originalText.isEmpty ? 'Start typing or speak...' : originalText,
              style: TextStyle(
                fontSize: 16,
                color: originalText.isEmpty ? Colors.grey.shade400 : Colors.black87,
                fontStyle: originalText.isEmpty ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Translated Text Section
          Row(
            children: [
              if (isThinking)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(Icons.translate, size: 16, color: Colors.blue.shade600),
              const SizedBox(width: 8),
              Text(
                'Translation',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isThinking ? Colors.blue.shade600 : Colors.grey.shade600,
                ),
              ),
              if (isThinking) ...[
                const SizedBox(width: 8),
                Text(
                  'AI is thinking...',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.blue.shade600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey(translatedText),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isThinking 
                      ? [Colors.blue.shade50, Colors.purple.shade50]
                      : [Colors.grey.shade50, Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: isStreaming && translatedText.isNotEmpty
                  ? _StreamingText(text: translatedText)
                  : Text(
                      translatedText.isEmpty 
                          ? 'Translation will appear here...' 
                          : translatedText,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: translatedText.isEmpty ? Colors.grey.shade400 : Colors.blue.shade700,
                        fontStyle: translatedText.isEmpty ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreamingText extends StatefulWidget {
  final String text;
  const _StreamingText({required this.text});

  @override
  State<_StreamingText> createState() => _StreamingTextState();
}

class _StreamingTextState extends State<_StreamingText> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _displayLength = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 30),
    )..addListener(() {
      if (_displayLength < widget.text.length) {
        setState(() {
          _displayLength++;
        });
      } else {
        _controller.stop();
      }
    });
    _controller.forward();
  }

  @override
  void didUpdateWidget(_StreamingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _displayLength = 0;
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayText = widget.text.substring(0, _displayLength.clamp(0, widget.text.length));
    return Text(
      displayText,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Colors.blue,
      ),
    );
  }
}
