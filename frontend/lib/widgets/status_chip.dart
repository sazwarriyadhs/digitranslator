import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final bool isConnected;
  final String? customText;

  const StatusChip({
    super.key,
    required this.isConnected,
    this.customText,
  });

  @override
  Widget build(BuildContext context) {
    final color = isConnected ? Colors.green : Colors.grey;
    final text = customText ?? (isConnected ? 'Live AI Connected' : 'AI Offline');
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.5),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
