import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Overlay de confetes para celebrações
class ConfettiOverlay extends StatefulWidget {
  final bool isPlaying;
  final Widget child;

  const ConfettiOverlay({
    super.key,
    required this.isPlaying,
    required this.child,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Confetti> _confettis = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    if (widget.isPlaying) {
      _startConfetti();
    }
  }

  @override
  void didUpdateWidget(ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _startConfetti();
    }
  }

  void _startConfetti() {
    _confettis.clear();
    for (int i = 0; i < 50; i++) {
      _confettis.add(Confetti(
        x: _random.nextDouble(),
        y: -_random.nextDouble() * 0.5,
        rotation: _random.nextDouble() * 360,
        color: _getRandomColor(),
        size: _random.nextDouble() * 10 + 5,
        speed: _random.nextDouble() * 0.5 + 0.5,
      ));
    }
    _controller.forward(from: 0);
  }

  Color _getRandomColor() {
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      AppColors.warning,
      AppColors.success,
    ];
    return colors[_random.nextInt(colors.length)];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.isPlaying)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: ConfettiPainter(
                  confettis: _confettis,
                  progress: _controller.value,
                ),
              );
            },
          ),
      ],
    );
  }
}

class Confetti {
  final double x;
  final double y;
  final double rotation;
  final Color color;
  final double size;
  final double speed;

  Confetti({
    required this.x,
    required this.y,
    required this.rotation,
    required this.color,
    required this.size,
    required this.speed,
  });
}

class ConfettiPainter extends CustomPainter {
  final List<Confetti> confettis;
  final double progress;

  ConfettiPainter({
    required this.confettis,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final confetti in confettis) {
      final paint = Paint()
        ..color = confetti.color.withValues(alpha: 1 - progress)
        ..style = PaintingStyle.fill;

      final x = confetti.x * size.width;
      final y = (confetti.y + progress * confetti.speed * 1.5) * size.height;
      
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate((confetti.rotation + progress * 360) * 3.14159 / 180);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: confetti.size,
          height: confetti.size * 0.6,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) => true;
}




