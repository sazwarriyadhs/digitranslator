import 'package:flutter/material.dart';

class AIVoiceButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isListening;
  final VoidCallback? onLongPressStart;
  final VoidCallback? onLongPressEnd;

  const AIVoiceButton({
    super.key,
    required this.onPressed,
    this.isListening = false,
    this.onLongPressStart,
    this.onLongPressEnd,
  });

  @override
  State<AIVoiceButton> createState() => _AIVoiceButtonState();
}

class _AIVoiceButtonState extends State<AIVoiceButton> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isListening ? _pulseAnimation.value : 1.0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: widget.isListening
                    ? [Colors.blue.shade700, Colors.purple.shade700]
                    : [Colors.blue.shade600, Colors.blue.shade800],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: widget.isListening
                      ? Colors.blue.shade300.withOpacity(0.6)
                      : Colors.blue.shade200.withOpacity(0.3),
                  blurRadius: widget.isListening ? 20 : 10,
                  spreadRadius: widget.isListening ? 5 : 0,
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: widget.onPressed,
              onLongPress: widget.onLongPressStart,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              icon: widget.isListening
                  ? const Icon(Icons.graphic_eq, color: Colors.white)
                  : const Icon(Icons.mic, color: Colors.white),
              label: Text(
                widget.isListening ? 'Listening...' : 'Hold to Speak',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
