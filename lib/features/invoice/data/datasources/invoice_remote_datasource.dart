import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/invoice_numbering.dart';
import '../models/invoice_model.dart';

abstract class InvoiceRemoteDataSource {
  Stream<List<InvoiceSummaryModel>> watchInvoices();
  Stream<List<CustomerLookupModel>> watchCustomers();
  Stream<List<ItemLookupModel>> watchItems();
  Future<InvoiceModel> getInvoice(String type, String number);
  Future<String> peekNextNumber(int year);
  Future<InvoiceModel> saveInvoice(Invoice invoice, {Invoice? original});
  Future<void> deleteInvoice(Invoice invoice);
}

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  final FirebaseFirestore firestore;
  InvoiceRemoteDataSourceImpl(this.firestore);

  CollectionReference<Map<String, dynamic>> get _headers =>
      firestore.collection('sales_headers');
  CollectionReference<Map<String, dynamic>> get _details =>
      firestore.collection('sales_details');

  int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _detailDocs(
    String type,
    String number,
  ) async {
    final snap = await _details
        .where('invoiceType', isEqualTo: type)
        .where('invoiceNumber', isEqualTo: number)
        .get();
    final docs = [...snap.docs];
    docs.sort((a, b) {
      final byLine = _int(
        a.data()['lineNo'],
      ).compareTo(_int(b.data()['lineNo']));
      return byLine != 0 ? byLine : a.id.compareTo(b.id);
    });
    return docs;
  }

  Future<DocumentReference<Map<String, dynamic>>?> _headerRef(
    String type,
    String number,
  ) async {
    final snap = await _headers
        .where('invoiceType', isEqualTo: type)
        .where('invoiceNumber', isEqualTo: number)
        .limit(1)
        .get();
    return snap.docs.isEmpty ? null : snap.docs.first.reference;
  }

  @override
  Stream<List<InvoiceSummaryModel>> watchInvoices() async* {
    try {
      await for (final snap in _headers.snapshots()) {
        final list =
            snap.docs.map((d) => InvoiceSummaryModel.fromMap(d.data())).toList()
              ..sort((a, b) {
                final byDate = a.date.compareTo(b.date);
                return byDate != 0 ? byDate : a.number.compareTo(b.number);
              });
        yield list;
      }
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to load invoices');
    }
  }

  @override
  Stream<List<CustomerLookupModel>> watchCustomers() async* {
    try {
      await for (final snap
          in firestore.collection('customer-master').snapshots()) {
        final list =
            snap.docs
                .map((d) => CustomerLookupModel.fromMap(d.data(), d.id))
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        yield list;
      }
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to load customers');
    }
  }

  @override
  Stream<List<ItemLookupModel>> watchItems() async* {
    try {
      await for (final snap
          in firestore.collection('item-master').snapshots()) {
        final list =
            snap.docs
                .map((d) => ItemLookupModel.fromMap(d.data(), d.id))
                .toList()
              ..sort((a, b) => a.code.compareTo(b.code));
        yield list;
      }
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to load items');
    }
  }

  @override
  Future<InvoiceModel> getInvoice(String type, String number) async {
    try {
      final headerSnap = await _headers
          .where('invoiceType', isEqualTo: type)
          .where('invoiceNumber', isEqualTo: number)
          .limit(1)
          .get();
      if (headerSnap.docs.isEmpty) throw ServerException('Invoice not found');

      final docs = await _detailDocs(type, number);
      return InvoiceModel.fromFirestore(headerSnap.docs.first.data(), [
        for (final d in docs) d.data(),
      ]);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to load invoice');
    }
  }

  @override
  Future<String> peekNextNumber(int year) async {
    try {
      final doc = await firestore.collection('counters').doc('invoice').get();
      final next = ((doc.data()?['last'] as num?)?.toInt() ?? 0) + 1;
      return InvoiceNumbering.format(year, next);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not read invoice counter');
    }
  }

  @override
  Future<InvoiceModel> saveInvoice(Invoice invoice, {Invoice? original}) async {
    try {
      // Queries are not allowed inside a transaction, so find old docs first.
      final oldHeader = original == null
          ? null
          : await _headerRef(original.type, original.number);
      final oldDetails = original == null
          ? <DocumentReference<Map<String, dynamic>>>[]
          : [
              for (final d in await _detailDocs(original.type, original.number))
                d.reference,
            ];

      final counterRef = firestore.collection('counters').doc('invoice');

      return await firestore.runTransaction<InvoiceModel>((tx) async {
        var saved = invoice;

        if (original == null) {
          final counter = await tx.get(counterRef);
          final next = ((counter.data()?['last'] as num?)?.toInt() ?? 0) + 1;
          saved = invoice.copyWith(
            number: InvoiceNumbering.format(invoice.date.year, next),
          );
          tx.set(counterRef, {'last': next});
        }

        final headerRef = _headers.doc(saved.key);
        if (oldHeader != null && oldHeader.path != headerRef.path) {
          tx.delete(oldHeader);
        }
        for (final ref in oldDetails) {
          tx.delete(ref);
        }

        tx.set(headerRef, InvoiceModel.headerMap(saved));
        for (var i = 0; i < saved.lines.length; i++) {
          tx.set(
            _details.doc('${saved.key}-$i'),
            InvoiceModel.detailMap(saved, saved.lines[i], i),
          );
        }
        return InvoiceModel.fromInvoice(saved);
      });
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not save invoice');
    }
  }

  @override
  Future<void> deleteInvoice(Invoice invoice) async {
    try {
      final batch = firestore.batch();
      final header = await _headerRef(invoice.type, invoice.number);
      if (header != null) batch.delete(header);
      for (final d in await _detailDocs(invoice.type, invoice.number)) {
        batch.delete(d.reference);
      }
      await batch.commit();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not delete invoice');
    }
  }
}
