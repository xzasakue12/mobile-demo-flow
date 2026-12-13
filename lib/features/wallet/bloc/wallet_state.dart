import 'package:equatable/equatable.dart';
import '../../../data/models/merchant_bill.dart';
import '../../../data/models/wallet_account.dart';
import '../../../data/models/wallet_transaction.dart';

enum WalletStatus { initial, loading, ready, failure }

class WalletState extends Equatable {
  const WalletState({
    this.status = WalletStatus.initial,
    this.account,
    this.transactions = const [],
    this.bills = const [],
    this.hideBalance = false,
    this.isSubmitting = false,
    this.lastCompletedTransaction,
    this.errorMessage,
  });

  final WalletStatus status;
  final WalletAccount? account;
  final List<WalletTransaction> transactions;
  final List<MerchantBill> bills;
  final bool hideBalance;
  final bool isSubmitting;
  final WalletTransaction? lastCompletedTransaction;
  final String? errorMessage;

  WalletTransaction? findTransactionById(String id) {
    for (final tx in transactions) {
      if (tx.id == id) return tx;
    }
    return null;
  }

  double get totalSpent => transactions
      .where((t) => !t.type.isCredit)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalTopUp => transactions
      .where((t) => t.type.isCredit)
      .fold(0.0, (sum, t) => sum + t.amount);

  int get unpaidBillCount => bills.where((b) => !b.isPaid).length;

  WalletState copyWith({
    WalletStatus? status,
    WalletAccount? account,
    List<WalletTransaction>? transactions,
    List<MerchantBill>? bills,
    bool? hideBalance,
    bool? isSubmitting,
    WalletTransaction? lastCompletedTransaction,
    bool clearLastTransaction = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WalletState(
      status: status ?? this.status,
      account: account ?? this.account,
      transactions: transactions ?? this.transactions,
      bills: bills ?? this.bills,
      hideBalance: hideBalance ?? this.hideBalance,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      lastCompletedTransaction: clearLastTransaction
          ? null
          : (lastCompletedTransaction ?? this.lastCompletedTransaction),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  Map<String, dynamic> toJson() {
    if (status != WalletStatus.ready || account == null) {
      return {};
    }
    return {
      'status': status.name,
      'account': account!.toJson(),
      'transactions': transactions.map((t) => t.toJson()).toList(),
      'bills': bills.map((b) => b.toJson()).toList(),
      'hideBalance': hideBalance,
    };
  }

  factory WalletState.fromJson(Map<String, dynamic> json) {
    if (json['account'] == null) {
      return const WalletState();
    }
    return WalletState(
      status: WalletStatus.ready,
      account: WalletAccount.fromJson(json['account'] as Map<String, dynamic>),
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .map((e) => WalletTransaction.fromJson(e as Map<String, dynamic>))
          .toList(),
      bills: (json['bills'] as List<dynamic>? ?? [])
          .map((e) => MerchantBill.fromJson(e as Map<String, dynamic>))
          .toList(),
      hideBalance: json['hideBalance'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        status,
        account,
        transactions,
        bills,
        hideBalance,
        isSubmitting,
        lastCompletedTransaction,
        errorMessage,
      ];
}
