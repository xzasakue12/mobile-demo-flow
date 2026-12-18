import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../inspector/bloc_inspector.dart';

/// Renders the app full-screen on phones. On desktop web it frames the app
/// in a device mock-up, tints the backdrop per route, and shows the project
/// intro plus a live Bloc inspector next to it.
///
/// * < 760 px: app only (real phone / narrow window)
/// * 760-1020: framed phone
/// * 1020-1280: framed phone + one side column (intro, inspector)
/// * >= 1280: intro | framed phone | inspector
class MobileShowcaseShell extends StatelessWidget {
  const MobileShowcaseShell({
    required this.child,
    this.location = '/',
    super.key,
  });

  final Widget child;
  final String location;

  static Color accentFor(String location) {
    if (location.startsWith('/transfer')) return const Color(0xFF60A5FA);
    if (location.startsWith('/qr')) return AppTheme.gold;
    if (location.startsWith('/bills')) return const Color(0xFFFB923C);
    if (location.startsWith('/history')) return const Color(0xFFA78BFA);
    return AppTheme.emerald;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < 760) return child;

        final threeColumns = width >= 1280;
        final oneSideColumn = !threeColumns && width >= 1020;
        final accent = accentFor(location);
        final phoneHeight = (constraints.maxHeight - 48)
            .clamp(660.0, 860.0)
            .toDouble();

        final phone = _DeviceFrame(height: phoneHeight, child: child);

        final Widget content;
        if (threeColumns) {
          content = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 340, child: _IntroPanel()),
              const SizedBox(width: 40),
              phone,
              const SizedBox(width: 40),
              SizedBox(width: 360, child: _InspectorPanel(accent: accent)),
            ],
          );
        } else if (oneSideColumn) {
          content = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              phone,
              const SizedBox(width: 36),
              SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _IntroPanel(compact: true),
                    const SizedBox(height: 16),
                    _InspectorPanel(accent: accent),
                  ],
                ),
              ),
            ],
          );
        } else {
          content = phone;
        }

        return AnimatedContainer(
          duration: Motion.of(context, const Duration(milliseconds: 700)),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.25),
              radius: 1.05,
              colors: [
                Color.alphaBlend(
                  accent.withValues(alpha: 0.16),
                  AppTheme.canvas,
                ),
                AppTheme.canvas,
              ],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _DotGridPainter()),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 24,
                  ),
                  child: content,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Device mock-up: bezel, side buttons, status bar, camera pill and a soft
/// glass glare. The app sees a 390 px wide screen with a top inset.
class _DeviceFrame extends StatelessWidget {
  const _DeviceFrame({required this.height, required this.child});

  final double height;
  final Widget child;

  static const double _bezel = 10;
  static const double _width = 390 + _bezel * 2;
  static const double _statusBar = 38;

