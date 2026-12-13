import 'package:equatable/equatable.dart';

class WalletAccount extends Equatable {
  const WalletAccount({
    required this.accountName,
    required this.walletId,
    required this.phoneNumber,
    required this.tier,
    required this.balance,
    required this.rewardPoints,
  });

  final String accountName;
  final String walletId;
  final String phoneNumber;
  final String tier;
  final double balance;
  final int rewardPoints;

  WalletAccount copyWith({
    double? balance,
    int? rewardPoints,
  }) {
    return WalletAccount(
      accountName: accountName,
      walletId: walletId,
      phoneNumber: phoneNumber,
      tier: tier,
      balance: balance ?? this.balance,
      rewardPoints: rewardPoints ?? this.rewardPoints,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountName': accountName,
      'walletId': walletId,
      'phoneNumber': phoneNumber,
      'tier': tier,
      'balance': balance,
      'rewardPoints': rewardPoints,
    };
  }

  factory WalletAccount.fromJson(Map<String, dynamic> json) {
    return WalletAccount(
      accountName: json['accountName'] as String,
      walletId: json['walletId'] as String,
      phoneNumber: json['phoneNumber'] as String,
      tier: json['tier'] as String,
      balance: (json['balance'] as num).toDouble(),
      rewardPoints: (json['rewardPoints'] as num).toInt(),
    );
  }

  @override
  List<Object?> get props => [
        accountName,
        walletId,
        phoneNumber,
        tier,
        balance,
        rewardPoints,
      ];
}
