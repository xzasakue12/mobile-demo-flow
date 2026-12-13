import 'package:go_router/go_router.dart';
import '../../features/wallet/presentation/pages/bills_page.dart';
import '../../features/wallet/presentation/pages/history_page.dart';
import '../../features/wallet/presentation/pages/home_page.dart';
import '../../features/wallet/presentation/pages/qr_pay_page.dart';
import '../../features/wallet/presentation/pages/slip_page.dart';
import '../../features/wallet/presentation/pages/top_up_page.dart';
import '../../features/wallet/presentation/pages/transfer_page.dart';
import '../../features/wallet/presentation/widgets/mobile_showcase_shell.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => MobileShowcaseShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/topup',
            builder: (context, state) => const TopUpPage(),
          ),
          GoRoute(
            path: '/transfer',
            builder: (context, state) => const TransferPage(),
          ),
          GoRoute(
            path: '/qr',
            builder: (context, state) => const QrPayPage(),
          ),
          GoRoute(
            path: '/bills',
            builder: (context, state) => const BillsPage(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryPage(),
          ),
          GoRoute(
            path: '/slip/:id',
            builder: (context, state) => SlipPage(
              transactionId: state.pathParameters['id'] ?? '',
            ),
          ),
        ],
      ),
    ],
  );
}
