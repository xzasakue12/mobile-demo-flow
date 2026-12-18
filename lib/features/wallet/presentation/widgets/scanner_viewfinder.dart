import 'package:flutter/material.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/theme/app_theme.dart';

/// Mock camera viewfinder: corner brackets, a faint QR glyph and a scan line
/// sweeping up and down. The line stops (centred) under reduced motion.
class ScannerViewfinder extends StatefulWidget {
  const ScannerViewfinder({this.size = 132, super.key});

  final double size;

  @override
  State<ScannerViewfinder> createState() => _ScannerViewfinderState();
}

class _ScannerViewfinderState extends State<ScannerViewfinder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.gold.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.qr_code_2_rounded,
                size: s * 0.56,
                color: AppTheme.gold.withValues(alpha: 0.32),
              ),
            ),
          ),
          const Positioned.fill(child: CustomPaint(painter: _BracketPainter())),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = Curves.easeInOutSine.transform(_controller.value);
              return Positioned(
                left: 14,
                right: 14,
                top: 14 + (s - 30) * t,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.gold.withValues(alpha: 0),
                        AppTheme.gold,
                        AppTheme.gold.withValues(alpha: 0),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gold.withValues(alpha: 0.6),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  const _BracketPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppTheme.gold;
    const len = 22.0;
    const r = 10.0;
    final w = size.width;
    final h = size.height;
    void corner(Offset o, double sx, double sy) {
      final path = Path()
        ..moveTo(o.dx, o.dy + sy * len)
        ..lineTo(o.dx, o.dy + sy * r)
        ..quadraticBezierTo(o.dx, o.dy, o.dx + sx * r, o.dy)
        ..lineTo(o.dx + sx * len, o.dy);
      canvas.drawPath(path, paint);
    }

    corner(const Offset(1.5, 1.5), 1, 1);
    corner(Offset(w - 1.5, 1.5), -1, 1);
    corner(Offset(1.5, h - 1.5), 1, -1);
    corner(Offset(w - 1.5, h - 1.5), -1, -1);
  }

  @override
  bool shouldRepaint(covariant _BracketPainter oldDelegate) => false;
}
