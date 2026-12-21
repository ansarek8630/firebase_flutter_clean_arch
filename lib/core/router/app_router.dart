import 'package:firebase_flutter_clean_arch/features/auth/presentation/pages/login.dart';
import 'package:firebase_flutter_clean_arch/features/auth/presentation/pages/register.dart';
import 'package:firebase_flutter_clean_arch/features/place_holder/home.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/Shell/presentation/pages/main_shell.dart';
import '../../features/invoice/presentation/screens/invoice_screen.dart';
import '../../features/masters/presentation/screens/masters_screen.dart';
import '../../features/report/presentation/screens/report_screen.dart';
import '../../features/splash/presentation/splash_page.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.splash,
  errorBuilder: (context, state) =>
      Scaffold(body: Center(child: Text('Page not found: ${state.uri}'))),

  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const RegisterPage(),
    ),

    StatefulShellRoute.indexedStack(
      builder: (_, __, shell) => MainShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.dashboard,
              builder: (_, __) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.invoice,
              builder: (_, __) => const InvoiceScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.masters,
              builder: (_, _) => const MastersScreen(),
              // routes: [
              //   GoRoute(
              //     path: AppRoutes.editProfile,
              //     name: AppRoutes.editProfileName,
              //     parentNavigatorKey: _rootNavigatorKey,
              //     builder: (context, state) {
              //       final profile = state.extra as ProfileEntity;
              //       return EditProfilePage(profile: profile);
              //     },
              //   ),
              // ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.report,
              builder: (_, __) => const ReportScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.placeHolder,
      builder: (context, state) => const HomePage(),
    ),
  ],
);
