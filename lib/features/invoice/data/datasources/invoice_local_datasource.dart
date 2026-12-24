import 'package:hive_flutter/hive_flutter.dart';

import '../models/invoice_model.dart';

class InvoiceLocalDataSource {
  InvoiceLocalDataSource(this._box);

  final Box<Map> _box;

  List<InvoiceSummaryModel> readSummaries() {
    final summaries = <InvoiceSummaryModel>[];
    for (final key in _box.keys.whereType<String>()) {
      if (!key.startsWith('summary:')) continue;
      final value = _box.get(key);
      if (value != null) {
        summaries.add(
          InvoiceSummaryModel.fromMap(Map<String, dynamic>.from(value)),
        );
      }
    }
    summaries.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.number.compareTo(b.number);
    });
    return summaries;
  }

  Future<void> cacheSummaries(List<InvoiceSummaryModel> summaries) async {
    final currentKeys = _box.keys
        .whereType<String>()
        .where((key) => key.startsWith('summary:'))
        .toSet();
    final nextKeys = {
      for (final summary in summaries) 'summary:${summary.key}',
    };
    await _box.deleteAll(currentKeys.difference(nextKeys));
    for (final summary in summaries) {
      await _box.put('summary:${summary.key}', {
        'invoiceType': summary.type,
        'invoiceNumber': summary.number,
        'date': summary.date.toIso8601String(),
        'customerCode': summary.customerCode,
        'description': summary.description,
        'total': summary.total,
      });
    }
  }

  InvoiceModel? readInvoice(String type, String number) {
    final value = _box.get('invoice:$type-$number');
    return value == null ? null : InvoiceModel.fromCache(value);
  }

  Future<void> cacheInvoice(InvoiceModel invoice) async {
    await _box.put('invoice:${invoice.key}', invoice.toCacheMap());
  }

  Future<void> removeInvoice(String type, String number) async {
    await _box.delete('invoice:$type-$number');
    await _box.delete('summary:$type-$number');
  }
}
