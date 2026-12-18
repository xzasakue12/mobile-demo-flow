import 'package:flutter_ewallet_demo/features/wallet/bloc/wallet_event.dart';
import 'package:flutter_ewallet_demo/features/wallet/bloc/wallet_state.dart';
import 'package:flutter_ewallet_demo/features/wallet/presentation/inspector/bloc_inspector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final inspector = BlocInspector.instance;

  setUp(inspector.clear);

  test('describes events with readable names (not minified runtimeType)', () {
    final (name, detail, repo) = BlocInspector.describe(
      const WalletTopUpRequested(amount: 500, sourceChannel: 'PromptPay'),
    );
    expect(name, 'WalletTopUpRequested');
    expect(detail, '฿500.00 via PromptPay');
    expect(repo, isTrue);

    final (toggle, _, toggleRepo) = BlocInspector.describe(
      const WalletBalanceVisibilityToggled(),
    );
    expect(toggle, 'WalletBalanceVisibilityToggled');
    expect(toggleRepo, isFalse);
  });

  test('keeps newest first, attaches resulting state, caps the list', () {
    for (var i = 0; i < BlocInspector.maxEntries + 3; i++) {
      inspector.recordEvent(const WalletFeedbackCleared());
    }
    inspector.recordEvent(const WalletStarted());
    inspector.recordState(const WalletState());

    final entries = inspector.entries.value;
    expect(entries, hasLength(BlocInspector.maxEntries));
    expect(entries.first.event, 'WalletStarted');
    expect(entries.first.result, isNotNull);
    expect(entries[1].result, isNull);
  });
}
