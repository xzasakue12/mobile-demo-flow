import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Renders the app full-screen on phones, and frames it cleanly inside a
/// centered mobile device viewport alongside an architecture explainer panel
/// when viewed on wide desktop web browsers.
class MobileShowcaseShell extends StatelessWidget {
  const MobileShowcaseShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return child;
        }

        final showSidePanel = constraints.maxWidth >= 1020;

        return Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.35, -0.4),
              radius: 1.2,
              colors: [Color(0xFF132620), AppTheme.canvas],
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Interactive Framed Phone Viewport
                  Container(
                    width: 410,
                    height: (constraints.maxHeight - 48).clamp(640.0, 820.0),
                    decoration: BoxDecoration(
                      color: AppTheme.canvas,
                      borderRadius: BorderRadius.circular(36),
                      border: Border.all(
                        color: const Color(0xFF343A46),
                        width: 6,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 42,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        size: Size(
                          398,
                          (constraints.maxHeight - 60).clamp(628.0, 808.0),
                        ),
                      ),
                      child: child,
                    ),
                  ),

                  if (showSidePanel) ...[
                    const SizedBox(width: 44),
                    const _ShowcaseInfoPanel(),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ShowcaseInfoPanel extends StatelessWidget {
  const _ShowcaseInfoPanel();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: AppTheme.surface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.account_balance_wallet_rounded,
                      color: AppTheme.gold, size: 22),
                  SizedBox(width: 10),
                  Text(
                    'INTERACTIVE FLUTTER DEMO',
                    style: TextStyle(
                      color: AppTheme.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14),
              Text(
                'PayFlow E-Wallet',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'A 100% mock-data Flutter showcase by Natthasit Chaisaeng demonstrating clean fintech state management, QR flows, digital slips, and automated Bloc testing.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
              SizedBox(height: 20),
              Wrap(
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
              SizedBox(height: 22),
              Divider(color: AppTheme.border),
              SizedBox(height: 16),
              Text(
                'Try testing these flows:',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 10),
              _TipRow('Top-Up, Transfer, QR Pay, or Pay a Merchant Bill'),
              _TipRow('Tap any transaction to inspect its Digital Slip'),
              _TipRow('Try transferring more than your balance to see validation'),
              _TipRow('Refresh the page — HydratedBloc restores your wallet state'),
            ],
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 12,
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
