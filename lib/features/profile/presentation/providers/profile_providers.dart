import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:firebase_flutter_clean_arch/core/providers/firebase_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/update_profile.dart';
import '../../domain/usecases/watch_profile.dart';

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>(
  (ref) => ProfileRemoteDataSourceImpl(ref.watch(firestoreProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(ref.watch(profileRemoteDataSourceProvider)),
);

final watchProfileProvider =
    Provider((ref) => WatchProfile(ref.watch(profileRepositoryProvider)));

final updateProfileProvider =
    Provider((ref) => UpdateProfile(ref.watch(profileRepositoryProvider)));

final profileProvider = StreamProvider.autoDispose<ProfileEntity>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();

  return ref.watch(watchProfileProvider)(uid).map(
        (either) => either.fold<ProfileEntity>(
          (failure) => throw failure,
          (profile) => profile,
        ),
      );
});