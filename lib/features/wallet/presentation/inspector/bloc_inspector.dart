import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../bloc/wallet_event.dart';
import '../../bloc/wallet_state.dart';

/// One row in the live inspector: an event and the state it produced.
@immutable
class InspectorEntry {
  const InspectorEntry({
    required this.id,
    required this.time,
    required this.event,
    required this.detail,
    required this.usesRepository,
    this.result,
  });

  final int id;
  final DateTime time;
  final String event;
  final String detail;
  final bool usesRepository;
  final String? result;

  InspectorEntry withResult(String value) => InspectorEntry(
    id: id,
    time: time,
    event: event,
    detail: detail,
    usesRepository: usesRepository,
    result: value,
  );
}

/// Keeps the last few WalletBloc events for the desktop showcase panel.
///
/// Names are written out by hand on purpose: `runtimeType.toString()` is
/// minified in release web builds.
class BlocInspector {
  BlocInspector._();

  static final BlocInspector instance = BlocInspector._();

  static const int maxEntries = 7;

  final ValueNotifier<List<InspectorEntry>> entries =
      ValueNotifier<List<InspectorEntry>>(const []);

  int _nextId = 0;

  /// [current] is the bloc state when the event arrives. A WalletStarted on
  /// an already restored wallet is a no-op in the bloc, so it is shown as a
  /// HydratedStorage restore instead of a repository load.
  void recordEvent(WalletEvent event, {WalletState? current}) {
    var (name, detail, repo) = describe(event);
    String? result;
    if (event is WalletStarted &&
        current != null &&
        current.status == WalletStatus.ready &&
        current.account != null) {
      detail = 'restored from HydratedStorage';
      repo = false;
      result = summarize(current);
    }
    final entry = InspectorEntry(
      id: _nextId++,
      time: DateTime.now(),
      event: name,
      detail: detail,
      usesRepository: repo,
      result: result,
    );
    final list = [entry, ...entries.value];
    entries.value = list.take(maxEntries).toList(growable: false);
  }

  void recordState(WalletState state) {
    final list = entries.value;
    if (list.isEmpty) return;
    entries.value = [list.first.withResult(summarize(state)), ...list.skip(1)];
  }

  @visibleForTesting
  void clear() {
    entries.value = const [];
    _nextId = 0;
  }

  /// (event name, short detail, whether it calls the mock repository)
  static (String, String, bool) describe(WalletEvent event) {
    String thb(double v) => CurrencyFormatter.formatThb(v);
    return switch (event) {
      WalletStarted() => ('WalletStarted', 'load seeded wallet', true),
      WalletTopUpRequested(:final amount, :final sourceChannel) => (
        'WalletTopUpRequested',
        '${thb(amount)} via $sourceChannel',
        true,
      ),
      WalletTransferRequested(:final amount, :final recipientName) => (
        'WalletTransferRequested',
        '${thb(amount)} to $recipientName',
        true,
      ),
      WalletQrPaymentRequested(:final amount, :final merchantName) => (
        'WalletQrPaymentRequested',
        '${thb(amount)} at $merchantName',
        true,
      ),
      WalletBillPaid(:final bill) => (
        'WalletBillPaid',
        '${thb(bill.amount)} ${bill.merchantName}',
        true,
      ),
      WalletBalanceVisibilityToggled() => (
        'WalletBalanceVisibilityToggled',
        'UI-only state',
        false,
      ),
      WalletFeedbackCleared() => (
        'WalletFeedbackCleared',
        'clear one-shot feedback',
        false,
      ),
      WalletResetRequested() => ('WalletResetRequested', 'restore seed', true),
    };
  }

  static String summarize(WalletState s) {
    if (s.errorMessage != null) return 'error: ${s.errorMessage}';
    if (s.isSubmitting) return 'submitting…';
    final account = s.account;
    if (s.status != WalletStatus.ready || account == null) return s.status.name;
    final balance = s.hideBalance
        ? 'balance hidden'
        : CurrencyFormatter.formatThb(account.balance);
    return 'ready · $balance · ${s.transactions.length} tx';
  }
}

/// Feeds [BlocInspector]. Installed in `main()` only, so tests stay quiet.
class InspectorBlocObserver extends BlocObserver {
  const InspectorBlocObserver();

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (event is WalletEvent) {
      final state = bloc.state;
      BlocInspector.instance.recordEvent(
        event,
        current: state is WalletState ? state : null,
      );
    }
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    final next = change.nextState;
    if (next is WalletState) BlocInspector.instance.recordState(next);
  }
}
