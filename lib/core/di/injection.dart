import 'package:get_it/get_it.dart';
import '../../data/repositories/mock_wallet_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../features/wallet/bloc/wallet_bloc.dart';

final GetIt getIt = GetIt.instance;

void setupDependencies({WalletRepository? repositoryOverride}) {
  if (getIt.isRegistered<WalletRepository>()) {
    getIt.unregister<WalletRepository>();
  }
  if (getIt.isRegistered<WalletBloc>()) {
    getIt.unregister<WalletBloc>();
  }

  getIt.registerLazySingleton<WalletRepository>(
    () => repositoryOverride ?? MockWalletRepository(),
  );

  getIt.registerFactory<WalletBloc>(
    () => WalletBloc(repository: getIt<WalletRepository>()),
  );
}
