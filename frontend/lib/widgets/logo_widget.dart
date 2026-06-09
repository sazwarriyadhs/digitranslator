import 'package:flutter/material.dart';

class LogoWidget extends StatelessWidget {
  final double size;
  final bool showText;
  
  const LogoWidget({
    super.key,
    this.size = 80,
    this.showText = true,
  });
  
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: size,
          height: size,
          errorBuilder: (context, error, stackTrace) {
            // Fallback jika logo tidak ditemukan
            return Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.translate,
                size: size * 0.6,
                color: Colors.blue.shade700,
              ),
            );
          },
        ),
        if (showText) ...[
          const SizedBox(height: 8),
          const Text(
            'MyDigiTranslator',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const Text(
            'Voice to Voice AI Translator',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ],
    );
  }
}