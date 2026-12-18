import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../bloc/wallet_bloc.dart';
import '../../bloc/wallet_event.dart';
import '../../bloc/wallet_state.dart';

class TopUpPage extends StatefulWidget {
  const TopUpPage({super.key});

  @override
  State<TopUpPage> createState() => _TopUpPageState();
}

class _TopUpPageState extends State<TopUpPage> {
  final _amountController = TextEditingController(text: '1000');
  String _selectedChannel = 'PromptPay Instant';

  static const _presets = [100.0, 500.0, 1000.0, 2500.0, 5000.0];
  static const _channels = [
    'PromptPay Instant',
    'Mobile Banking (Mock)',
    'Debit Card •••• 9012',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(_amountController.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid top-up amount.')),
      );
      return;
    }
    context.read<WalletBloc>().add(
      WalletTopUpRequested(amount: amount, sourceChannel: _selectedChannel),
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
        appBar: AppBar(title: const Text('Top-Up Wallet')),
        body: BlocBuilder<WalletBloc, WalletState>(
          builder: (context, state) {
            final balance = state.account?.balance ?? 0;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Current Balance',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                      Text(
                        CurrencyFormatter.formatThb(balance),
                        style: const TextStyle(
                          color: AppTheme.emerald,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Source Channel',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                for (final channel in _channels) ...[
                  InkWell(
                    onTap: () => setState(() => _selectedChannel = channel),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _selectedChannel == channel
                              ? AppTheme.emerald
                              : AppTheme.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _selectedChannel == channel
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: _selectedChannel == channel
                                ? AppTheme.emerald
                                : AppTheme.textMuted,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            channel,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Amount (THB)',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: const InputDecoration(
                    prefixText: '฿ ',
                    prefixStyle: TextStyle(
                      color: AppTheme.gold,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                    hintText: '0.00',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _presets
                      .map(
                        (amt) => ActionChip(
                          label: Text('+฿${amt.toStringAsFixed(0)}'),
                          backgroundColor: AppTheme.surfaceElevated,
                          side: const BorderSide(color: AppTheme.border),
                          labelStyle: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onPressed: () {
                            _amountController.text = amt.toStringAsFixed(0);
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: state.isSubmitting ? null : _submit,
                  child: state.isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Confirm Instant Top-Up'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
