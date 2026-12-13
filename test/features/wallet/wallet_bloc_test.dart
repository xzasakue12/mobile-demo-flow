import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_ewallet_demo/data/models/merchant_bill.dart';
import 'package:flutter_ewallet_demo/data/models/wallet_account.dart';
import 'package:flutter_ewallet_demo/data/models/wallet_transaction.dart';
import 'package:flutter_ewallet_demo/data/repositories/wallet_repository.dart';
import 'package:flutter_ewallet_demo/features/wallet/bloc/wallet_bloc.dart';
import 'package:flutter_ewallet_demo/features/wallet/bloc/wallet_event.dart';
import 'package:flutter_ewallet_demo/features/wallet/bloc/wallet_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockWalletRepository extends Mock implements WalletRepository {}

class _MockStorage extends Mock implements Storage {}

void main() {
  late Storage storage;
  late _MockWalletRepository repository;

  const seedAccount = WalletAccount(
    accountName: 'Test User',
    walletId: 'PF-0001',
    phoneNumber: '089-000-0000',
    tier: 'Verified Plus',
    balance: 1000.0,
    rewardPoints: 100,
  );

  const unpaidBill = MerchantBill(
    id: 'bill_electric',
    merchantName: 'Metro Electricity',
    category: 'Utilities',
    dueDateLabel: 'Due 25 Dec',
    amount: 300.0,
    isPaid: false,
  );

  final seedSnapshot = WalletSnapshot(
    account: seedAccount,
    transactions: [
      WalletTransaction(
        id: 'tx_0',
        referenceId: 'PF261213-000001',
        type: TransactionType.topUp,
        title: 'Initial Top-Up',
        counterparty: 'PromptPay',
        amount: 1000.0,
        timestamp: DateTime(2026, 12, 13, 10, 0),
      ),
    ],
    bills: const [unpaidBill],
  );

  setUpAll(() {
    registerFallbackValue(unpaidBill);
  });

  setUp(() {
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    repository = _MockWalletRepository();
    when(() => repository.fetchInitialSnapshot())
        .thenAnswer((_) async => seedSnapshot);
  });

  group('WalletBloc', () {
    blocTest<WalletBloc, WalletState>(
      'emits [loading, ready] when WalletStarted succeeds',
      build: () => WalletBloc(repository: repository),
      act: (bloc) => bloc.add(const WalletStarted()),
      expect: () => [
        const WalletState(status: WalletStatus.loading),
        WalletState(
          status: WalletStatus.ready,
          account: seedAccount,
          transactions: seedSnapshot.transactions,
          bills: seedSnapshot.bills,
        ),
      ],
    );

    blocTest<WalletBloc, WalletState>(
      'increases balance and prepends transaction on WalletTopUpRequested',
      build: () {
        when(
          () => repository.topUp(
            currentBalance: 1000.0,
            amount: 500.0,
            sourceChannel: 'PromptPay Instant',
          ),
        ).thenAnswer(
          (_) async => WalletTransaction(
            id: 'tx_topup',
            referenceId: 'PF261213-111111',
            type: TransactionType.topUp,
            title: 'Top-Up via PromptPay Instant',
            counterparty: 'PromptPay Instant',
            amount: 500.0,
            timestamp: DateTime(2026, 12, 13, 11, 0),
          ),
        );
        return WalletBloc(repository: repository);
      },
      seed: () => WalletState(
        status: WalletStatus.ready,
        account: seedAccount,
        transactions: seedSnapshot.transactions,
        bills: seedSnapshot.bills,
      ),
      act: (bloc) => bloc.add(
        const WalletTopUpRequested(
          amount: 500.0,
          sourceChannel: 'PromptPay Instant',
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.account?.balance, 1500.0);
        expect(bloc.state.transactions.first.id, 'tx_topup');
        expect(bloc.state.lastCompletedTransaction?.id, 'tx_topup');
      },
    );

    blocTest<WalletBloc, WalletState>(
      'emits errorMessage when transfer exceeds available balance',
      build: () {
        when(
          () => repository.transfer(
            currentBalance: 1000.0,
            recipientName: 'Napat S.',
            recipientId: '081-234-5678',
            amount: 5000.0,
            note: null,
          ),
        ).thenThrow(const WalletFailure('Insufficient balance.'));
        return WalletBloc(repository: repository);
      },
      seed: () => WalletState(
        status: WalletStatus.ready,
        account: seedAccount,
        transactions: seedSnapshot.transactions,
        bills: seedSnapshot.bills,
      ),
      act: (bloc) => bloc.add(
        const WalletTransferRequested(
          recipientName: 'Napat S.',
          recipientId: '081-234-5678',
          amount: 5000.0,
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.account?.balance, 1000.0);
        expect(bloc.state.errorMessage, contains('Insufficient balance'));
        expect(bloc.state.isSubmitting, isFalse);
      },
    );

    blocTest<WalletBloc, WalletState>(
      'deducts balance, awards points, and marks bill paid on WalletBillPaid',
      build: () {
        when(
          () => repository.payMerchantBill(
            currentBalance: 1000.0,
            bill: unpaidBill,
          ),
        ).thenAnswer(
          (_) async => WalletTransaction(
            id: 'tx_bill',
            referenceId: 'PF261213-222222',
            type: TransactionType.merchantBill,
            title: 'Bill · Metro Electricity',
            counterparty: 'Metro Electricity (Utilities)',
            amount: 300.0,
            timestamp: DateTime(2026, 12, 13, 12, 0),
          ),
        );
        return WalletBloc(repository: repository);
      },
      seed: () => WalletState(
        status: WalletStatus.ready,
        account: seedAccount,
        transactions: seedSnapshot.transactions,
        bills: seedSnapshot.bills,
      ),
      act: (bloc) => bloc.add(const WalletBillPaid(bill: unpaidBill)),
      verify: (bloc) {
        expect(bloc.state.account?.balance, 700.0);
        expect(bloc.state.account?.rewardPoints, 112); // 100 + floor(300 / 25)
        expect(bloc.state.bills.first.isPaid, isTrue);
        expect(bloc.state.bills.first.paidTransactionId, 'tx_bill');
      },
    );

    blocTest<WalletBloc, WalletState>(
      'toggles hideBalance flag cleanly',
      build: () => WalletBloc(repository: repository),
      seed: () => const WalletState(
        status: WalletStatus.ready,
        account: seedAccount,
      ),
      act: (bloc) => bloc.add(const WalletBalanceVisibilityToggled()),
      expect: () => [
        const WalletState(
          status: WalletStatus.ready,
          account: seedAccount,
          hideBalance: true,
        ),
      ],
    );

    test('HydratedBloc toJson / fromJson round-trips wallet state cleanly', () {
      final bloc = WalletBloc(repository: repository);
      final original = WalletState(
        status: WalletStatus.ready,
        account: seedAccount,
        transactions: seedSnapshot.transactions,
        bills: seedSnapshot.bills,
        hideBalance: true,
      );

      final json = bloc.toJson(original);
      expect(json, isNotNull);

      final restored = bloc.fromJson(json!);
      expect(restored, equals(original));
      bloc.close();
    });
  });
}