  @override
  Widget build(BuildContext context) {
    final screenHeight = height - _bezel * 2;
    final media = MediaQuery.of(context);
    return SizedBox(
      width: _width + 8,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Side buttons (drawn behind the body so they peek out).
          const Positioned(left: 1, top: 150, child: _SideButton(height: 34)),
          const Positioned(left: 1, top: 200, child: _SideButton(height: 58)),
          const Positioned(left: 1, top: 270, child: _SideButton(height: 58)),
          const Positioned(right: 1, top: 210, child: _SideButton(height: 88)),
          Positioned(
            left: 4,
            top: 0,
            child: Container(
              width: _width,
              height: height,
              padding: const EdgeInsets.all(_bezel),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(52),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF3A404C),
                    Color(0xFF1B1F26),
                    Color(0xFF2B303A),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 60,
                    offset: const Offset(0, 28),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(43),
                ),
                padding: const EdgeInsets.all(2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(41),
                  child: Stack(
                    children: [
                      MediaQuery(
                        data: media.copyWith(
                          size: Size(386, screenHeight - 4),
                          padding: const EdgeInsets.only(
                            top: _statusBar,
                            bottom: 16,
                          ),
                          viewPadding: const EdgeInsets.only(
                            top: _statusBar,
                            bottom: 16,
                          ),
                        ),
                        child: ColoredBox(color: AppTheme.canvas, child: child),
                      ),
                      const Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: _statusBar,
                        child: IgnorePointer(
                          child: Material(
                            type: MaterialType.transparency,
                            child: _StatusBar(),
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 0,
                        right: 0,
                        bottom: 7,
                        child: IgnorePointer(child: _HomeIndicator()),
                      ),
                      const Positioned.fill(
                        child: IgnorePointer(child: _Glare()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF2B303A),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppTheme.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      fontFeatures: AppTheme.tabularFigures,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          const Text('9:41', style: style),
          const Spacer(),
          // Camera "island".
          Container(
            width: 104,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.signal_cellular_alt_rounded,
            size: 16,
            color: AppTheme.textPrimary,
          ),
          const SizedBox(width: 4),
          const Icon(Icons.wifi_rounded, size: 16, color: AppTheme.textPrimary),
          const SizedBox(width: 5),
          const _Battery(),
        ],
      ),
    );
  }
}

class _Battery extends StatelessWidget {
  const _Battery();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 23,
          height: 12,
          padding: const EdgeInsets.all(1.6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3.5),
            border: Border.all(
              color: AppTheme.textPrimary.withValues(alpha: 0.5),
            ),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.8,
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.textPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        Container(
          width: 2,
          height: 4,
          margin: const EdgeInsets.only(left: 1),
          decoration: BoxDecoration(
            color: AppTheme.textPrimary.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ],
    );
  }
}

class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 128,
        height: 5,
        decoration: BoxDecoration(
          color: AppTheme.textPrimary.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

class _Glare extends StatelessWidget {
  const _Glare();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: const Alignment(0.2, 0.1),
          colors: [
            Colors.white.withValues(alpha: 0.045),
            Colors.white.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.035);
    const gap = 28.0;
    for (var y = gap / 2; y < size.height; y += gap) {
      for (var x = gap / 2; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Side panels
// ---------------------------------------------------------------------------

class _PanelCard extends StatelessWidget {
  const _PanelCard({required this.child, this.padding = 24});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: AppTheme.surface.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.border),
        ),
        child: child,
      ),
    );
  }
}

class _IntroPanel extends StatelessWidget {
  const _IntroPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      offset: const Offset(-16, 0),
      child: _PanelCard(
        padding: compact ? 20 : 26,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppTheme.gold,
                  size: 20,
                ),
                SizedBox(width: 10),
                Text(
                  'INTERACTIVE FLUTTER DEMO',
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 10 : 14),
            ShaderMask(
              shaderCallback: (rect) => const LinearGradient(
                colors: [AppTheme.textPrimary, Color(0xFF6EE7B7)],
              ).createShader(rect),
              child: Text(
                'PayFlow E-Wallet',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 24 : 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'A 100% mock-data Flutter showcase by Natthasit Chaisaeng demonstrating clean fintech state management, QR flows, digital slips, and automated Bloc testing.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13.5,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 18),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _TechBadge('Flutter 3'),
                _TechBadge('HydratedBloc'),
                _TechBadge('GoRouter'),
                _TechBadge('GetIt DI'),
                _TechBadge('qr_flutter'),
                _TechBadge('bloc_test + mocktail'),
              ],
            ),
            if (!compact) ...[
              const SizedBox(height: 20),
              const Divider(color: AppTheme.border),
              const SizedBox(height: 14),
              const Text(
                'Try these flows:',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              const _TipRow('Top-Up, Transfer, QR Pay, or Pay a Merchant Bill'),
              const _TipRow('Tap any transaction to inspect its Digital Slip'),
              const _TipRow(
                'Transfer more than your balance to see validation',
              ),
              const _TipRow(
                'Refresh the page: HydratedBloc restores your wallet',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InspectorPanel extends StatelessWidget {
  const _InspectorPanel({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      index: 2,
      offset: const Offset(16, 0),
      child: _PanelCard(
        padding: 20,
        child: ValueListenableBuilder<List<InspectorEntry>>(
          valueListenable: BlocInspector.instance.entries,
          builder: (context, entries, _) {
            final latest = entries.isEmpty ? null : entries.first;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _LiveDot(color: accent),
                    const SizedBox(width: 8),
                    const Text(
                      'LIVE BLOC INSPECTOR',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      entries.length == 1
                          ? '1 event'
                          : '${entries.length} events',
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Every tap in the phone is a WalletBloc event. Watch it flow through the layers.',
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                _Pipeline(latest: latest, accent: accent),
                const SizedBox(height: 14),
                const Divider(color: AppTheme.border, height: 1),
                const SizedBox(height: 10),
                if (entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'Interact with the phone to stream events here.',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                    ),
                  )
                else
                  for (var i = 0; i < entries.length; i++)
                    FadeSlideIn(
                      key: ValueKey(entries[i].id),
                      offset: const Offset(0, -8),
                      child: _EventRow(entry: entries[i], highlight: i == 0),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LiveDot extends StatelessWidget {
  const _LiveDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Motion.of(context, const Duration(milliseconds: 400)),
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 8),
        ],
      ),
    );
  }
}

/// UI -> WalletBloc -> Repository (mock) -> HydratedStorage.
/// The nodes the latest event touched light up briefly.
class _Pipeline extends StatelessWidget {
  const _Pipeline({required this.latest, required this.accent});

  final InspectorEntry? latest;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final e = latest;
    final nodes = <(String, IconData, bool)>[
      ('UI', Icons.touch_app_rounded, e != null),
      ('WalletBloc', Icons.hub_rounded, e != null),
      ('Repository', Icons.dns_rounded, e?.usesRepository ?? false),
      ('Hydrated', Icons.save_rounded, e?.result != null),
    ];
    return Row(
      children: [
        for (var i = 0; i < nodes.length; i++) ...[
          Expanded(
            child: _PipelineNode(
              // New key per event restarts the glow.
              key: ValueKey('${e?.id}-$i-${nodes[i].$3}'),
              label: nodes[i].$1,
              icon: nodes[i].$2,
              active: nodes[i].$3,
              accent: accent,
              delay: i,
            ),
          ),
          if (i < nodes.length - 1)
            Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: AppTheme.textMuted.withValues(alpha: 0.6),
            ),
        ],
      ],
    );
  }
}

class _PipelineNode extends StatelessWidget {
  const _PipelineNode({
    required this.label,
    required this.icon,
    required this.active,
    required this.accent,
    required this.delay,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool active;
  final Color accent;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduced
          ? Duration.zero
          : Duration(milliseconds: 900 + delay * 120),
      builder: (context, t, _) {
        // Glow rises in this node's slot, then settles to a soft resting tint.
        final start = delay * 0.12;
        final local = ((t - start) / 0.45).clamp(0.0, 1.0).toDouble();
        final pulse = active ? (local < 0.5 ? local * 2 : 2 - local * 2) : 0.0;
        final rest = active ? 0.35 : 0.0;
        final glow = reduced ? rest : math.max(pulse, rest * local);
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: Color.lerp(
              AppTheme.surfaceElevated,
              accent.withValues(alpha: 0.22),
              glow,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Color.lerp(AppTheme.border, accent, glow)!,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 16,
                color: Color.lerp(AppTheme.textMuted, accent, glow),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.entry, required this.highlight});

  final InspectorEntry entry;
  final bool highlight;

  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: highlight
            ? AppTheme.surfaceElevated
            : AppTheme.surfaceElevated.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.event,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: highlight ? AppTheme.gold : AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                _time(entry.time),
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 10.5,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            entry.result == null
                ? entry.detail
                : '${entry.detail}  →  ${entry.result}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              height: 1.35,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}

class _TechBadge extends StatelessWidget {
  const _TechBadge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: Icon(Icons.circle, size: 7, color: AppTheme.emerald),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
