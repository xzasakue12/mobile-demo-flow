import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../data/repositories/wallet_repository.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

class WalletBloc extends HydratedBloc<WalletEvent, WalletState> {
  WalletBloc({required WalletRepository repository})
      : _repository = repository,
        super(const WalletState()) {
    on<WalletStarted>(_onStarted);
    on<WalletTopUpRequested>(_onTopUpRequested);
    on<WalletTransferRequested>(_onTransferRequested);
    on<WalletQrPaymentRequested>(_onQrPaymentRequested);
    on<WalletBillPaid>(_onBillPaid);
    on<WalletBalanceVisibilityToggled>(_onBalanceVisibilityToggled);
    on<WalletFeedbackCleared>(_onFeedbackCleared);
    on<WalletResetRequested>(_onResetRequested);
  }

  final WalletRepository _repository;

  Future<void> _onStarted(
    WalletStarted event,
    Emitter<WalletState> emit,
  ) async {
    // Keep persisted HydratedBloc state if already initialized.
    if (state.status == WalletStatus.ready && state.account != null) {
      return;
    }

    emit(state.copyWith(status: WalletStatus.loading, clearError: true));
    try {
      final snapshot = await _repository.fetchInitialSnapshot();
      emit(
        state.copyWith(
          status: WalletStatus.ready,
          account: snapshot.account,
          transactions: snapshot.transactions,
          bills: snapshot.bills,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: WalletStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onTopUpRequested(
    WalletTopUpRequested event,
    Emitter<WalletState> emit,
  ) async {
    final account = state.account;
    if (account == null) return;

    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearLastTransaction: true,
      ),
    );
    try {
      final tx = await _repository.topUp(
        currentBalance: account.balance,
        amount: event.amount,
        sourceChannel: event.sourceChannel,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          account: account.copyWith(balance: account.balance + tx.amount),
          transactions: [tx, ...state.transactions],
          lastCompletedTransaction: tx,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onTransferRequested(
    WalletTransferRequested event,
    Emitter<WalletState> emit,
  ) async {
    final account = state.account;
    if (account == null) return;

    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearLastTransaction: true,
      ),
    );
    try {
      final tx = await _repository.transfer(
        currentBalance: account.balance,
        recipientName: event.recipientName,
        recipientId: event.recipientId,
        amount: event.amount,
        note: event.note,
      );
      final earnedPoints = (tx.amount / 25).floor();
      emit(
        state.copyWith(
          isSubmitting: false,
          account: account.copyWith(
            balance: account.balance - tx.amount,
            rewardPoints: account.rewardPoints + earnedPoints,
          ),
          transactions: [tx, ...state.transactions],
          lastCompletedTransaction: tx,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onQrPaymentRequested(
    WalletQrPaymentRequested event,
    Emitter<WalletState> emit,
  ) async {
    final account = state.account;
    if (account == null) return;

    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearLastTransaction: true,
      ),
    );
    try {
      final tx = await _repository.payWithQr(
        currentBalance: account.balance,
        merchantName: event.merchantName,
        qrPayload: event.qrPayload,
        amount: event.amount,
      );
      final earnedPoints = (tx.amount / 20).floor();
      emit(
        state.copyWith(
          isSubmitting: false,
          account: account.copyWith(
            balance: account.balance - tx.amount,
            rewardPoints: account.rewardPoints + earnedPoints,
          ),
          transactions: [tx, ...state.transactions],
          lastCompletedTransaction: tx,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onBillPaid(
    WalletBillPaid event,
    Emitter<WalletState> emit,
  ) async {
    final account = state.account;
    if (account == null) return;

    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearLastTransaction: true,
      ),
    );
    try {
      final tx = await _repository.payMerchantBill(
        currentBalance: account.balance,
        bill: event.bill,
      );
      final updatedBills = state.bills
          .map(
            (b) => b.id == event.bill.id
                ? b.copyWith(isPaid: true, paidTransactionId: tx.id)
                : b,
          )
          .toList();
      final earnedPoints = (tx.amount / 25).floor();
      emit(
        state.copyWith(
          isSubmitting: false,
          account: account.copyWith(
            balance: account.balance - tx.amount,
            rewardPoints: account.rewardPoints + earnedPoints,
          ),
          transactions: [tx, ...state.transactions],
          bills: updatedBills,
          lastCompletedTransaction: tx,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onBalanceVisibilityToggled(
    WalletBalanceVisibilityToggled event,
    Emitter<WalletState> emit,
  ) {
    emit(state.copyWith(hideBalance: !state.hideBalance));
  }

  void _onFeedbackCleared(
    WalletFeedbackCleared event,
    Emitter<WalletState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearLastTransaction: true));
  }

  Future<void> _onResetRequested(
    WalletResetRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(
      state.copyWith(
        status: WalletStatus.loading,
        clearError: true,
        clearLastTransaction: true,
      ),
    );
    final snapshot = await _repository.fetchInitialSnapshot();
    emit(
      WalletState(
        status: WalletStatus.ready,
        account: snapshot.account,
        transactions: snapshot.transactions,
        bills: snapshot.bills,
      ),
    );
  }

  @override
  WalletState? fromJson(Map<String, dynamic> json) {
    try {
      return WalletState.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(WalletState state) {
    final serialized = state.toJson();
    return serialized.isEmpty ? null : serialized;
  }
}
