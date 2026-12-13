import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../bloc/wallet_bloc.dart';
import '../../bloc/wallet_event.dart';
import '../../bloc/wallet_state.dart';

class _MockQrMerchant {
  const _MockQrMerchant({
    required this.name,
    required this.category,
    required this.payload,
    required this.amount,
  });

  final String name;
  final String category;
  final String payload;
  final double amount;
}

class QrPayPage extends StatefulWidget {
  const QrPayPage({super.key});

  @override
  State<QrPayPage> createState() => _QrPayPageState();
}

class _QrPayPageState extends State<QrPayPage> {
  final _receiveAmountController = TextEditingController();

  static const _mockMerchants = [
    _MockQrMerchant(
      name: 'Roast Lab Coffee',
      category: 'Cafe & Bakery',
      payload: 'PAYFLOW:MERCHANT:ROASTLAB-001',
      amount: 145.00,
    ),
    _MockQrMerchant(
      name: 'Fresh Market Stall #12',
      category: 'Food & Produce',
      payload: 'PAYFLOW:MERCHANT:MARKET-012',
      amount: 280.00,
    ),
    _MockQrMerchant(
      name: 'Metro Express Transit',
      category: 'Commute',
      payload: 'PAYFLOW:MERCHANT:TRANSIT-089',
      amount: 65.00,
    ),
  ];

  @override
  void dispose() {
    _receiveAmountController.dispose();
    super.dispose();
  }

  void _confirmMerchantPay(_MockQrMerchant merchant) {
    context.read<WalletBloc>().add(
          WalletQrPaymentRequested(
            merchantName: merchant.name,
            qrPayload: merchant.payload,
            amount: merchant.amount,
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
          context.read<WalletBloc>().add(const WalletFeedbackCleared());
        } else if (state.lastCompletedTransaction != null) {
          final txId = state.lastCompletedTransaction!.id;
          context.read<WalletBloc>().add(const WalletFeedbackCleared());
          context.pushReplacement('/slip/$txId');
        }
      },
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('QR Pay & Receive'),
            bottom: const TabBar(
              indicatorColor: AppTheme.gold,
              labelColor: AppTheme.gold,
              unselectedLabelColor: AppTheme.textMuted,
              tabs: [
                Tab(text: 'Scan & Pay (Mock)'),
                Tab(text: 'My QR (Receive)'),
              ],
            ),
          ),
          body: BlocBuilder<WalletBloc, WalletState>(
            builder: (context, state) {
              final account = state.account;
              final requestedAmt =
                  double.tryParse(_receiveAmountController.text) ?? 0;
              final myPayload =
                  'PAYFLOW|ID:${account?.walletId ?? 'PF-0000'}|AMT:${requestedAmt.toStringAsFixed(2)}';

              return TabBarView(
                children: [
                  // Tab 1: Simulated QR Scanner Presets
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppTheme.gold.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: AppTheme.gold.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.qr_code_scanner_rounded,
                                color: AppTheme.gold,
                                size: 36,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Simulated QR Camera Mode',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Pick a mock merchant QR code below to test the full QR payment & slip generation flow without a physical camera.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 12.5,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Demo Merchant QR Codes',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final merchant in _mockMerchants) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: QrImageView(
                                  data: merchant.payload,
                                  size: 54,
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      merchant.name,
                                      style: const TextStyle(
                                        color: AppTheme.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      merchant.category,
                                      style: const TextStyle(
                                        color: AppTheme.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      CurrencyFormatter.formatThb(
                                          merchant.amount),
                                      style: const TextStyle(
                                        color: AppTheme.gold,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(82, 40),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                ),
                                onPressed: state.isSubmitting
                                    ? null
                                    : () => _confirmMerchantPay(merchant),
                                child: const Text('Pay'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),

                  // Tab 2: Real My QR Generator (qr_flutter)
                  ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(
                          children: [
                            Text(
                              account?.accountName ?? 'PayFlow Demo',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Wallet ID: ${account?.walletId ?? '-'}',
                              style: const TextStyle(
                                color: AppTheme.gold,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: QrImageView(
                                data: myPayload,
                                version: QrVersions.auto,
                                size: 196,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _receiveAmountController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Specify Amount (Optional)',
                                prefixText: '฿ ',
                                hintText: '0.00',
                              ),
                            ),
                            const SizedBox(height: 14),
                            OutlinedButton.icon(
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: myPayload),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('QR payload copied to clipboard.'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.copy_rounded, size: 17),
                              label: const Text('Copy QR Payload'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
