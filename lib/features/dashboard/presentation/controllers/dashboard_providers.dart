import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firestore_invoice_repository.dart';
import '../../domain/dashboard.dart';

final invoiceRepositoryProvider = Provider<InvoiceRepository>(
    (ref) => FirestoreInvoiceRepository(FirebaseFirestore.instance));

final dashboardProvider = StreamProvider.autoDispose<DashboardSummary>((ref) {
  final now = DateTime.now();
  return ref
      .watch(invoiceRepositoryProvider)
      .watchSince(DateTime(now.year, now.month - 1))
      .map((invoices) => summarize(invoices, DateTime.now()));
});
