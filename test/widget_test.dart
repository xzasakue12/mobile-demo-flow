import 'package:flutter/material.dart';
import 'package:flutter_ewallet_demo/core/di/injection.dart';
import 'package:flutter_ewallet_demo/data/repositories/mock_wallet_repository.dart';
import 'package:flutter_ewallet_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements Storage {}

void main() {
  setUp(() {
    final storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    setupDependencies(
      repositoryOverride: MockWalletRepository(simulatedDelay: Duration.zero),
    );
  });

  testWidgets('PayFlowApp renders seeded wallet balance and quick actions', (
    tester,
  ) async {
    await tester.pumpWidget(const PayFlowApp());
    await tester.pumpAndSettle();

    expect(find.text('PayFlow'), findsOneWidget);
    expect(find.text('฿12,450.00'), findsOneWidget);
    expect(find.text('Top-Up'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);
    expect(find.text('QR Pay'), findsOneWidget);
    expect(find.text('Bills'), findsOneWidget);

    // Toggle balance visibility
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pumpAndSettle();
    expect(find.text('฿ ••••••••'), findsOneWidget);
  });
}
