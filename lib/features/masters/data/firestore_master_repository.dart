import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/entities.dart';
import '../domain/repositories/master_repository.dart';

class FirestoreMasterRepository<T extends Master>
    implements MasterRepository<T> {
  FirestoreMasterRepository(this._col, this._fromMap, this._toMap);

  final CollectionReference<Map<String, dynamic>> _col;
  final T Function(String code, Map<String, dynamic> map) _fromMap;
  final Map<String, dynamic> Function(T value) _toMap;

  @override
  Stream<List<T>> watchAll() => _col
      .orderBy(FieldPath.documentId)
      .snapshots()
      .map((s) => s.docs.map((d) => _fromMap(d.id, d.data())).toList());

  @override
  Future<T?> findByCode(String code) async {
    final doc = await _col.doc(code).get();
    return doc.exists ? _fromMap(doc.id, doc.data()!) : null;
  }

  @override
  Future<void> save(T value, {required bool isNew}) async {
    final ref = _col.doc(value.code);
    if (!isNew) return ref.set(_toMap(value));
    final created = await _col.firestore.runTransaction((tx) async {
      if ((await tx.get(ref)).exists) return false;
      tx.set(ref, _toMap(value));
      return true;
    });
    if (!created) throw DuplicateCode(value.code);
  }

  @override
  Future<void> delete(String code) => _col.doc(code).delete();
}

Item itemFromMap(String code, Map<String, dynamic> m) => Item(
  code: code,
  description: m['description'] ?? '',
  unit: m['unit'] ?? 'PCS',
  cost: (m['cost'] as num?)?.toDouble() ?? 0,
  price: (m['price'] as num?)?.toDouble() ?? 0,
  brand: m['brand'] ?? '',
  supplier: m['supplier'] ?? '',
  photo: m['photo'],
  stockTracked: m['stockTracked'] == true,
  stockOnHand: (m['stockOnHand'] as num?)?.toDouble() ?? 0,
  reorderLevel: (m['reorderLevel'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> itemToMap(Item i) => {
  'description': i.description,
  'unit': i.unit,
  'cost': i.cost,
  'price': i.price,
  'brand': i.brand,
  'supplier': i.supplier,
  'photo': i.photo,
  'stockTracked': i.stockTracked,
  'stockOnHand': i.stockOnHand,
  'reorderLevel': i.reorderLevel,
};

Customer customerFromMap(String code, Map<String, dynamic> m) => Customer(
  code: code,
  name: m['name'] ?? '',
  category: m['category'] ?? 'Wholesale',
  address: m['address'] ?? '',
  mobile: m['mobile'] ?? '',
  email: m['email'] ?? '',
);

Map<String, dynamic> customerToMap(Customer c) => {
  'name': c.name,
  'category': c.category,
  'address': c.address,
  'mobile': c.mobile,
  'email': c.email,
};
