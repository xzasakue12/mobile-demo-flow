import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../bloc/wallet_bloc.dart';
import '../../bloc/wallet_state.dart';
import '../../../../core/motion/motion.dart';
import '../widgets/success_effects.dart';
import '../widgets/transaction_tile.dart';

class SlipPage extends StatelessWidget {
  const SlipPage({
    required this.transactionId,
    this.celebrate = false,
    super.key,
  });

  final String transactionId;

  /// True right after a payment completes: plays the success moment
  /// (self-drawing check + one confetti burst). Opening an old slip from
  /// history stays calm.
  final bool celebrate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Digital Slip')),
      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          final tx = state.findTransactionById(transactionId);
          if (tx == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Transaction slip not found.',
                    style: TextStyle(color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Back to Home'),
                  ),
                ],
              ),
            );
          }

          final receiptText =
              '''
PayFlow Digital Receipt (Mock Demo)
-----------------------------------
Status: Completed
Type: ${tx.type.label}
Title: ${tx.title}
Counterparty: ${tx.counterparty}
Amount: ${CurrencyFormatter.formatThb(tx.amount)}
Reference: ${tx.referenceId}
Date: ${CurrencyFormatter.formatDateTime(tx.timestamp)}
${tx.note != null ? 'Note: ${tx.note}\n' : ''}''';

          final accent = transactionColor(tx.type);
          final slip = ListView(
            padding: const EdgeInsets.all(20),
            children: [
              FadeSlideIn(
                offset: const Offset(0, 28),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppTheme.gold.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 74,
                        height: 70,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Hero(
                              tag: transactionHeroTag(tx.id),
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Icon(
                                  transactionIcon(tx.type),
                                  color: accent,
                                  size: 30,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: AnimatedCheckBadge(animate: celebrate),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${tx.type.label} Successful',
                        style: const TextStyle(
                          color: AppTheme.emerald,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        CurrencyFormatter.formatThb(tx.amount),
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.formatDateTime(tx.timestamp),
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(color: AppTheme.border),
                      const SizedBox(height: 12),
                      _SlipRow('Reference ID', tx.referenceId, mono: true),
                      _SlipRow('Transaction', tx.title),
                      _SlipRow('Counterparty', tx.counterparty),
                      _SlipRow(
                        'Wallet Account',
                        state.account?.walletId ?? '-',
                      ),
                      _SlipRow('Fee', '฿0.00 (Free)'),
                      if (tx.note != null) _SlipRow('Note', tx.note!),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Verified Mock Slip • PayFlow Flutter Showcase',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FadeSlideIn(
                index: 3,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: receiptText));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Digital slip details copied to clipboard.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy Digital Slip'),
                ),
              ),
              const SizedBox(height: 10),
              FadeSlideIn(
                index: 4,
                child: FilledButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Back to Home'),
                ),
              ),
            ],
          );

          if (!celebrate || Motion.reduced(context)) return slip;
          return Stack(
            children: [
              slip,
              const Positioned.fill(child: ConfettiBurst()),
            ],
          );
        },
      ),
    );
  }
}

class _SlipRow extends StatelessWidget {
  const _SlipRow(this.label, this.value, {this.mono = false});

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: mono ? AppTheme.gold : AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: mono ? 0.4 : null,
                fontFeatures: mono ? AppTheme.tabularFigures : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
