import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_flutter_clean_arch/core/error/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Stream<List<ProductModel>> watchProducts(String uid);
  Future<void> addProduct(String uid, ProductModel product);
  Future<void> updateProduct(String uid, ProductModel product);
  Future<void> deleteProduct(String uid, String productId);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final FirebaseFirestore firestore;
  ProductRemoteDataSourceImpl(this.firestore);

  CollectionReference<Map<String, dynamic>> _products(String uid) =>
      firestore.collection('users').doc(uid).collection('products');

  @override
  Stream<List<ProductModel>> watchProducts(String uid) async* {
    try {
      final stream = _products(uid).orderBy('name').snapshots();
      await for (final snapshot in stream) {
        yield snapshot.docs.map(ProductModel.fromFirebase).toList();
      }
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to load products');
    }
  }

  @override
  Future<void> addProduct(String uid, ProductModel product) async {
    try {
      await _products(uid).add(product.toMap());
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not add product');
    }
  }

  @override
  Future<void> updateProduct(String uid, ProductModel product) async {
    try {
      await _products(uid).doc(product.id).update(product.toMap());
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not update product');
    }
  }

  @override
  Future<void> deleteProduct(String uid, String productId) async {
    try {
      await _products(uid).doc(productId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not delete product');
    }
  }
}