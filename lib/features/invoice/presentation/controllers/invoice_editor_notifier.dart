import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/lookups.dart';
import 'invoice_provider.dart';

enum InvoiceMode { view, add, edit }

const _keep = Object();

class InvoiceEditorState extends Equatable {
  final InvoiceMode mode;
  final Invoice? invoice;
  final Invoice? saved;
  final bool busy;
  final int revision;
  final String? error;
  final String? notice;

  const InvoiceEditorState({
    this.mode = InvoiceMode.view,
    this.invoice,
    this.saved,
    this.busy = false,
    this.revision = 0,
    this.error,
    this.notice,
  });

  bool get isEditing => mode != InvoiceMode.view;

  InvoiceEditorState copyWith({
    InvoiceMode? mode,
    Object? invoice = _keep,
    Object? saved = _keep,
    bool? busy,
    int? revision,
    Object? error = _keep,
    Object? notice = _keep,
  }) {
    return InvoiceEditorState(
      mode: mode ?? this.mode,
      invoice: identical(invoice, _keep) ? this.invoice : invoice as Invoice?,
      saved: identical(saved, _keep) ? this.saved : saved as Invoice?,
      busy: busy ?? this.busy,
      revision: revision ?? this.revision,
      error: identical(error, _keep) ? this.error : error as String?,
      notice: identical(notice, _keep) ? this.notice : notice as String?,
    );
  }

  @override
  List<Object?> get props => [
    mode,
    invoice,
    saved,
    busy,
    revision,
    error,
    notice,
  ];
}

class InvoiceEditorNotifier extends Notifier<InvoiceEditorState> {
  static int _lineSeq = 0;
  bool _invalidTaxRate = false;

  @override
  InvoiceEditorState build() => const InvoiceEditorState();

  List<InvoiceSummary> get _summaries =>
      ref.read(invoiceSummariesProvider).value ?? const <InvoiceSummary>[];

  String _newLineId() => 'N${_lineSeq++}';

  void _fail(String message) =>
      state = state.copyWith(busy: false, error: message);

  void clearMessages() => state = state.copyWith(error: null, notice: null);

  Future<void> ensureLoaded() async {
    if (state.busy || state.isEditing) return;
    if (state.invoice != null || state.saved != null) return;
    final list = _summaries;
    if (list.isNotEmpty) await _load(list.last);
  }

  Future<void> _load(InvoiceSummary summary) async {
    state = state.copyWith(busy: true);

    final result = await ref.read(getInvoiceProvider)(
      summary.type,
      summary.number,
    );
    final error = result.fold<String?>((f) => f.message, (_) => null);
    if (error != null) {
      _fail(error);
      return;
    }
    final raw = result.fold<Invoice?>((_) => null, (invoice) => invoice)!;

    try {
      final items = await ref.read(invoiceItemsProvider.future);
      final byCode = {for (final i in items) i.code: i};
      final invoice = raw.copyWith(
        lines: [
          for (final l in raw.lines)
            l.copyWith(
              description: byCode[l.itemCode]?.description ?? l.itemCode,
              unit: byCode[l.itemCode]?.unit ?? '',
            ),
        ],
      );
      state = state.copyWith(
        mode: InvoiceMode.view,
        invoice: invoice,
        saved: invoice,
        busy: false,
        revision: state.revision + 1,
      );
    } catch (e) {
      _fail('$e');
    }
  }

  bool _canNavigate() {
    if (state.busy) return false;
    if (state.isEditing) {
      state = state.copyWith(
        notice: 'Save or cancel the current changes first',
      );
      return false;
    }
    return true;
  }

  int get _index {
    final key = state.saved?.key;
    if (key == null) return -1;
    return _summaries.indexWhere((s) => s.key == key);
  }

  Future<void> _goTo(int target) async {
    if (!_canNavigate()) return;
    final list = _summaries;
    if (list.isEmpty) return;
    final i = target < 0
        ? 0
        : (target >= list.length ? list.length - 1 : target);
    await _load(list[i]);
  }

