import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/merchant_bill.dart';
import '../../bloc/wallet_bloc.dart';
import '../../bloc/wallet_event.dart';
import '../../bloc/wallet_state.dart';

class BillsPage extends StatelessWidget {
  const BillsPage({super.key});

  void _showConfirmPaySheet(
    BuildContext context,
    MerchantBill bill,
    double currentBalance,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        final remaining = currentBalance - bill.amount;
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Confirm Bill Payment',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              _SheetRow('Merchant', bill.merchantName),
              _SheetRow('Category', bill.category),
              _SheetRow('Amount', CurrencyFormatter.formatThb(bill.amount)),
              _SheetRow(
                'Balance After',
                CurrencyFormatter.formatThb(remaining),
                valueColor: remaining >= 0 ? AppTheme.emerald : AppTheme.danger,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.read<WalletBloc>().add(WalletBillPaid(bill: bill));
                },
                child: Text('Pay ${CurrencyFormatter.formatThb(bill.amount)}'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WalletBloc, WalletState>(
      listenWhen: (prev, curr) =>
          prev.lastCompletedTransaction != curr.lastCompletedTransaction ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          context.read<WalletBloc>().add(const WalletFeedbackCleared());
        } else if (state.lastCompletedTransaction != null) {
          final txId = state.lastCompletedTransaction!.id;
          context.read<WalletBloc>().add(const WalletFeedbackCleared());
          context.pushReplacement('/slip/$txId?fresh=1');
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Merchant Bills')),
        body: BlocBuilder<WalletBloc, WalletState>(
          builder: (context, state) {
            final balance = state.account?.balance ?? 0;
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: state.bills.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final bill = state.bills[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: bill.isPaid
                          ? AppTheme.border
                          : AppTheme.gold.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color:
                              (bill.isPaid
                                      ? AppTheme.emerald
                                      : const Color(0xFFFB923C))
                                  .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          bill.isPaid
                              ? Icons.check_circle_outline_rounded
                              : Icons.receipt_long_rounded,
                          color: bill.isPaid
                              ? AppTheme.emerald
                              : const Color(0xFFFB923C),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bill.merchantName,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${bill.category} • ${bill.dueDateLabel}',
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              CurrencyFormatter.formatThb(bill.amount),
                              style: const TextStyle(
                                color: AppTheme.gold,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (bill.isPaid)
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(76, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          onPressed: bill.paidTransactionId == null
                              ? null
                              : () => context.push(
                                  '/slip/${bill.paidTransactionId}',
                                ),
                          child: const Text('Slip'),
                        )
                      else
                        FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(82, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          onPressed: state.isSubmitting
                              ? null
                              : () => _showConfirmPaySheet(
                                  context,
                                  bill,
                                  balance,
                                ),
                          child: const Text('Pay'),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMuted)),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
