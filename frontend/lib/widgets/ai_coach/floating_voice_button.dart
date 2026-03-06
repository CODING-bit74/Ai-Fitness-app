import 'package:flutter/material.dart';

class FloatingVoiceButton extends StatefulWidget {
  final bool isListening;
  final VoidCallback onTap;

  const FloatingVoiceButton({
    super.key,
    required this.isListening,
    required this.onTap,
  });

  @override
  State<FloatingVoiceButton> createState() => _FloatingVoiceButtonState();
}

class _FloatingVoiceButtonState extends State<FloatingVoiceButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          double pulse = widget.isListening ? _pulseController.value : 0;
          return Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00F2FF),
              boxShadow: [
                BoxShadow(
                  color: const Color(
                    0xFF00F2FF,
                  ).withValues(alpha: 0.4 + (pulse * 0.4)),
                  blurRadius: 20 + (pulse * 20),
                  spreadRadius: 2 + (pulse * 5),
                ),
              ],
            ),
            child: Icon(
              widget.isListening ? Icons.stop : Icons.mic,
              color: Colors.black,
              size: 32,
            ),
          );
        },
      ),
    );
  }
}
