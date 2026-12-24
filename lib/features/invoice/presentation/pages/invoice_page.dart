import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/lookups.dart';
import '../controllers/invoice_editor_notifier.dart';
import '../controllers/invoice_provider.dart';
import '../widgets/invoice_form.dart';
import '../widgets/invoice_action_menu.dart';
import '../widgets/invoice_message_view.dart';
import '../widgets/invoice_nav_bar.dart';
import '../widgets/invoice_pickers.dart';
import '../widgets/invoice_update_bar.dart';

class InvoicePage extends ConsumerStatefulWidget {
  const InvoicePage({super.key});

  @override
  ConsumerState<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends ConsumerState<InvoicePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notifier.ensureLoaded();
    });
  }

  InvoiceEditorNotifier get _notifier =>
      ref.read(invoiceEditorProvider.notifier);

  void _toast(String message, {bool isError = false}) =>
      showAppSnackBar(context, message, isError: isError);

  String _customerName(List<CustomerLookup> customers, String customerCode) {
    for (final customer in customers) {
      if (customer.code == customerCode) return customer.name;
    }
    return '';
  }

  void _listenForUpdates() {
    ref.listen(invoiceSummariesProvider, (_, next) {
      if (next.hasValue) _notifier.ensureLoaded();
    });
    ref.listen<String?>(invoiceEditorProvider.select((s) => s.error), (_, e) {
      if (e == null) return;
      _toast(e, isError: true);
      _notifier.clearMessages();
    });
    ref.listen<String?>(invoiceEditorProvider.select((s) => s.notice), (_, n) {
      if (n == null) return;
      _toast(n);
      _notifier.clearMessages();
    });
  }

  Future<void> _pickDate(Invoice invoice) async {
    final picked = await showInvoiceDatePicker(context, invoice.date);
    if (picked != null && mounted) _notifier.setDate(picked);
  }

  Future<void> _pickCustomer(List<CustomerLookup> customers) async {
    if (customers.isEmpty) {
      _toast('No customers yet. Add one in Customer Master first.');
      return;
    }
    final picked = await showCustomerPicker(context, customers);
    if (picked != null && mounted) _notifier.setCustomer(picked.code);
  }

  Future<void> _pickItem(String lineId, List<ItemLookup> items) async {
    if (items.isEmpty) {
      _toast('No items yet. Add one in Item Master first.');
      return;
    }
    final picked = await showItemPicker(context, items);
    if (picked != null && mounted) _notifier.pickItem(lineId, picked);
  }

  Future<void> _openLookup({
    required bool autofocus,
    required List<InvoiceSummary> summaries,
    required Map<String, String> customerNames,
  }) async {
    final picked = await showInvoicePicker(
      context,
      summaries: summaries,
      customerNames: customerNames,
      autofocus: autofocus,
    );
    if (picked != null && mounted) await _notifier.open(picked);
  }

  Future<void> _confirmDelete(Invoice invoice) async {
    final confirmed = await confirmInvoiceDelete(context, invoice);
    if (confirmed && mounted) await _notifier.delete();
  }

  Future<void> _shareInvoice(Invoice invoice, String customerName) async {
    try {
      await ref
          .read(invoicePdfServiceProvider)
          .share(invoice, customerName: customerName);
    } catch (error) {
      if (mounted) _toast('Could not share invoice PDF: $error', isError: true);
    }
  }

  Future<void> _printInvoice(Invoice invoice, String customerName) async {
    try {
      await ref
          .read(invoicePdfServiceProvider)
          .print(invoice, customerName: customerName);
    } catch (error) {
      if (mounted) _toast('Could not print invoice PDF: $error', isError: true);
    }
  }

  Future<void> _recordPayment(Invoice invoice) async {
    final amountController = TextEditingController(
      text: invoice.balanceDue.toStringAsFixed(2),
    );
    var method = 'Cash';
    final payment = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Payment for ${invoice.number}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  helperText:
                      'Outstanding: ${invoice.balanceDue.toStringAsFixed(2)} AED',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: method,
                decoration: const InputDecoration(labelText: 'Method'),
                items: const [
                  DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                  DropdownMenuItem(
                    value: 'Bank Transfer',
                    child: Text('Bank Transfer'),
                  ),
                  DropdownMenuItem(value: 'Card', child: Text('Card')),
                  DropdownMenuItem(value: 'Cheque', child: Text('Cheque')),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => method = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, {
                'amount': amountController.text,
                'method': method,
              }),
              child: const Text('Record'),
            ),
          ],
        ),
      ),
    );
    amountController.dispose();
    if (payment == null || !mounted) return;
    final amount = double.tryParse(payment['amount'] ?? '');
    if (amount == null) {
      _toast('Enter a valid payment amount', isError: true);
      return;
    }
    await _notifier.recordPayment(amount, payment['method']!);
  }

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(invoiceEditorProvider);
    final summariesAsync = ref.watch(invoiceSummariesProvider);
    final customers =
        ref.watch(invoiceCustomersProvider).value ?? const <CustomerLookup>[];
    final items = ref.watch(invoiceItemsProvider).value ?? const <ItemLookup>[];

    _listenForUpdates();

    final summaries = summariesAsync.value ?? const <InvoiceSummary>[];
    final savedInvoice = editor.saved;
    final index = summaries.indexWhere((s) => s.key == editor.saved?.key);
    final canNavigate =
        !editor.isEditing &&
        !editor.busy &&
        summaries.isNotEmpty &&
        editor.saved != null;

    return Scaffold(
      floatingActionButton:
          !editor.isEditing && !editor.busy && savedInvoice != null
          ? InvoiceActionMenu(
              canRecordPayment:
                  savedInvoice.type != 'Quotation' &&
                  savedInvoice.balanceDue > 0,
              onRecordPayment: () => _recordPayment(savedInvoice),
              onSharePdf: () => _shareInvoice(
                savedInvoice,
                _customerName(customers, savedInvoice.customerCode),
              ),
              onPrintPdf: () => _printInvoice(
                savedInvoice,
                _customerName(customers, savedInvoice.customerCode),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: Column(
          children: [
            InvoiceNavBar(
              hasPrior: canNavigate && index != 0,
              hasNext: canNavigate && index != summaries.length - 1,
              canLookup: canNavigate,
              onTop: _notifier.goTop,
              onPrior: _notifier.goPrior,
              onNext: _notifier.goNext,
              onBottom: _notifier.goBottom,
              onSearch: () => _openLookup(
                autofocus: true,
                summaries: summaries,
                customerNames: {
                  for (final customer in customers)
                    customer.code: customer.name,
                },
              ),
              onList: () => _openLookup(
                autofocus: false,
                summaries: summaries,
                customerNames: {
                  for (final customer in customers)
                    customer.code: customer.name,
                },
              ),
            ),
            Expanded(
              child: _buildBody(
                editor: editor,
                summariesAsync: summariesAsync,
                customers: customers,
                items: items,
                position: index < 0
                    ? null
                    : '${index + 1} of ${summaries.length}',
              ),
            ),
            InvoiceUpdateBar(
              busy: editor.busy,
              canAdd: !editor.isEditing && !editor.busy,
              canEditOrDelete:
                  !editor.isEditing && !editor.busy && editor.saved != null,
              canSaveOrCancel: editor.isEditing && !editor.busy,
              onAdd: _notifier.startAdd,
              onEdit: _notifier.startEdit,
              onDelete: () {
                final saved = editor.saved;
                if (saved != null) _confirmDelete(saved);
              },
              onSave: _notifier.save,
              onCancel: _notifier.cancel,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody({
    required InvoiceEditorState editor,
    required AsyncValue<List<InvoiceSummary>> summariesAsync,
    required List<CustomerLookup> customers,
    required List<ItemLookup> items,
    required String? position,
  }) {
    final invoice = editor.invoice;

    if (summariesAsync.hasError) {
      return InvoiceMessageView(
        message: 'Failed to load invoices\n${summariesAsync.error}',
      );
    }
    if (invoice == null) {
      if (summariesAsync.isLoading || editor.busy) {
        return const InvoiceMessageView(loading: true);
      }
      return const InvoiceMessageView(
        message: 'No invoices yet.\nTap Add to create the first one.',
      );
    }

    return InvoiceForm(
      invoice: invoice,
      mode: editor.mode,
      revision: editor.revision,
      customerName: _customerName(customers, invoice.customerCode),
      position: position,
      onPickDate: () => _pickDate(invoice),
      onPickCustomer: () => _pickCustomer(customers),
      onPickItem: (lineId) => _pickItem(lineId, items),
    );
  }
}
