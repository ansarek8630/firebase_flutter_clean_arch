import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/sales_invoice.dart';

abstract class SalesRemoteDataSource {
  Stream<List<SalesInvoice>> watchSales();
}

class SalesRemoteDataSourceImpl implements SalesRemoteDataSource {
  SalesRemoteDataSourceImpl(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Stream<List<SalesInvoice>> watchSales() async* {
    try {
      await for (final headers
          in firestore.collection('sales_headers').snapshots()) {
        final detailSnapshot = await firestore
            .collection('sales_details')
            .get();
        final customerSnapshot = await firestore
            .collection('customer-master')
            .get();
        final itemSnapshot = await firestore.collection('item-master').get();

        final customers = {
          for (final doc in customerSnapshot.docs) doc.id: doc.data(),
        };
        final items = {for (final doc in itemSnapshot.docs) doc.id: doc.data()};
        final detailsByInvoice = <String, List<Map<String, dynamic>>>{};
        for (final doc in detailSnapshot.docs) {
          final data = doc.data();
          final key = _key(data['invoiceType'], data['invoiceNumber']);
          detailsByInvoice.putIfAbsent(key, () => []).add(data);
        }

        final invoices = <SalesInvoice>[];
        for (final headerDoc in headers.docs) {
          final header = headerDoc.data();
          final customerCode = _text(header['customerCode']);
          final customer = customers[customerCode] ?? const <String, dynamic>{};
          final customerCategory = _text(customer['category']);
          final details =
              detailsByInvoice[_key(
                header['invoiceType'],
                header['invoiceNumber'],
              )] ??
              <Map<String, dynamic>>[];
          details.sort(
            (a, b) => _integer(a['lineNo']).compareTo(_integer(b['lineNo'])),
          );

          invoices.add(
            SalesInvoice(
              date: _date(header['date']),
              customerCode: customerCode,
              customerName: _text(customer['name']).isEmpty
                  ? customerCode
                  : _text(customer['name']),
              customerCategory: customerCategory.isEmpty
                  ? 'Other'
                  : customerCategory,
              lines: [
                for (final detail in details)
                  _line(
                    detail,
                    items[_text(detail['itemCode'])] ??
                        const <String, dynamic>{},
                  ),
              ],
            ),
          );
        }
        invoices.sort((a, b) => a.date.compareTo(b.date));
        yield invoices;
      }
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to load sales');
    }
  }

  SalesLine _line(Map<String, dynamic> detail, Map<String, dynamic> item) {
    final itemCode = _text(detail['itemCode']);
    return SalesLine(
      itemCode: itemCode,
      description: _text(item['description']).isEmpty
          ? itemCode
          : _text(item['description']),
      unit: _text(item['unit']),
      brand: _text(item['brand']).isEmpty ? 'Unbranded' : _text(item['brand']),
      photo: _text(item['photo']).isEmpty ? null : _text(item['photo']),
      qty: _number(detail['qty']),
      price: _number(detail['price']),
      cost: _number(detail['cost'] ?? item['cost']),
    );
  }

  static DateTime _date(Object? value) => value is Timestamp
      ? value.toDate()
      : DateTime.fromMillisecondsSinceEpoch(0);

  static String _key(Object? type, Object? number) =>
      '${_text(type)}|${_text(number)}';

  static String _text(Object? value) => value == null ? '' : '$value';
  static int _integer(Object? value) => (value as num?)?.toInt() ?? 0;
  static double _number(Object? value) => (value as num?)?.toDouble() ?? 0;
}
