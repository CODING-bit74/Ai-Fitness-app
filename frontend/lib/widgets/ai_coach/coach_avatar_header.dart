import 'package:flutter/material.dart';
import 'dart:math' as math;

class CoachAvatarHeader extends StatefulWidget {
  final String statusText;
  final bool isListening;
  final Map<String, dynamic>? userData;
  final int aiCredits;

  const CoachAvatarHeader({
    super.key,
    required this.statusText,
    this.isListening = false,
    this.userData,
    this.aiCredits = 0,
  });

  @override
  State<CoachAvatarHeader> createState() => _CoachAvatarHeaderState();
}

class _CoachAvatarHeaderState extends State<CoachAvatarHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15), // Slow tech rotation
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Increase rotation speed slightly when listening
    if (widget.isListening) {
      _rotationController.duration = const Duration(seconds: 4);
    } else {
      _rotationController.duration = const Duration(seconds: 15);
    }

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer rotating tech rings
            AnimatedBuilder(
              animation: _rotationController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _rotationController.value * 2 * math.pi,
                  child: CustomPaint(
                    size: const Size(240, 240),
                    painter: _TechRingPainter(
                      color:
                          (widget.userData?['active_coach']?['id'] ==
                                          'daksha' ||
                                      widget.userData?['active_coach']?['id'] ==
                                          'shanti' ||
                                      widget.userData?['active_coach']?['id'] ==
                                          'vikram'
                                  ? (widget.userData?['active_coach']?['id'] ==
                                            'daksha'
                                        ? const Color(0xFF00F2FF)
                                        : (widget.userData?['active_coach']?['id'] ==
                                                  'shanti'
                                              ? Colors.purple
                                              : Colors.red))
                                  : const Color(0xFF00F2FF))
                              .withOpacity(widget.isListening ? 0.6 : 0.2),
                      isDashed: true,
                      strokeWidth: 2,
                    ),
                  ),
                );
              },
            ),
            AnimatedBuilder(
              animation: _rotationController,
              builder: (context, child) {
                return Transform.rotate(
                  angle:
                      -_rotationController.value *
                      2 *
                      math.pi, // Reverse rotation
                  child: CustomPaint(
                    size: const Size(200, 200),
                    painter: _TechRingPainter(
                      color:
                          (widget.userData?['active_coach']?['id'] == 'daksha'
                                  ? Colors.white
                                  : (widget.userData?['active_coach']?['id'] ==
                                            'shanti'
                                        ? Colors.tealAccent
                                        : (widget.userData?['active_coach']?['id'] ==
                                                  'vikram'
                                              ? Colors.yellow
                                              : const Color(0xFFFF8C00))))
                              .withOpacity(0.3),
                      isDashed: false,
                      strokeWidth: 1.5,
                      hasArcs: true,
                    ),
                  ),
                );
              },
            ),

            // Avatar Container
            Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      (widget.userData?['active_coach']?['id'] == 'daksha' ||
                                  widget.userData?['active_coach']?['id'] ==
                                      'shanti' ||
                                  widget.userData?['active_coach']?['id'] ==
                                      'vikram'
                              ? (widget.userData?['active_coach']?['id'] ==
                                        'daksha'
                                    ? const Color(0xFF00F2FF)
                                    : (widget.userData?['active_coach']?['id'] ==
                                              'shanti'
                                          ? Colors.purple
                                          : Colors.red))
                              : const Color(0xFF00F2FF))
                          .withOpacity(widget.isListening ? 0.8 : 0.4),
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        (widget.userData?['active_coach']?['id'] == 'daksha' ||
                                    widget.userData?['active_coach']?['id'] ==
                                        'shanti' ||
                                    widget.userData?['active_coach']?['id'] ==
                                        'vikram'
                                ? (widget.userData?['active_coach']?['id'] ==
                                          'daksha'
                                      ? const Color(0xFF00F2FF)
                                      : (widget.userData?['active_coach']?['id'] ==
                                                'shanti'
                                            ? Colors.purple
                                            : Colors.red))
                                : const Color(0xFF00F2FF))
                            .withOpacity(widget.isListening ? 0.4 : 0.1),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ClipOval(
                child: Container(
                  color: const Color(0xFF1A1A1A),
                  child: Image.asset(
                    widget.userData?['active_coach']?['id'] == 'daksha'
                        ? 'assets/images/ai_agent.png'
                        : (widget.userData?['active_coach']?['id'] == 'shanti'
                              ? 'assets/images/coach_aura.png'
                              : (widget.userData?['active_coach']?['id'] ==
                                        'vikram'
                                    ? 'assets/images/coach_titan.png'
                                    : 'assets/images/coach_jax.png')),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // Live Indicator Element
            Positioned(
              bottom: 15,
              right: 15,
              child: _LiveIndicator(isListening: widget.isListening),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          (widget.userData?['active_coach']?['name'] ?? 'AI AGENT')
              .toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'UNIT: ${(widget.userData?['active_coach']?['id'] ?? 'AURA').toUpperCase()} // ${(widget.userData?['active_coach']?['role'] ?? 'FITNESS PROTOCOL').toUpperCase()}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color:
                (widget.userData?['active_coach']?['id'] == 'daksha' ||
                    widget.userData?['active_coach']?['id'] == 'shanti' ||
                    widget.userData?['active_coach']?['id'] == 'vikram'
                ? (widget.userData?['active_coach']?['id'] == 'daksha'
                      ? const Color(0xFF00F2FF)
                      : (widget.userData?['active_coach']?['id'] == 'shanti'
                            ? Colors.purpleAccent
                            : Colors.redAccent))
                : const Color(0xFF00F2FF)),
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bolt, color: const Color(0xFFFF8C00), size: 14),
            const SizedBox(width: 4),
            Text(
              '${widget.aiCredits} CREDITS AVAIL',
              style: const TextStyle(
                color: Color(0xFFFF8C00),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color:
                (widget.userData?['active_coach']?['id'] == 'daksha' ||
                            widget.userData?['active_coach']?['id'] ==
                                'shanti' ||
                            widget.userData?['active_coach']?['id'] == 'vikram'
                        ? (widget.userData?['active_coach']?['id'] == 'daksha'
                              ? const Color(0xFF00F2FF)
                              : (widget.userData?['active_coach']?['id'] ==
                                        'shanti'
                                    ? Colors.purple
                                    : Colors.red))
                        : const Color(0xFF00F2FF))
                    .withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color:
                  (widget.userData?['active_coach']?['id'] == 'daksha' ||
                              widget.userData?['active_coach']?['id'] ==
                                  'shanti' ||
                              widget.userData?['active_coach']?['id'] ==
                                  'vikram'
                          ? (widget.userData?['active_coach']?['id'] == 'daksha'
                                ? const Color(0xFF00F2FF)
                                : (widget.userData?['active_coach']?['id'] ==
                                          'shanti'
                                      ? Colors.purple
                                      : Colors.red))
                          : const Color(0xFF00F2FF))
                      .withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.isListening ? Icons.mic : Icons.radar,
                color:
                    (widget.userData?['active_coach']?['id'] == 'daksha' ||
                        widget.userData?['active_coach']?['id'] == 'shanti' ||
                        widget.userData?['active_coach']?['id'] == 'vikram'
                    ? (widget.userData?['active_coach']?['id'] == 'daksha'
                          ? const Color(0xFF00F2FF)
                          : (widget.userData?['active_coach']?['id'] == 'shanti'
                                ? Colors.purple
                                : Colors.red))
                    : const Color(0xFF00F2FF)),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                widget.statusText.toUpperCase(),
                style: TextStyle(
                  color:
                      (widget.userData?['active_coach']?['id'] == 'daksha' ||
                          widget.userData?['active_coach']?['id'] == 'shanti' ||
                          widget.userData?['active_coach']?['id'] == 'vikram'
                      ? (widget.userData?['active_coach']?['id'] == 'daksha'
                            ? const Color(0xFF00F2FF)
                            : (widget.userData?['active_coach']?['id'] ==
                                      'shanti'
                                  ? Colors.purple
                                  : Colors.red))
                      : const Color(0xFF00F2FF)),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TechRingPainter extends CustomPainter {
  final Color color;
  final bool isDashed;
  final bool hasArcs;
  final double strokeWidth;

  _TechRingPainter({
    required this.color,
    this.isDashed = false,
    this.hasArcs = false,
    this.strokeWidth = 2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    if (isDashed) {
      // Draw segmented dashed ring
      const dashCount = 36;
      final sweepAngle = (2 * math.pi) / dashCount;
      for (int i = 0; i < dashCount; i++) {
        if (i % 3 != 0) {
          // Leave gaps
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: radius),
            i * sweepAngle,
            sweepAngle * 0.5,
            false,
            paint,
          );
        }
      }
    } else if (hasArcs) {
      // Draw futuristic orbital arcs
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        0,
        math.pi / 2.5,
        false,
        paint,
      );
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        math.pi,
        math.pi / 2.5,
        false,
        paint,
      );
    } else {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _LiveIndicator extends StatefulWidget {
  final bool isListening;

  const _LiveIndicator({required this.isListening});

  @override
  State<_LiveIndicator> createState() => _LiveIndicatorState();
}

class _LiveIndicatorState extends State<_LiveIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.isListening
        ? Colors.redAccent
        : const Color(0xFF00F2FF);

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: baseColor,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF0D0D0D), width: 3),
            boxShadow: [
              BoxShadow(
                color: baseColor.withOpacity(
                  0.4 * _pulseController.value + 0.2,
                ),
                blurRadius: 10 * _pulseController.value + 5,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}
