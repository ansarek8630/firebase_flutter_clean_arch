import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import 'profile_providers.dart';

class ProfileNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> save({
    required String name,
    required String mobileNumber,
    File? image,
  }) async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return false;

    state = const AsyncLoading();
    final result = await ref.read(updateProfileProvider)(
      uid,
      name: name,
      mobileNumber: mobileNumber,
      image: image,
    );

    return result.fold<bool>(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }
}

final profileNotifierProvider = AsyncNotifierProvider<ProfileNotifier, void>(
  ProfileNotifier.new,
);
