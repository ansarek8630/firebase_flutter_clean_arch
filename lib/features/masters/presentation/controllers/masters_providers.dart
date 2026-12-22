import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firestore_master_repository.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/master_repository.dart';

final itemRepositoryProvider = Provider<MasterRepository<Item>>((ref) =>
    FirestoreMasterRepository(
        FirebaseFirestore.instance.collection('item-master'), itemFromMap, itemToMap));

final customerRepositoryProvider = Provider<MasterRepository<Customer>>((ref) =>
    FirestoreMasterRepository(FirebaseFirestore.instance.collection('customer-master'),
        customerFromMap, customerToMap));

final itemsProvider =
    StreamProvider((ref) => ref.watch(itemRepositoryProvider).watchAll());

final customersProvider =
    StreamProvider((ref) => ref.watch(customerRepositoryProvider).watchAll());
