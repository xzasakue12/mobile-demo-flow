import 'package:equatable/equatable.dart';

enum TransactionType {
  topUp,
  transfer,
  qrPay,
  merchantBill;

  String get label {
    switch (this) {
      case TransactionType.topUp:
        return 'Top-Up';
      case TransactionType.transfer:
        return 'Transfer';
      case TransactionType.qrPay:
        return 'QR Payment';
      case TransactionType.merchantBill:
        return 'Bill Payment';
    }
  }

  bool get isCredit => this == TransactionType.topUp;
}

class WalletTransaction extends Equatable {
  const WalletTransaction({
    required this.id,
    required this.referenceId,
    required this.type,
    required this.title,
    required this.counterparty,
    required this.amount,
    required this.timestamp,
    this.note,
  });

  final String id;
  final String referenceId;
  final TransactionType type;
  final String title;
  final String counterparty;
  final double amount;
  final DateTime timestamp;
  final String? note;

  double get signedAmount => type.isCredit ? amount : -amount;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'referenceId': referenceId,
      'type': type.name,
      'title': title,
      'counterparty': counterparty,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as String,
      referenceId: json['referenceId'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.transfer,
      ),
      title: json['title'] as String,
      counterparty: json['counterparty'] as String,
      amount: (json['amount'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      note: json['note'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        referenceId,
        type,
        title,
        counterparty,
        amount,
        timestamp,
        note,
      ];
}
