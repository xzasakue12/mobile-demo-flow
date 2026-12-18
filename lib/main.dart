import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/wallet/bloc/wallet_bloc.dart';
import 'features/wallet/bloc/wallet_event.dart';
import 'features/wallet/presentation/inspector/bloc_inspector.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorageDirectory.web
        : HydratedStorageDirectory(
            (await getApplicationDocumentsDirectory()).path,
          ),
  );

  // Feeds the desktop "Live Bloc Inspector" panel. Not set in tests.
  Bloc.observer = const InspectorBlocObserver();

  setupDependencies();
  runApp(const PayFlowApp());
}

class PayFlowApp extends StatefulWidget {
  const PayFlowApp({super.key});

  @override
  State<PayFlowApp> createState() => _PayFlowAppState();
}

class _PayFlowAppState extends State<PayFlowApp> {
  late final _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WalletBloc>(
      create: (_) => getIt<WalletBloc>()..add(const WalletStarted()),
      child: MaterialApp.router(
        title: 'PayFlow — Flutter E-Wallet Demo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme(),
        routerConfig: _router,
      ),
    );
  }
}
