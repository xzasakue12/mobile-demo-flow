import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/wallet_account.dart';

class WalletBalanceCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E7A56), Color(0xFF084C37), Color(0xFF102521)],
        ),
        border: Border.all(
          color: AppTheme.gold.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.emerald.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                    const Icon(Icons.verified_rounded,
                        size: 14, color: AppTheme.gold),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                child: Text(
                  hideBalance
                      ? '฿ ••••••••'
                      : CurrencyFormatter.formatThb(account.balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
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
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
    );
  }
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
          ),
        ),
      ],
    );
  }
}
