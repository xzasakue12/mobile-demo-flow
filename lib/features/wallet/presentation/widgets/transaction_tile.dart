import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/wallet_transaction.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    required this.onTap,
    super.key,
  });

  final WalletTransaction transaction;
  final VoidCallback onTap;

  IconData _iconForType(TransactionType type) {
    switch (type) {
      case TransactionType.topUp:
        return Icons.add_circle_outline_rounded;
      case TransactionType.transfer:
        return Icons.send_rounded;
      case TransactionType.qrPay:
        return Icons.qr_code_scanner_rounded;
      case TransactionType.merchantBill:
        return Icons.receipt_long_rounded;
    }
  }

  Color _colorForType(TransactionType type) {
    switch (type) {
      case TransactionType.topUp:
        return AppTheme.emerald;
      case TransactionType.transfer:
        return const Color(0xFF60A5FA);
      case TransactionType.qrPay:
        return AppTheme.gold;
      case TransactionType.merchantBill:
        return const Color(0xFFFB923C);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _colorForType(transaction.type);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Icon(_iconForType(transaction.type), color: accent, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    CurrencyFormatter.formatDateTime(transaction.timestamp),
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.formatThb(
                    transaction.signedAmount,
                    showSign: true,
                  ),
                  style: TextStyle(
                    color: transaction.type.isCredit
                        ? AppTheme.emerald
                        : AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Slip ›',
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
