import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/firebase_providers.dart';
import '../../data/firestore_master_repository.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/master_repository.dart';
import '../../domain/usecases/delete_master.dart';
import '../../domain/usecases/save_master.dart';
import '../../domain/usecases/watch_masters.dart';

final itemRepositoryProvider = Provider<MasterRepository<Item>>(
  (ref) => FirestoreMasterRepository(
    ref.watch(firestoreProvider).collection('item-master'),
    itemFromMap,
    itemToMap,
  ),
);

final customerRepositoryProvider = Provider<MasterRepository<Customer>>(
  (ref) => FirestoreMasterRepository(
    ref.watch(firestoreProvider).collection('customer-master'),
    customerFromMap,
    customerToMap,
  ),
);

final watchItemsProvider = Provider(
  (ref) => WatchMasters(ref.watch(itemRepositoryProvider)),
);
final watchCustomersProvider = Provider(
  (ref) => WatchMasters(ref.watch(customerRepositoryProvider)),
);
final saveItemProvider = Provider(
  (ref) => SaveMaster(ref.watch(itemRepositoryProvider)),
);
final saveCustomerProvider = Provider(
  (ref) => SaveMaster(ref.watch(customerRepositoryProvider)),
);
final deleteItemProvider = Provider(
  (ref) => DeleteMaster(ref.watch(itemRepositoryProvider)),
);
final deleteCustomerProvider = Provider(
  (ref) => DeleteMaster(ref.watch(customerRepositoryProvider)),
);

final itemsProvider = StreamProvider((ref) => ref.watch(watchItemsProvider)());

final customersProvider = StreamProvider(
  (ref) => ref.watch(watchCustomersProvider)(),
);
