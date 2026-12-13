import 'package:equatable/equatable.dart';
import '../../../data/models/merchant_bill.dart';

sealed class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props => [];
}

final class WalletStarted extends WalletEvent {
  const WalletStarted();
}

final class WalletTopUpRequested extends WalletEvent {
  const WalletTopUpRequested({
    required this.amount,
    required this.sourceChannel,
  });

  final double amount;
  final String sourceChannel;

  @override
  List<Object?> get props => [amount, sourceChannel];
}

final class WalletTransferRequested extends WalletEvent {
  const WalletTransferRequested({
    required this.recipientName,
    required this.recipientId,
    required this.amount,
    this.note,
  });

  final String recipientName;
  final String recipientId;
  final double amount;
  final String? note;

  @override
  List<Object?> get props => [recipientName, recipientId, amount, note];
}

final class WalletQrPaymentRequested extends WalletEvent {
  const WalletQrPaymentRequested({
    required this.merchantName,
    required this.qrPayload,
    required this.amount,
  });

  final String merchantName;
  final String qrPayload;
  final double amount;

  @override
  List<Object?> get props => [merchantName, qrPayload, amount];
}

final class WalletBillPaid extends WalletEvent {
  const WalletBillPaid({required this.bill});

  final MerchantBill bill;

  @override
  List<Object?> get props => [bill];
}

final class WalletBalanceVisibilityToggled extends WalletEvent {
  const WalletBalanceVisibilityToggled();
}

final class WalletFeedbackCleared extends WalletEvent {
  const WalletFeedbackCleared();
}

final class WalletResetRequested extends WalletEvent {
  const WalletResetRequested();
}
