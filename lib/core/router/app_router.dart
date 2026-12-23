import 'dart:async';

import 'package:firebase_flutter_clean_arch/features/auth/presentation/pages/login.dart';
import 'package:firebase_flutter_clean_arch/features/auth/presentation/pages/register.dart';
import 'package:firebase_flutter_clean_arch/features/place_holder/presentation/pages/placeholder_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/Shell/presentation/pages/main_shell.dart';
import '../../features/invoice/presentation/screens/invoice_screen.dart';
import '../../features/masters/presentation/screens/masters_screen.dart';
import '../../features/profile/domain/entities/profile_entity.dart';
import '../../features/profile/presentation/pages/edit_profile.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/report/presentation/screens/report_screen.dart';
import '../../features/splash/presentation/splash_page.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

class _AuthRouterRefresh extends ChangeNotifier {
  _AuthRouterRefresh() {
    _subscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      isReady = true;
      isAuthenticated = user != null;
      notifyListeners();
    });
  }

  late final StreamSubscription<User?> _subscription;
  bool isReady = false;
  bool isAuthenticated = false;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final _authRouterRefresh = _AuthRouterRefresh();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.splash,
  refreshListenable: _authRouterRefresh,
  redirect: (context, state) {
    final location = state.matchedLocation;
    if (!_authRouterRefresh.isReady) {
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    }

    if (!_authRouterRefresh.isAuthenticated &&
        location != AppRoutes.login &&
        location != AppRoutes.register &&
        location != AppRoutes.splash) {
      return AppRoutes.login;
    }
    return null;
  },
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
    GoRoute(
      path: AppRoutes.profile,
      name: AppRoutes.profile,
      builder: (context, state) => const ProfilePage(),
      routes: [
        GoRoute(
          path: AppRoutes.editProfile,
          name: AppRoutes.editProfileName,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) =>
              EditProfilePage(profile: state.extra! as ProfileEntity),
        ),
      ],
    ),

    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => MainShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.dashboard,
              builder: (_, _) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.invoice,
              builder: (_, _) => const InvoiceScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.masters,
              builder: (_, _) => const MastersScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.report,
              builder: (_, _) => const ReportScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.placeHolder,
      builder: (context, state) => const PlaceholderPage(),
    ),
  ],
);
