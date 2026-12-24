import 'dart:async';

import 'package:firebase_flutter_clean_arch/core/router/app_routes.dart';
import 'package:firebase_flutter_clean_arch/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_logo.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  Timer? _minSplashTimer;
  bool _minSplashElapsed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _minSplashTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      _minSplashElapsed = true;
      _tryNavigate();
    });
  }

  @override
  void dispose() {
    _minSplashTimer?.cancel();
    super.dispose();
  }

  void _tryNavigate() {
    if (_navigated || !_minSplashElapsed || !mounted) return;

    final authState = ref.read(authStateProvider);

    authState.when(
      data: (user) {
        _navigated = true;
        context.go(user == null ? AppRoutes.login : AppRoutes.dashboard);
      },
      loading: () {},
      error: (error, stackTrace) {
        _navigated = true;
        context.go(AppRoutes.login);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    ref.listen(authStateProvider, (previous, next) {
      if (next is AsyncData || next is AsyncError) {
        _tryNavigate();
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const AppLogo(size: 96),
              const SizedBox(height: 20),
              Text(
                'Stack Wave SMS',
                style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Mobile sales invoicing, inventory masters,\nand live gross profit analytics.',
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: AppColors.muted),
              ),
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(seconds: 2),
                builder: (_, v, _) => AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Preparing workspace',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text('${(v * 100).round()}%'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: v,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
