import '../../core/utils/currency_formatter.dart';
import '../models/merchant_bill.dart';
import '../models/wallet_account.dart';
import '../models/wallet_transaction.dart';
import 'wallet_repository.dart';

class MockWalletRepository implements WalletRepository {
  MockWalletRepository({
    this.simulatedDelay = const Duration(milliseconds: 350),
  });

  final Duration simulatedDelay;
  int _txSequence = 100;

  String _nextId() {
    _txSequence += 1;
    return 'tx_${DateTime.now().microsecondsSinceEpoch}_$_txSequence';
  }

  @override
  Future<WalletSnapshot> fetchInitialSnapshot() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final now = DateTime.now();
    return WalletSnapshot(
      account: const WalletAccount(
        accountName: 'Demo User (PayFlow)',
        walletId: 'PF-8842-0194',
        phoneNumber: '089-000-1234',
        tier: 'Verified Plus',
        balance: 12450.00,
        rewardPoints: 1240,
      ),
      transactions: [
        WalletTransaction(
          id: 'seed_1',
          referenceId: 'PF261213-482101',
          type: TransactionType.topUp,
          title: 'Top-Up via PromptPay',
          counterparty: 'Bangkok Bank •••• 4821',
          amount: 5000.00,
          timestamp: now.subtract(const Duration(hours: 3)),
          note: 'Monthly wallet refill',
        ),
        WalletTransaction(
          id: 'seed_2',
          referenceId: 'PF261212-319402',
          type: TransactionType.qrPay,
          title: 'QR Pay · Roast Lab Coffee',
          counterparty: 'Roast Lab Coffee (PromptPay QR)',
          amount: 165.00,
          timestamp: now.subtract(const Duration(days: 1, hours: 2)),
          note: 'Iced Americano & Croissant',
        ),
        WalletTransaction(
          id: 'seed_3',
          referenceId: 'PF261211-904511',
          type: TransactionType.transfer,
          title: 'Transfer to Napat S.',
          counterparty: '081-234-5678',
          amount: 850.00,
          timestamp: now.subtract(const Duration(days: 2, hours: 5)),
          note: 'Team lunch split',
        ),
        WalletTransaction(
          id: 'seed_4',
          referenceId: 'PF261209-771205',
          type: TransactionType.merchantBill,
          title: 'Bill · Fiber Internet 1 Gbps',
          counterparty: 'Metro Fiber Co., Ltd.',
          amount: 640.93,
          timestamp: now.subtract(const Duration(days: 4)),
          note: 'Invoice #MF-2026-12',
        ),
      ],
      bills: const [
        MerchantBill(
          id: 'bill_electric',
          merchantName: 'Metro Electricity Utility',
          category: 'Utilities',
          dueDateLabel: 'Due 25 Dec',
          amount: 1485.50,
          isPaid: false,
        ),
        MerchantBill(
          id: 'bill_mobile',
          merchantName: '5G Postpaid Mobile Plan',
          category: 'Telecom',
          dueDateLabel: 'Due 28 Dec',
          amount: 599.00,
          isPaid: false,
        ),
        MerchantBill(
          id: 'bill_coworking',
          merchantName: 'Bangkok Tech Hub Pass',
          category: 'Membership',
          dueDateLabel: 'Due 30 Dec',
          amount: 1990.00,
          isPaid: false,
        ),
        MerchantBill(
          id: 'bill_fiber',
          merchantName: 'Fiber Internet 1 Gbps',
          category: 'Utilities',
          dueDateLabel: 'Paid 09 Dec',
          amount: 640.93,
          isPaid: true,
          paidTransactionId: 'seed_4',
        ),
      ],
    );
  }

  @override
  Future<WalletTransaction> topUp({
    required double currentBalance,
    required double amount,
    required String sourceChannel,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (amount <= 0) {
      throw const WalletFailure('Top-up amount must be greater than ฿0.00.');
    }
    if (amount > 100000) {
      throw const WalletFailure('Single top-up limit is ฿100,000.00.');
    }
    return WalletTransaction(
      id: _nextId(),
      referenceId: CurrencyFormatter.generateReferenceId(),
      type: TransactionType.topUp,
      title: 'Top-Up via $sourceChannel',
      counterparty: sourceChannel,
      amount: amount,
      timestamp: DateTime.now(),
      note: 'Instant mock top-up',
    );
  }

  @override
  Future<WalletTransaction> transfer({
    required double currentBalance,
    required String recipientName,
    required String recipientId,
    required double amount,
    String? note,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (recipientName.trim().isEmpty || recipientId.trim().isEmpty) {
      throw const WalletFailure('Please enter recipient details.');
    }
    if (amount <= 0) {
      throw const WalletFailure('Transfer amount must be greater than ฿0.00.');
    }
    if (amount > currentBalance) {
      throw WalletFailure(
        'Insufficient balance. Available: ${CurrencyFormatter.formatThb(currentBalance)}',
      );
    }
    return WalletTransaction(
      id: _nextId(),
      referenceId: CurrencyFormatter.generateReferenceId(),
      type: TransactionType.transfer,
      title: 'Transfer to ${recipientName.trim()}',
      counterparty: recipientId.trim(),
      amount: amount,
      timestamp: DateTime.now(),
      note: note?.trim().isEmpty == true ? null : note?.trim(),
    );
  }

  @override
  Future<WalletTransaction> payWithQr({
    required double currentBalance,
    required String merchantName,
    required String qrPayload,
    required double amount,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (amount <= 0) {
      throw const WalletFailure('Payment amount must be greater than ฿0.00.');
    }
    if (amount > currentBalance) {
      throw WalletFailure(
        'Insufficient balance. Available: ${CurrencyFormatter.formatThb(currentBalance)}',
      );
    }
    return WalletTransaction(
      id: _nextId(),
      referenceId: CurrencyFormatter.generateReferenceId(),
      type: TransactionType.qrPay,
      title: 'QR Pay · $merchantName',
      counterparty: qrPayload,
      amount: amount,
      timestamp: DateTime.now(),
      note: 'Verified PromptPay-style mock QR',
    );
  }

  @override
  Future<WalletTransaction> payMerchantBill({
    required double currentBalance,
    required MerchantBill bill,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (bill.isPaid) {
      throw const WalletFailure('This bill has already been paid.');
    }
    if (bill.amount > currentBalance) {
      throw WalletFailure(
        'Insufficient balance. Available: ${CurrencyFormatter.formatThb(currentBalance)}',
      );
    }
    return WalletTransaction(
      id: _nextId(),
      referenceId: CurrencyFormatter.generateReferenceId(),
      type: TransactionType.merchantBill,
      title: 'Bill · ${bill.merchantName}',
      counterparty: '${bill.merchantName} (${bill.category})',
      amount: bill.amount,
      timestamp: DateTime.now(),
      note: 'Settled ${bill.dueDateLabel}',
    );
  }
}
