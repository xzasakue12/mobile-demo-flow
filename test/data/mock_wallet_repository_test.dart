import 'package:flutter_ewallet_demo/data/models/merchant_bill.dart';
import 'package:flutter_ewallet_demo/data/models/wallet_transaction.dart';
import 'package:flutter_ewallet_demo/data/repositories/mock_wallet_repository.dart';
import 'package:flutter_ewallet_demo/data/repositories/wallet_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockWalletRepository repo;

  setUp(() {
    repo = MockWalletRepository(simulatedDelay: Duration.zero);
  });

  group('MockWalletRepository', () {
    test(
      'fetchInitialSnapshot returns seeded account, transactions, and bills',
      () async {
        final snapshot = await repo.fetchInitialSnapshot();
        expect(snapshot.account.balance, 12450.00);
        expect(snapshot.transactions, isNotEmpty);
        expect(snapshot.bills, isNotEmpty);
      },
    );

    test('topUp creates credit transaction and validates limits', () async {
      final tx = await repo.topUp(
        currentBalance: 1000,
        amount: 500,
        sourceChannel: 'PromptPay Instant',
      );
      expect(tx.type, TransactionType.topUp);
      expect(tx.amount, 500);
      expect(tx.signedAmount, 500);

      expect(
        () => repo.topUp(
          currentBalance: 1000,
          amount: 0,
          sourceChannel: 'PromptPay Instant',
        ),
        throwsA(isA<WalletFailure>()),
      );
    });

    test(
      'transfer throws WalletFailure when balance is insufficient',
      () async {
        expect(
          () => repo.transfer(
            currentBalance: 200,
            recipientName: 'Napat S.',
            recipientId: '081-234-5678',
            amount: 500,
          ),
          throwsA(isA<WalletFailure>()),
        );
      },
    );

    test('payMerchantBill rejects already paid bills', () async {
      const paidBill = MerchantBill(
        id: 'bill_1',
        merchantName: 'Fiber Internet',
        category: 'Utilities',
        dueDateLabel: 'Paid',
        amount: 500,
        isPaid: true,
      );

      expect(
        () => repo.payMerchantBill(currentBalance: 5000, bill: paidBill),
        throwsA(isA<WalletFailure>()),
      );
    });
  });
}
