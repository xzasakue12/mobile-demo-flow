import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/theme/app_theme.dart';

/// A check mark that draws itself inside an emerald circle.
class AnimatedCheckBadge extends StatefulWidget {
  const AnimatedCheckBadge({
    this.size = 28,
    this.animate = true,
    this.delay = const Duration(milliseconds: 260),
    super.key,
  });

  final double size;
  final bool animate;
  final Duration delay;

  @override
  State<AnimatedCheckBadge> createState() => _AnimatedCheckBadgeState();
}

class _AnimatedCheckBadgeState extends State<AnimatedCheckBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pop;
  late final Animation<double> _draw;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    const body = Duration(milliseconds: 620);
    final total = widget.delay + body;
    final start = widget.delay.inMicroseconds / total.inMicroseconds;
    _controller = AnimationController(vsync: this, duration: total);
    _pop = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        start,
        start + (1 - start) * 0.55,
        curve: Curves.easeOutBack,
      ),
    );
    _draw = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        start + (1 - start) * 0.35,
        1,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.animate || Motion.reduced(context)) {
      _controller.value = 1;
    } else {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Transform.scale(
          scale: _pop.value,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: AppTheme.emerald,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.surface, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.emerald.withValues(alpha: 0.45),
                  blurRadius: 12,
                ),
              ],
            ),
            child: CustomPaint(painter: _CheckPainter(_draw.value)),
          ),
        );
      },
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.36);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF052E20);
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) => old.progress != progress;
}

/// One short confetti burst (about 1.6 s), then nothing. Purely decorative,
/// ignores pointers, and renders nothing under reduced motion.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({this.origin = const Alignment(0, -0.62), super.key});

  final Alignment origin;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  late final List<_Particle> _particles = _makeParticles();
  bool _started = false;

  static const _colors = [
    AppTheme.emerald,
    AppTheme.gold,
    Color(0xFF6EE7B7),
    Color(0xFF60A5FA),
    Color(0xFFF8FAFC),
  ];

  List<_Particle> _makeParticles() {
    final rnd = math.Random(42);
    return List.generate(42, (i) {
      final angle = -math.pi / 2 + (rnd.nextDouble() - 0.5) * math.pi * 1.1;
      final speed = 220 + rnd.nextDouble() * 260;
      return _Particle(
        velocity: Offset(math.cos(angle), math.sin(angle)) * speed,
        color: _colors[i % _colors.length],
        size: Size(5 + rnd.nextDouble() * 5, 3 + rnd.nextDouble() * 3),
        spin: (rnd.nextDouble() - 0.5) * 14,
        round: i % 4 == 0,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!Motion.reduced(context)) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (!_controller.isAnimating) return const SizedBox.expand();
          return CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(
              particles: _particles,
              t: _controller.value,
              origin: widget.origin,
            ),
          );
        },
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.velocity,
    required this.color,
    required this.size,
    required this.spin,
    required this.round,
  });

  final Offset velocity;
  final Color color;
  final Size size;
  final double spin;
  final bool round;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.particles,
    required this.t,
    required this.origin,
  });

  final List<_Particle> particles;
  final double t;
  final Alignment origin;

  @override
  void paint(Canvas canvas, Size size) {
    final start = origin.alongSize(size);
    final seconds = t * 1.7;
    const gravity = 620.0;
    final fade = t < 0.65
        ? 1.0
        : (1 - (t - 0.65) / 0.35).clamp(0.0, 1.0).toDouble();
    final paint = Paint();
    for (final p in particles) {
      // Light air drag so pieces drift instead of flying off screen.
      final double drag = 1 - math.min(seconds * 0.45, 0.6);
      final pos =
          start +
          p.velocity * seconds * drag +
          Offset(0, 0.5 * gravity * seconds * seconds);
      paint.color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * seconds);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size.height, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size.width,
              height: p.size.height,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}
