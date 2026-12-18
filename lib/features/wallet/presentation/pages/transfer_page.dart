import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../bloc/wallet_bloc.dart';
import '../../bloc/wallet_event.dart';
import '../../bloc/wallet_state.dart';

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  final _nameController = TextEditingController(text: 'Napat S.');
  final _idController = TextEditingController(text: '081-234-5678');
  final _amountController = TextEditingController(text: '350');
  final _noteController = TextEditingController();

  static const _quickContacts = [
    ('Napat S.', '081-234-5678'),
    ('Ploy K.', '086-991-2240'),
    ('Tawin P.', 'PF-7721-9034'),
    ('Kanya M.', '092-415-8801'),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(_amountController.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid transfer amount.')),
      );
      return;
    }
    context.read<WalletBloc>().add(
      WalletTransferRequested(
        recipientName: _nameController.text,
        recipientId: _idController.text,
        amount: amount,
        note: _noteController.text,
      ),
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
        appBar: AppBar(title: const Text('Transfer Money')),
        body: BlocBuilder<WalletBloc, WalletState>(
          builder: (context, state) {
            final balance = state.account?.balance ?? 0;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Available Balance',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                    Text(
                      CurrencyFormatter.formatThb(balance),
                      style: const TextStyle(
                        color: AppTheme.gold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Quick Contacts (Mock)',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickContacts.map((contact) {
                      final (name, id) = contact;
                      final selected = _idController.text == id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(name),
                          selected: selected,
                          selectedColor: AppTheme.emerald.withValues(
                            alpha: 0.22,
                          ),
                          backgroundColor: AppTheme.surfaceElevated,
                          side: BorderSide(
                            color: selected
                                ? AppTheme.emerald
                                : AppTheme.border,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _nameController.text = name;
                              _idController.text = id;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Recipient Name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _idController,
                  decoration: const InputDecoration(
                    labelText: 'Phone or Wallet ID',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount (THB)',
                    prefixText: '฿ ',
                    prefixStyle: TextStyle(
                      color: AppTheme.gold,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (Optional)',
                    hintText: 'e.g. Dinner split',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                  ),
                ),
                const SizedBox(height: 26),
                FilledButton(
                  onPressed: state.isSubmitting ? null : _submit,
                  child: state.isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Send Transfer'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
