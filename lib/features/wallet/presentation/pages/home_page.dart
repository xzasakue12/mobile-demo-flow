import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../bloc/wallet_bloc.dart';
import '../../bloc/wallet_event.dart';
import '../../bloc/wallet_state.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/wallet_balance_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.account_balance_wallet_rounded,
                color: AppTheme.gold, size: 22),
            SizedBox(width: 9),
            Text('PayFlow'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Reset demo data',
            onPressed: () {
              context.read<WalletBloc>().add(const WalletResetRequested());
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Demo wallet reset to initial seed data.')),
              );
            },
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.textMuted),
          ),
        ],
      ),
      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          if (state.status == WalletStatus.loading ||
              state.status == WalletStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == WalletStatus.failure || state.account == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppTheme.danger, size: 42),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage ?? 'Unable to load wallet data.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context
                          .read<WalletBloc>()
                          .add(const WalletStarted()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final recent = state.transactions.take(5).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
            children: [
              Text(
                'Hello, ${state.account!.accountName}',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              WalletBalanceCard(
                account: state.account!,
                hideBalance: state.hideBalance,
                totalTopUp: state.totalTopUp,
                totalSpent: state.totalSpent,
                onToggleVisibility: () => context
                    .read<WalletBloc>()
                    .add(const WalletBalanceVisibilityToggled()),
              ),
              const SizedBox(height: 22),

              // Quick Actions Grid
              Row(
                children: [
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.add_rounded,
                      label: 'Top-Up',
                      color: AppTheme.emerald,
                      onTap: () => context.push('/topup'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.send_rounded,
                      label: 'Transfer',
                      color: const Color(0xFF60A5FA),
                      onTap: () => context.push('/transfer'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.qr_code_scanner_rounded,
                      label: 'QR Pay',
                      color: AppTheme.gold,
                      onTap: () => context.push('/qr'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.receipt_long_rounded,
                      label: 'Bills',
                      color: const Color(0xFFFB923C),
                      badgeCount: state.unpaidBillCount,
                      onTap: () => context.push('/bills'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Recent Transactions',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/history'),
                    child: const Text(
                      'See All',
                      style: TextStyle(
                        color: AppTheme.gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              for (final tx in recent) ...[
                TransactionTile(
                  transaction: tx,
                  onTap: () => context.push('/slip/${tx.id}'),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -5,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.danger,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
