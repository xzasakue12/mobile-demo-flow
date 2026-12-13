import 'package:equatable/equatable.dart';

class MerchantBill extends Equatable {
  const MerchantBill({
    required this.id,
    required this.merchantName,
    required this.category,
    required this.dueDateLabel,
    required this.amount,
    required this.isPaid,
    this.paidTransactionId,
  });

  final String id;
  final String merchantName;
  final String category;
  final String dueDateLabel;
  final double amount;
  final bool isPaid;
  final String? paidTransactionId;

  MerchantBill copyWith({
    bool? isPaid,
    String? paidTransactionId,
  }) {
    return MerchantBill(
      id: id,
      merchantName: merchantName,
      category: category,
      dueDateLabel: dueDateLabel,
      amount: amount,
      isPaid: isPaid ?? this.isPaid,
      paidTransactionId: paidTransactionId ?? this.paidTransactionId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'merchantName': merchantName,
      'category': category,
      'dueDateLabel': dueDateLabel,
      'amount': amount,
      'isPaid': isPaid,
      'paidTransactionId': paidTransactionId,
    };
  }

  factory MerchantBill.fromJson(Map<String, dynamic> json) {
    return MerchantBill(
      id: json['id'] as String,
      merchantName: json['merchantName'] as String,
      category: json['category'] as String,
      dueDateLabel: json['dueDateLabel'] as String,
      amount: (json['amount'] as num).toDouble(),
      isPaid: json['isPaid'] as bool? ?? false,
      paidTransactionId: json['paidTransactionId'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        merchantName,
        category,
        dueDateLabel,
        amount,
        isPaid,
        paidTransactionId,
      ];
}
