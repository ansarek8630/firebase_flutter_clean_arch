import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:firebase_flutter_clean_arch/core/providers/firebase_providers.dart';
import 'package:firebase_flutter_clean_arch/features/auth/presentation/providers/auth_notifier.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_async_view.dart';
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
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Profile')),
      body: AppAsyncView(
        value: profile,
        onRetry: () => ref.invalidate(profileProvider),
        data: (user) {
          final name = user.name.isEmpty ? 'No name set' : user.name;
          final email = user.email.isEmpty ? authEmail : user.email;
          final initial = user.name.trim().isEmpty
              ? 'U'
              : user.name.trim()[0].toUpperCase();
          final bytes = user.photoBytes;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppCard(
                    color: AppColors.primary,
                    padding: 20,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.white,
                          foregroundImage: bytes == null
                              ? null
                              : MemoryImage(bytes),
                          child: bytes == null
                              ? Text(
                                  initial,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PROFILE',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              if (email.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    padding: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                          child: Text(
                            'Account details',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        ListTile(
                          leading: const Icon(
                            Icons.person_outline,
                            color: AppColors.primary,
                          ),
                          title: const Text('Name'),
                          subtitle: Text(name),
                        ),
                        const Divider(height: 1, indent: 64),
                        ListTile(
                          leading: const Icon(
                            Icons.phone_outlined,
                            color: AppColors.primary,
                          ),
                          title: const Text('Mobile number'),
                          subtitle: Text(
                            user.mobileNumber.isEmpty
                                ? 'No mobile number added'
                                : user.mobileNumber,
                          ),
                        ),
                        const Divider(height: 1, indent: 64),
                        ListTile(
                          leading: const Icon(
                            Icons.email_outlined,
                            color: AppColors.primary,
                          ),
                          title: const Text('Email address'),
                          subtitle: Text(
                            email.isEmpty ? 'No email available' : email,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    padding: 4,
                    child: ListTile(
                      leading: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.primary,
                      ),
                      title: const Text('Edit profile'),
                      subtitle: const Text(
                        'Update your name, mobile number, or photo',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          context.pushNamed(AppRoutes.editProfile, extra: user),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52,
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        backgroundColor: AppColors.dangerBg,
                      ),
                      onPressed: logOutLoading
                          ? null
                          : () => ref
                                .read(authNotifierProvider.notifier)
                                .signOut(),
                      icon: logOutLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.logout),
                      label: Text(logOutLoading ? 'Logging out...' : 'Log out'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
