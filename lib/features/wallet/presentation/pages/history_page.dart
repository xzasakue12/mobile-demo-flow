import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/wallet_transaction.dart';
import '../../bloc/wallet_bloc.dart';
import '../../bloc/wallet_state.dart';
import '../widgets/transaction_tile.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  TransactionType? _selectedType;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          final filtered = state.transactions.where((tx) {
            if (_selectedType != null && tx.type != _selectedType) {
              return false;
            }
            if (_query.trim().isNotEmpty) {
              final q = _query.trim().toLowerCase();
              final hay =
                  '${tx.title} ${tx.counterparty} ${tx.referenceId}'.toLowerCase();
              return hay.contains(q);
            }
            return true;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search merchant, recipient, or reference...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  children: [
                    _FilterChipItem(
                      label: 'All',
                      selected: _selectedType == null,
                      onSelected: () => setState(() => _selectedType = null),
                    ),
                    for (final type in TransactionType.values)
                      _FilterChipItem(
                        label: type.label,
                        selected: _selectedType == type,
                        onSelected: () => setState(() => _selectedType = type),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No matching transactions.',
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final tx = filtered[index];
                          return TransactionTile(
                            transaction: tx,
                            onTap: () => context.push('/slip/${tx.id}'),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppTheme.gold.withValues(alpha: 0.2),
        backgroundColor: AppTheme.surfaceElevated,
        side: BorderSide(
          color: selected ? AppTheme.gold : AppTheme.border,
        ),
        labelStyle: TextStyle(
          color: selected ? AppTheme.gold : AppTheme.textSecondary,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
