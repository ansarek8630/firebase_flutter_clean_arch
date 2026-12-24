import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/invoice_numbering.dart';
import 'invoice_local_datasource.dart';
import '../models/invoice_model.dart';

abstract class InvoiceRemoteDataSource {
  Stream<List<InvoiceSummaryModel>> watchInvoices();
  Stream<List<CustomerLookupModel>> watchCustomers();
  Stream<List<ItemLookupModel>> watchItems();
  Future<InvoiceModel> getInvoice(String type, String number);
  Future<String> peekNextNumber(int year);
  Future<InvoiceModel> saveInvoice(Invoice invoice, {Invoice? original});
  Future<InvoiceModel> recordPayment(
    Invoice invoice,
    double amount,
    String method,
  );
  Future<void> deleteInvoice(Invoice invoice);
}

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  final FirebaseFirestore firestore;
  final InvoiceLocalDataSource local;
  InvoiceRemoteDataSourceImpl(this.firestore, this.local);

  CollectionReference<Map<String, dynamic>> get _headers =>
      firestore.collection('sales_headers');
  CollectionReference<Map<String, dynamic>> get _details =>
      firestore.collection('sales_details');

  int _int(Object? v) => (v as num?)?.toInt() ?? 0;
  double _double(Object? v) => (v as num?)?.toDouble() ?? 0;

  Map<String, double> _readStockEffects(Object? value) {
    if (value is! Map) return const {};
    return {
      for (final entry in value.entries)
        if (entry.key is String && entry.value is num)
          entry.key as String: (entry.value as num).toDouble(),
    };
  }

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
    final cached = local.readSummaries();
    if (cached.isNotEmpty) yield cached;
    try {
      await for (final snap in _headers.snapshots()) {
        final list =
            snap.docs.map((d) => InvoiceSummaryModel.fromMap(d.data())).toList()
              ..sort((a, b) {
                final byDate = a.date.compareTo(b.date);
                return byDate != 0 ? byDate : a.number.compareTo(b.number);
              });
        await local.cacheSummaries(list);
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
      final cached = local.readInvoice(type, number);
      if (cached != null) return cached;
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

      final saved = await firestore.runTransaction<InvoiceModel>((tx) async {
        var saved = invoice;
        int? nextCounter;

        if (original == null) {
          final counter = await tx.get(counterRef);
          final next = ((counter.data()?['last'] as num?)?.toInt() ?? 0) + 1;
          nextCounter = next;
          saved = invoice.copyWith(
            number: InvoiceNumbering.format(invoice.date.year, next),
          );
        }

        final oldHeaderData = oldHeader == null
            ? null
            : (await tx.get(oldHeader)).data();
        final oldEffects = _readStockEffects(oldHeaderData?['stockEffects']);
        final itemCodes = <String>{
          ...oldEffects.keys,
          for (final line in saved.lines)
            if (line.itemCode.isNotEmpty) line.itemCode,
        };
        final itemRefs = {
          for (final code in itemCodes)
            code: firestore.collection('item-master').doc(code),
        };
        final itemData = <String, Map<String, dynamic>?>{};
        for (final entry in itemRefs.entries) {
          itemData[entry.key] = (await tx.get(entry.value)).data();
        }

        final newEffects = <String, double>{};
        if (saved.type != 'Quotation') {
          for (final line in saved.lines) {
            if (line.itemCode.isEmpty ||
                itemData[line.itemCode]?['stockTracked'] != true) {
              continue;
            }
            newEffects.update(
              line.itemCode,
              (quantity) => quantity - line.qty,
              ifAbsent: () => -line.qty,
            );
          }
        }
        for (final code in itemCodes) {
          final oldEffect = oldEffects[code] ?? 0;
          final newEffect = newEffects[code] ?? 0;
          final adjustment = newEffect - oldEffect;
          if (adjustment == 0) continue;

          final data = itemData[code];
          if (data == null) {
            throw ServerException('Inventory item $code no longer exists');
          }
          final currentStock = _double(data['stockOnHand']);
          final nextStock = currentStock + adjustment;
          if (nextStock < 0) {
            throw ServerException('Insufficient stock for item $code');
          }
          tx.update(itemRefs[code]!, {'stockOnHand': nextStock});
        }

        if (nextCounter != null) tx.set(counterRef, {'last': nextCounter});
        final headerRef = _headers.doc(saved.key);
        if (oldHeader != null && oldHeader.path != headerRef.path) {
          tx.delete(oldHeader);
        }
        for (final ref in oldDetails) {
          tx.delete(ref);
        }

        tx.set(headerRef, {
          ...InvoiceModel.headerMap(saved),
          'stockEffects': newEffects,
        });
        for (var i = 0; i < saved.lines.length; i++) {
          tx.set(
            _details.doc('${saved.key}-$i'),
            InvoiceModel.detailMap(saved, saved.lines[i], i),
          );
        }
        return InvoiceModel.fromInvoice(saved);
      });
      await local.cacheInvoice(saved);
      return saved;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not save invoice');
    }
  }

  @override
  Future<InvoiceModel> recordPayment(
    Invoice invoice,
    double amount,
    String method,
  ) async {
    try {
      if (amount <= 0 || !amount.isFinite) {
        throw ServerException('Payment amount must be greater than zero');
      }
      if (invoice.type == 'Quotation') {
        throw ServerException('Quotations cannot receive payments');
      }

      final header = await _headerRef(invoice.type, invoice.number);
      if (header == null) throw ServerException('Invoice not found');
      final paymentRef = firestore.collection('sales_payments').doc();
      final updated = await firestore.runTransaction<InvoiceModel>((tx) async {
        final snapshot = await tx.get(header);
        final data = snapshot.data();
        if (data == null) throw ServerException('Invoice not found');

        final paid = (data['paidAmount'] as num?)?.toDouble() ?? 0;
        final total = (data['total'] as num?)?.toDouble() ?? invoice.total;
        final balance = (total - paid).clamp(0, double.infinity).toDouble();
        if (amount > balance) {
          throw ServerException('Payment exceeds the outstanding balance');
        }

        final updatedPaid = paid + amount;
        tx.update(header, {'paidAmount': updatedPaid});
        tx.set(paymentRef, {
          'invoiceType': invoice.type,
          'invoiceNumber': invoice.number,
          'amount': amount,
          'method': method,
          'recordedAt': FieldValue.serverTimestamp(),
        });
        return InvoiceModel.fromInvoice(
          invoice.copyWith(paidAmount: updatedPaid),
        );
      });
      await local.cacheInvoice(updated);
      return updated;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not record payment');
    }
  }

  @override
  Future<void> deleteInvoice(Invoice invoice) async {
    try {
      final header = await _headerRef(invoice.type, invoice.number);
      final details = await _detailDocs(invoice.type, invoice.number);
      if (header == null) {
        await local.removeInvoice(invoice.type, invoice.number);
        return;
      }

      await firestore.runTransaction<void>((tx) async {
        final headerSnapshot = await tx.get(header);
        final headerData = headerSnapshot.data();
        if (headerData == null) return;
        if (_double(headerData['paidAmount']) > 0) {
          throw ServerException(
            'Invoices with recorded payments cannot be deleted',
          );
        }

        final effects = _readStockEffects(headerData['stockEffects']);
        final itemRefs = {
          for (final code in effects.keys)
            code: firestore.collection('item-master').doc(code),
        };
        final itemData = <String, Map<String, dynamic>?>{};
        for (final entry in itemRefs.entries) {
          itemData[entry.key] = (await tx.get(entry.value)).data();
        }

        for (final entry in effects.entries) {
          final data = itemData[entry.key];
          if (data == null) {
            throw ServerException(
              'Inventory item ${entry.key} no longer exists; invoice cannot be deleted',
            );
          }
          tx.update(itemRefs[entry.key]!, {
            'stockOnHand': _double(data['stockOnHand']) - entry.value,
          });
        }
        tx.delete(header);
        for (final detail in details) {
          tx.delete(detail.reference);
        }
      });
      await local.removeInvoice(invoice.type, invoice.number);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not delete invoice');
    }
  }
}