  Future<void> goTop() => _goTo(0);
  Future<void> goBottom() => _goTo(_summaries.length - 1);
  Future<void> goPrior() => _goTo(_index <= 0 ? 0 : _index - 1);
  Future<void> goNext() => _goTo(_index < 0 ? 0 : _index + 1);

  Future<void> open(InvoiceSummary summary) async {
    if (!_canNavigate()) return;
    await _load(summary);
  }

  Future<void> startAdd() async {
    if (state.busy || state.isEditing) return;
    _invalidTaxRate = false;
    state = state.copyWith(busy: true);

    final now = DateTime.now();
    final result = await ref.read(getNextInvoiceNumberProvider)(now.year);
    final error = result.fold<String?>((f) => f.message, (_) => null);
    if (error != null) {
      _fail(error);
      return;
    }
    final number = result.fold<String>((_) => '', (n) => n);

    final draft = Invoice(
      type: invoiceTypes.first,
      number: number,
      date: DateTime(now.year, now.month, now.day),
      customerCode: '',
      description: '',
      lines: [InvoiceLine(id: _newLineId())],
    );
    state = state.copyWith(
      mode: InvoiceMode.add,
      invoice: draft,
      busy: false,
      revision: state.revision + 1,
    );
  }

  void startEdit() {
    if (state.busy || state.isEditing || state.saved == null) return;
    _invalidTaxRate = false;
    state = state.copyWith(mode: InvoiceMode.edit);
  }

  Future<void> cancel() async {
    if (!state.isEditing || state.busy) return;
    _invalidTaxRate = false;
    final previousMode = state.mode;
    final previousInvoice = state.saved;
    state = state.copyWith(
      mode: InvoiceMode.view,
      invoice: previousInvoice,
      revision: state.revision + 1,
      notice: 'Changes discarded',
    );

    if (previousMode == InvoiceMode.add &&
        previousInvoice == null &&
        _summaries.isNotEmpty) {
      await _load(_summaries.last);
    }
  }

  Future<void> save() async {
    final invoice = state.invoice;
    if (invoice == null || !state.isEditing || state.busy) return;

    final problem = _validate(invoice);
    if (problem != null) {
      _fail(problem);
      return;
    }

    state = state.copyWith(busy: true);
    final result = await ref.read(saveInvoiceProvider)(
      invoice,
      original: state.mode == InvoiceMode.edit ? state.saved : null,
    );
    final error = result.fold<String?>((f) => f.message, (_) => null);
    if (error != null) {
      _fail(error);
      return;
    }
    final saved = result.fold<Invoice?>((_) => null, (i) => i)!;

    state = state.copyWith(
      mode: InvoiceMode.view,
      invoice: saved,
      saved: saved,
      busy: false,
      revision: state.revision + 1,
      notice: 'Invoice ${saved.number} saved (${money(saved.total)})',
    );
  }

  Future<void> delete() async {
    final current = state.saved;
    if (state.mode != InvoiceMode.view || current == null || state.busy) return;
    if (current.paidAmount > 0) {
      _fail('Invoices with recorded payments cannot be deleted');
      return;
    }

    final list = _summaries;
    final i = list.indexWhere((s) => s.key == current.key);
    InvoiceSummary? neighbour;
    if (i >= 0) {
      if (i + 1 < list.length) {
        neighbour = list[i + 1];
      } else if (i - 1 >= 0) {
        neighbour = list[i - 1];
      }
    }

    state = state.copyWith(busy: true);
    final result = await ref.read(deleteInvoiceProvider)(current);
    final error = result.fold<String?>((f) => f.message, (_) => null);
    if (error != null) {
      _fail(error);
      return;
    }

    state = state.copyWith(
      invoice: null,
      saved: null,
      busy: false,
      revision: state.revision + 1,
      notice: 'Invoice ${current.number} deleted',
    );
    if (neighbour != null) await _load(neighbour);
  }

