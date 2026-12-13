import '../models/merchant_bill.dart';
import '../models/wallet_account.dart';
import '../models/wallet_transaction.dart';

class WalletSnapshot {
  const WalletSnapshot({
    required this.account,
    required this.transactions,
    required this.bills,
  });

  final WalletAccount account;
  final List<WalletTransaction> transactions;
  final List<MerchantBill> bills;
}

class WalletFailure implements Exception {
  const WalletFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract class WalletRepository {
  Future<WalletSnapshot> fetchInitialSnapshot();

  Future<WalletTransaction> topUp({
    required double currentBalance,
    required double amount,
    required String sourceChannel,
  });

  Future<WalletTransaction> transfer({
    required double currentBalance,
    required String recipientName,
    required String recipientId,
    required double amount,
    String? note,
  });

  Future<WalletTransaction> payWithQr({
    required double currentBalance,
    required String merchantName,
    required String qrPayload,
    required double amount,
  });

  Future<WalletTransaction> payMerchantBill({
    required double currentBalance,
    required MerchantBill bill,
  });
}
