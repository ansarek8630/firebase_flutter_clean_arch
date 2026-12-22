import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/invoice.dart';
import '../../domain/entities/lookups.dart';

double _num(Object? v) => (v as num?)?.toDouble() ?? 0;
String _text(Object? v) => v == null ? '' : '$v';

class InvoiceModel extends Invoice {
  const InvoiceModel({
    required super.type,
    required super.number,
    required super.date,
    required super.customerCode,
    required super.description,
    required super.lines,
  });

  factory InvoiceModel.fromInvoice(Invoice i) => InvoiceModel(
    type: i.type,
    number: i.number,
    date: i.date,
    customerCode: i.customerCode,
    description: i.description,
    lines: i.lines,
  );

  /// [details] must already be sorted by line number.
  factory InvoiceModel.fromFirestore(
    Map<String, dynamic> header,
    List<Map<String, dynamic>> details,
  ) {
    return InvoiceModel(
      type: _text(header['invoiceType']),
      number: _text(header['invoiceNumber']),
      date: (header['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      customerCode: _text(header['customerCode']),
      description: _text(header['description']),
      lines: [
        for (var i = 0; i < details.length; i++)
          InvoiceLine(
            id: 'S$i',
            itemCode: _text(details[i]['itemCode']),
            qty: _num(details[i]['qty']),
            price: _num(details[i]['price']),
            cost: _num(details[i]['cost']),
          ),
      ],
    );
  }

  static Map<String, dynamic> headerMap(Invoice i) => {
    'invoiceType': i.type,
    'invoiceNumber': i.number,
    'date': Timestamp.fromDate(i.date),
    'customerCode': i.customerCode,
    'description': i.description,
    'total': i.total,
  };

  static Map<String, dynamic> detailMap(
    Invoice i,
    InvoiceLine line,
    int lineNo,
  ) => {
    'invoiceType': i.type,
    'invoiceNumber': i.number,
    'lineNo': lineNo,
    'itemCode': line.itemCode,
    'qty': line.qty,
    'price': line.price,
    'cost': line.cost,
    'amount': line.amount,
  };
}

class InvoiceSummaryModel extends InvoiceSummary {
  const InvoiceSummaryModel({
    required super.type,
    required super.number,
    required super.date,
    required super.customerCode,
    required super.description,
    required super.total,
  });

  factory InvoiceSummaryModel.fromMap(Map<String, dynamic> map) =>
      InvoiceSummaryModel(
        type: _text(map['invoiceType']),
        number: _text(map['invoiceNumber']),
        date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
        customerCode: _text(map['customerCode']),
        description: _text(map['description']),
        total: _num(map['total']),
      );
}

class CustomerLookupModel extends CustomerLookup {
  const CustomerLookupModel({
    required super.code,
    required super.name,
    required super.category,
  });

  factory CustomerLookupModel.fromMap(
    Map<String, dynamic> map, [
    String? documentCode,
  ]) => CustomerLookupModel(
    code: map['code'] == null ? (documentCode ?? '') : _text(map['code']),
    name: _text(map['name']),
    category: _text(map['category']),
  );
}

class ItemLookupModel extends ItemLookup {
  const ItemLookupModel({
    required super.code,
    required super.description,
    required super.unit,
    required super.salesPrice,
    required super.cost,
  });

  factory ItemLookupModel.fromMap(
    Map<String, dynamic> map, [
    String? documentCode,
  ]) => ItemLookupModel(
    code: map['code'] == null ? (documentCode ?? '') : _text(map['code']),
    description: _text(map['description']),
    unit: _text(map['unit']),
    salesPrice: _num(map['price'] ?? map['salesPrice']),
    cost: _num(map['cost']),
  );
}
