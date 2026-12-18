import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../features/wallet/presentation/pages/bills_page.dart';
import '../../features/wallet/presentation/pages/history_page.dart';
import '../../features/wallet/presentation/pages/home_page.dart';
import '../../features/wallet/presentation/pages/qr_pay_page.dart';
import '../../features/wallet/presentation/pages/slip_page.dart';
import '../../features/wallet/presentation/pages/top_up_page.dart';
import '../../features/wallet/presentation/pages/transfer_page.dart';
import '../../features/wallet/presentation/widgets/mobile_showcase_shell.dart';
import '../motion/motion.dart';

GoRouter createAppRouter() {
  GoRoute page(String path, Widget child) => GoRoute(
    path: path,
    pageBuilder: (context, state) => fadeSlidePage(state: state, child: child),
  );

  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        // The shell has its own Navigator, which needs its own HeroController
        // for the transaction icon -> slip header Hero to fly.
        observers: [HeroController()],
        builder: (context, state, child) =>
            MobileShowcaseShell(location: state.uri.path, child: child),
        routes: [
          page('/', const HomePage()),
          page('/topup', const TopUpPage()),
          page('/transfer', const TransferPage()),
          page('/qr', const QrPayPage()),
          page('/bills', const BillsPage()),
          page('/history', const HistoryPage()),
          GoRoute(
            path: '/slip/:id',
            pageBuilder: (context, state) => fadeSlidePage(
              state: state,
              child: SlipPage(
                transactionId: state.pathParameters['id'] ?? '',
                celebrate: state.uri.queryParameters['fresh'] == '1',
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
