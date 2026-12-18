import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/wallet_account.dart';

/// Hero balance card.
///
/// * Balance counts up to the real value (ends on the exact amount).
/// * With a mouse, the card tilts in 3D toward the pointer and a soft light
///   sheen follows it. Touch devices and reduced-motion users get a flat card.
class WalletBalanceCard extends StatefulWidget {
  const WalletBalanceCard({
    required this.account,
    required this.hideBalance,
    required this.totalTopUp,
    required this.totalSpent,
    required this.onToggleVisibility,
    super.key,
  });

  final WalletAccount account;
  final bool hideBalance;
  final double totalTopUp;
  final double totalSpent;
  final VoidCallback onToggleVisibility;

  @override
  State<WalletBalanceCard> createState() => _WalletBalanceCardState();
}

class _WalletBalanceCardState extends State<WalletBalanceCard> {
  /// Pointer position inside the card, -1..1 on both axes.
  Offset _pointer = Offset.zero;
  bool _hovering = false;

  void _onHover(PointerHoverEvent event, Size size) {
    if (size.isEmpty) return;
    final dx = (event.localPosition.dx / size.width) * 2 - 1;
    final dy = (event.localPosition.dy / size.height) * 2 - 1;
    setState(() {
      _hovering = true;
      _pointer = Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0));
    });
  }

  void _onExit(PointerExitEvent _) {
    setState(() {
      _hovering = false;
      _pointer = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    final card = _CardFace(
      account: widget.account,
      hideBalance: widget.hideBalance,
      totalTopUp: widget.totalTopUp,
      totalSpent: widget.totalSpent,
      onToggleVisibility: widget.onToggleVisibility,
      animateNumbers: !reduced,
    );
    if (reduced) return card;

    return MouseRegion(
      onHover: (e) => _onHover(e, context.size ?? Size.zero),
      onExit: _onExit,
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: _pointer),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, p, child) {
          const maxTilt = 0.11; // radians, about 6 degrees
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0011)
            ..rotateX(-p.dy * maxTilt)
            ..rotateY(p.dx * maxTilt);
          return Transform(
            alignment: Alignment.center,
            transform: transform,
            child: Stack(
              children: [
                child!,
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _hovering ? 1 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: RadialGradient(
                            center: Alignment(p.dx, p.dy),
                            radius: 0.9,
                            colors: [
                              Colors.white.withValues(alpha: 0.16),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        child: card,
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.account,
    required this.hideBalance,
    required this.totalTopUp,
    required this.totalSpent,
    required this.onToggleVisibility,
    required this.animateNumbers,
  });

  final WalletAccount account;
  final bool hideBalance;
  final double totalTopUp;
  final double totalSpent;
  final VoidCallback onToggleVisibility;
  final bool animateNumbers;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E7A56), Color(0xFF084C37), Color(0xFF102521)],
        ),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.emerald.withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _CardPattern())),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppTheme.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: AppTheme.gold,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            account.tier,
                            style: const TextStyle(
                              color: AppTheme.gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.24),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${account.rewardPoints} pts',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'Available Balance',
                  style: TextStyle(
                    color: Color(0xFFD1FAE5),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: Duration(
                          milliseconds: animateNumbers ? 220 : 0,
                        ),
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.centerLeft,
                          children: [...previous, if (current != null) current],
                        ),
                        child: hideBalance
                            ? const Text(
                                '฿ ••••••••',
                                key: ValueKey('hidden'),
                                style: _balanceStyle,
                              )
                            : _CountUpAmount(
                                key: const ValueKey('shown'),
                                value: account.balance,
                                animate: animateNumbers,
                                style: _balanceStyle,
                              ),
                      ),
                    ),
                    IconButton(
                      onPressed: onToggleVisibility,
                      tooltip: hideBalance ? 'Show balance' : 'Hide balance',
                      icon: Icon(
                        hideBalance
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: const Color(0xFFD1FAE5),
                        size: 21,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Wallet ID: ${account.walletId}  •  ${account.phoneNumber}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MiniSummary(
                          label: 'Money In',
                          value: hideBalance
                              ? '••••'
                              : CurrencyFormatter.formatThb(totalTopUp),
                          color: const Color(0xFF6EE7B7),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 26,
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _MiniSummary(
                          label: 'Money Out',
                          value: hideBalance
                              ? '••••'
                              : CurrencyFormatter.formatThb(totalSpent),
                          color: AppTheme.gold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _balanceStyle = TextStyle(
    color: Colors.white,
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    fontFeatures: AppTheme.tabularFigures,
  );
}

/// Counts from the previous value (0 on first show) to [value].
/// `Tween.transform(1.0)` returns `end`, so the last frame is exact.
class _CountUpAmount extends StatelessWidget {
  const _CountUpAmount({
    required this.value,
    required this.animate,
    required this.style,
    super.key,
  });

  final double value;
  final bool animate;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    if (!animate) {
      return Text(CurrencyFormatter.formatThb(value), style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) =>
          Text(CurrencyFormatter.formatThb(v), style: style),
    );
  }
}

/// Subtle card artwork: two soft rings and a contactless mark.
class _CardPattern extends CustomPainter {
  const _CardPattern();

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.07);
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.02),
      size.height * 0.62,
      ring,
    );
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.02),
      size.height * 0.42,
      ring,
    );

    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppTheme.gold.withValues(alpha: 0.14),
              AppTheme.gold.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.1, size.height * 1.05),
              radius: size.height * 0.7,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 1.05),
      size.height * 0.7,
      glow,
    );

    // Contactless waves next to the tier chip row.
    final wave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6
      ..color = Colors.white.withValues(alpha: 0.22);
    final c = Offset(size.width * 0.62, 32);
    for (var i = 0; i < 3; i++) {
      final r = 5.0 + i * 4.5;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 4,
        math.pi / 2,
        false,
        wave,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CardPattern oldDelegate) => false;
}

class _MiniSummary extends StatelessWidget {
  const _MiniSummary({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 10.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}