  Future<void> recordPayment(double amount, String method) async {
    final invoice = state.saved;
    if (invoice == null ||
        state.mode != InvoiceMode.view ||
        state.busy ||
        invoice.type == 'Quotation') {
      return;
    }
    if (!amount.isFinite || amount <= 0 || amount > invoice.balanceDue) {
      _fail('Enter a payment up to the outstanding balance');
      return;
    }

    state = state.copyWith(busy: true);
    final result = await ref.read(recordInvoicePaymentProvider)(
      invoice,
      amount,
      method,
    );
    final error = result.fold<String?>(
      (failure) => failure.message,
      (_) => null,
    );
    if (error != null) {
      _fail(error);
      return;
    }
    final updated = result.fold<Invoice?>((_) => null, (value) => value)!;
    state = state.copyWith(
      invoice: updated,
      saved: updated,
      busy: false,
      notice: 'Payment recorded. Balance due: ${money(updated.balanceDue)}',
    );
  }

  String? _validate(Invoice i) {
    if (_invalidTaxRate) return 'Enter a valid VAT rate';
    if (!i.taxRate.isFinite || i.taxRate < 0 || i.taxRate > 100) {
      return 'VAT rate must be between 0 and 100';
    }
    if (i.customerCode.trim().isEmpty) return 'Select a customer';
    if (i.description.trim().isEmpty) return 'Enter the invoice description';
    if (i.lines.isEmpty) return 'Add at least one line item';
    if (i.total < i.paidAmount) {
      return 'Invoice total cannot be less than payments already recorded';
    }
    for (var n = 0; n < i.lines.length; n++) {
      final l = i.lines[n];
      if (l.itemCode.isEmpty) return 'Row ${n + 1}: select an item';
      if (!l.qty.isFinite || l.qty <= 0) {
        return 'Row ${n + 1}: quantity must be greater than 0';
      }
      if (!l.price.isFinite || l.price < 0) {
        return 'Row ${n + 1}: price cannot be negative';
      }
    }
    return null;
  }

  void _update(Invoice Function(Invoice) change) {
    final invoice = state.invoice;
    if (invoice == null || !state.isEditing) return;
    state = state.copyWith(invoice: change(invoice));
  }

  void _updateLine(String id, InvoiceLine Function(InvoiceLine) change) {
    _update(
      (i) => i.copyWith(
        lines: [for (final l in i.lines) l.id == id ? change(l) : l],
      ),
    );
  }

  void setType(String value) => _update((i) => i.copyWith(type: value));
  void setDate(DateTime value) => _update((i) => i.copyWith(date: value));
  void setCustomer(String code) =>
      _update((i) => i.copyWith(customerCode: code));
  void setDescription(String value) =>
      _update((i) => i.copyWith(description: value));
  void setTaxRate(String value) {
    final rate = double.tryParse(value.trim());
    if (rate == null || !rate.isFinite) {
      _invalidTaxRate = true;
      return;
    }
    _invalidTaxRate = false;
    _update((i) => i.copyWith(taxRate: rate));
  }

  void addRow() => _update(
    (i) => i.copyWith(
      lines: [
        ...i.lines,
        InvoiceLine(id: _newLineId()),
      ],
    ),
  );

  void removeRow(String id) => _update(
    (i) => i.copyWith(lines: i.lines.where((l) => l.id != id).toList()),
  );

  void pickItem(String lineId, ItemLookup item) => _updateLine(
    lineId,
    (l) => l.copyWith(
      itemCode: item.code,
      description: item.description,
      unit: item.unit,
      price: item.salesPrice,
      cost: item.cost,
    ),
  );

  void setQty(String lineId, String text) => _updateLine(
    lineId,
    (l) => l.copyWith(qty: double.tryParse(text.trim()) ?? 0),
  );

  void setPrice(String lineId, String text) => _updateLine(
    lineId,
    (l) => l.copyWith(price: double.tryParse(text.trim()) ?? 0),
  );
}

final invoiceEditorProvider =
    NotifierProvider<InvoiceEditorNotifier, InvoiceEditorState>(
      InvoiceEditorNotifier.new,
    );
