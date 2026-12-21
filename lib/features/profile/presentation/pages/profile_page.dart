import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:firebase_flutter_clean_arch/core/providers/firebase_providers.dart';
import 'package:firebase_flutter_clean_arch/features/auth/presentation/providers/auth_notifier.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../providers/profile_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final authEmail = ref.watch(firebaseAuthProvider).currentUser?.email ?? '';
    final logOutLoading = ref.watch(authNotifierProvider) is AuthLoading;

    ref.listen(authNotifierProvider, (_, next) {
      switch (next) {
        case AuthError(:final message):
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        case EmailNotVerified():
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Please verify your email before logging in.'),
              ),
            );
        case Unauthenticated():
          context.go(AppRoutes.login);
        default:
          break;
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: '$e',
          onRetry: () => ref.invalidate(profileProvider),
        ),
        data: (user) {
          final name = user.name.isEmpty ? 'No name set' : user.name;
          final email = user.email.isEmpty ? authEmail : user.email;
          final initial = user.name.isEmpty ? '?' : user.name[0].toUpperCase();
          final bytes = user.photoBytes;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundImage: bytes != null ? MemoryImage(bytes) : null,
                  child: bytes != null
                      ? null
                      : Text(
                          initial,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Center(child: Text(email)),
              const SizedBox(height: 32),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit profile'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      context.pushNamed(AppRoutes.editProfile, extra: user),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: logOutLoading
                    ? null
                    : () => ref.read(authNotifierProvider.notifier).signOut(),
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
              ),
            ],
          );
        },
      ),
    );
  }
}
