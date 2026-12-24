import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/invoice.dart';
import '../../domain/entities/lookups.dart';

double _num(Object? v) => (v as num?)?.toDouble() ?? 0;
String _text(Object? v) => v == null ? '' : '$v';
DateTime _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}

class InvoiceModel extends Invoice {
  const InvoiceModel({
    required super.type,
    required super.number,
    required super.date,
    required super.customerCode,
    required super.description,
    required super.lines,
    super.taxRate,
    super.paidAmount,
  });

  factory InvoiceModel.fromInvoice(Invoice i) => InvoiceModel(
    type: i.type,
    number: i.number,
    date: i.date,
    customerCode: i.customerCode,
    description: i.description,
    lines: i.lines,
    taxRate: i.taxRate,
    paidAmount: i.paidAmount,
  );

  factory InvoiceModel.fromCache(Map<dynamic, dynamic> map) => InvoiceModel(
    type: _text(map['type']),
    number: _text(map['number']),
    date: _date(map['date']),
    customerCode: _text(map['customerCode']),
    description: _text(map['description']),
    taxRate: _num(map['taxRate']),
    paidAmount: _num(map['paidAmount']),
    lines: [
      for (final raw in (map['lines'] as List?) ?? const [])
        InvoiceLine(
          id: _text(raw['id']),
          itemCode: _text(raw['itemCode']),
          description: _text(raw['description']),
          unit: _text(raw['unit']),
          qty: _num(raw['qty']),
          price: _num(raw['price']),
          cost: _num(raw['cost']),
        ),
    ],
  );

  Map<String, dynamic> toCacheMap() => {
    'type': type,
    'number': number,
    'date': date.toIso8601String(),
    'customerCode': customerCode,
    'description': description,
    'taxRate': taxRate,
    'paidAmount': paidAmount,
    'lines': [
      for (final line in lines)
        {
          'id': line.id,
          'itemCode': line.itemCode,
          'description': line.description,
          'unit': line.unit,
          'qty': line.qty,
          'price': line.price,
          'cost': line.cost,
        },
    ],
  };

  factory InvoiceModel.fromFirestore(
    Map<String, dynamic> header,
    List<Map<String, dynamic>> details,
  ) {
    return InvoiceModel(
      type: _text(header['invoiceType']),
      number: _text(header['invoiceNumber']),
      date: _date(header['date']),
      customerCode: _text(header['customerCode']),
      description: _text(header['description']),
      taxRate: header.containsKey('taxRate') ? _num(header['taxRate']) : 0,
      paidAmount: _num(header['paidAmount']),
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
    'taxRate': i.taxRate,
    'subtotal': i.subtotal,
    'taxAmount': i.taxAmount,
    'total': i.total,
    'paidAmount': i.paidAmount,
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
        date: _date(map['date']),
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
    required super.stockTracked,
    required super.stockOnHand,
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
    stockTracked: map['stockTracked'] == true,
    stockOnHand: _num(map['stockOnHand']),
  );
}
