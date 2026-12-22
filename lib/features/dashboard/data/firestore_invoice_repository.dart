import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/dashboard.dart';

class FirestoreInvoiceRepository implements InvoiceRepository {
  FirestoreInvoiceRepository(this._db);
  final FirebaseFirestore _db;

  @override
  Stream<List<Invoice>> watchSince(DateTime from) => _db
      .collection('invoices')
      .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
      .snapshots()
      .map((s) => s.docs.map((d) => _invoice(d.data())).toList());

  Invoice _invoice(Map<String, dynamic> m) => Invoice(
        date: (m['date'] as Timestamp).toDate(),
        customerCategory: m['customerCategory'] ?? 'Other',
        lines: [
          for (final l in (m['lines'] as List? ?? []))
            InvoiceLine(
              itemCode: l['itemCode'] ?? '',
              description: l['description'] ?? '',
              qty: (l['qty'] as num?)?.toDouble() ?? 0,
              price: (l['price'] as num?)?.toDouble() ?? 0,
              cost: (l['cost'] as num?)?.toDouble() ?? 0,
            ),
        ],
      );
}
