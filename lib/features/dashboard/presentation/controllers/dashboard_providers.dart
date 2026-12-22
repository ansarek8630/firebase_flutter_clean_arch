import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/dashboard.dart';
import '../../../sales/presentation/providers/sales_providers.dart';

final dashboardProvider = Provider<AsyncValue<DashboardSummary>>((ref) {
  return ref
      .watch(salesInvoicesProvider)
      .whenData((invoices) => summarize(invoices, DateTime.now()));
});
