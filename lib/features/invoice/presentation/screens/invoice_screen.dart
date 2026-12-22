import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/lookups.dart';
import '../controllers/invoice_editor_notifier.dart';
import '../controllers/invoice_provider.dart';
import '../widgets/line_item_row.dart';
import '../widgets/search_picker_sheet.dart';

class InvoiceScreen extends ConsumerStatefulWidget {
  const InvoiceScreen({super.key});

  @override
  ConsumerState<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends ConsumerState<InvoiceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(invoiceEditorProvider.notifier).ensureLoaded();
    });
  }

  InvoiceEditorNotifier get _notifier =>
      ref.read(invoiceEditorProvider.notifier);

  void _toast(String message, {bool isError = false}) {
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? scheme.error : null,
        ),
      );
  }

  Future<void> _pickDate(Invoice invoice) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: invoice.date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) _notifier.setDate(picked);
  }

  Future<void> _pickCustomer(List<CustomerLookup> customers) async {
    if (customers.isEmpty) {
      _toast('No customers yet. Add one in Customer Master first.');
      return;
    }
    final picked = await showSearchPicker<CustomerLookup>(
      context: context,
      title: 'Select customer',
      items: customers,
      primary: (c) => c.name,
      secondary: (c) => '${c.code} · ${c.category}',
    );
    if (picked != null && mounted) _notifier.setCustomer(picked.code);
  }

  Future<void> _pickItem(String lineId, List<ItemLookup> items) async {
    if (items.isEmpty) {
      _toast('No items yet. Add one in Item Master first.');
      return;
    }
    final picked = await showSearchPicker<ItemLookup>(
      context: context,
      title: 'Select item',
      items: items,
      primary: (i) => i.code,
      secondary: (i) => '${i.description} · ${i.unit}',
      trailing: (i) => money(i.salesPrice),
    );
    if (picked != null && mounted) _notifier.pickItem(lineId, picked);
  }

  Future<void> _openLookup({
    required bool autofocus,
    required List<InvoiceSummary> summaries,
    required Map<String, String> customerNames,
  }) async {
    final picked = await showSearchPicker<InvoiceSummary>(
      context: context,
      title: autofocus ? 'Search invoices' : 'All invoices',
      items: summaries.reversed.toList(),
      primary: (s) => s.number,
      secondary: (s) =>
          '${formatDate(s.date)} · ${customerNames[s.customerCode] ?? s.customerCode} · ${s.type}',
      trailing: (s) => money(s.total),
      autofocus: autofocus,
    );
    if (picked != null && mounted) await _notifier.open(picked);
  }

  Future<void> _confirmDelete(Invoice invoice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete invoice?'),
        content: Text(
          '${invoice.number} and its ${invoice.lines.length} line(s) '
          'will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _notifier.delete();
  }


  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(invoiceEditorProvider);
    final summariesAsync = ref.watch(invoiceSummariesProvider);
    final customers =
        ref.watch(invoiceCustomersProvider).value ?? const <CustomerLookup>[];
    final items = ref.watch(invoiceItemsProvider).value ?? const <ItemLookup>[];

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

    final summaries = summariesAsync.value ?? const <InvoiceSummary>[];
    final customerNames = {for (final c in customers) c.code: c.name};
    final editing = editor.isEditing;
    final canNavigate = !editing && !editor.busy && summaries.isNotEmpty;
    final index = summaries.indexWhere((s) => s.key == editor.saved?.key);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _RecordNavBar(
              canTop: canNavigate && index != 0,
              canPrior: canNavigate && index != 0,
              canNext: canNavigate && index < summaries.length - 1,
              canBottom: canNavigate && index != summaries.length - 1,
              canLookup: canNavigate,
              onTop: _notifier.goTop,
              onPrior: _notifier.goPrior,
              onNext: _notifier.goNext,
              onBottom: _notifier.goBottom,
              onSearch: () => _openLookup(
                autofocus: true,
                summaries: summaries,
                customerNames: customerNames,
              ),
              onList: () => _openLookup(
                autofocus: false,
                summaries: summaries,
                customerNames: customerNames,
              ),
            ),
            Expanded(
              child: _buildBody(
                editor: editor,
                summariesAsync: summariesAsync,
                customers: customers,
                items: items,
                position: index < 0 ? null : '${index + 1} of ${summaries.length}',
              ),
            ),
            _UpdateBar(
              busy: editor.busy,
              canAdd: !editing && !editor.busy,
              canEditOrDelete:
                  !editing && !editor.busy && editor.saved != null,
              canSaveOrCancel: editing && !editor.busy,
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Failed to load invoices\n${summariesAsync.error}',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (invoice == null) {
      if (summariesAsync.isLoading || editor.busy) {
        return const Center(child: CircularProgressIndicator());
      }
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No invoices yet.\nTap Add to create the first one.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final editing = editor.isEditing;

    final customerName = customers
        .where((c) => c.code == invoice.customerCode)
        .map((c) => c.name)
        .firstOrNull;
    final types = <String>{...invoiceTypes, invoice.type}.toList();

    final modeLabel = switch (editor.mode) {
      InvoiceMode.view => 'VIEW',
      InvoiceMode.add => 'NEW INVOICE',
      InvoiceMode.edit => 'EDITING',
    };
    final modeColor = switch (editor.mode) {
      InvoiceMode.view => scheme.surfaceContainerHigh,
      InvoiceMode.add => scheme.primaryContainer,
      InvoiceMode.edit => scheme.tertiaryContainer,
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: modeColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(modeLabel, style: theme.textTheme.labelSmall),
              ),
              const Spacer(),
              if (position != null && !editing)
                Text(
                  'Invoice $position',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Labeled(
                          'Invoice Type',
                          DropdownButtonFormField<String>(
                            key: ValueKey('type-${editor.revision}-${invoice.type}'),
                            initialValue: invoice.type,
                            isExpanded: true,
                            items: [
                              for (final t in types)
                                DropdownMenuItem(value: t, child: Text(t)),
                            ],
                            onChanged: editing
                                ? (v) {
                                    if (v != null) _notifier.setType(v);
                                  }
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Labeled(
                          'Invoice Number',
                          TextFormField(
                            key: ValueKey('number-${invoice.number}'),
                            initialValue: invoice.number,
                            readOnly: true,
                            style: monoStyle(size: 13),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: scheme.surfaceContainerHigh,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Labeled(
                          'Invoice Date',
                          TextFormField(
                            key: ValueKey('date-${formatDate(invoice.date)}'),
                            initialValue: formatDate(invoice.date),
                            readOnly: true,
                            style: monoStyle(size: 13),
                            onTap: editing ? () => _pickDate(invoice) : null,
                            decoration: const InputDecoration(
                              suffixIcon:
                                  Icon(Icons.calendar_today_outlined, size: 16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Labeled(
                          'Customer',
                          TextFormField(
                            key: ValueKey(
                              'customer-${invoice.customerCode}-${customerName ?? ''}',
                            ),
                            initialValue: customerName ?? invoice.customerCode,
                            readOnly: true,
                            onTap: editing ? () => _pickCustomer(customers) : null,
                            decoration: const InputDecoration(
                              hintText: 'Select customer',
                              suffixIcon: Icon(Icons.arrow_drop_down),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Labeled(
                    'Invoice Description',
                    TextFormField(
                      key: ValueKey('desc-${editor.revision}'),
                      initialValue: invoice.description,
                      readOnly: !editing,
                      onChanged: _notifier.setDescription,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Line Items',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              FilledButton.icon(
                onPressed: editing ? _notifier.addRow : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Row'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            child: invoice.lines.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No rows. Tap Add Row.')),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < invoice.lines.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        LineItemRow(
                          key: ValueKey('${editor.revision}-${invoice.lines[i].id}'),
                          line: invoice.lines[i],
                          revision: editor.revision,
                          editing: editing,
                          onPickItem: () => _pickItem(invoice.lines[i].id, items),
                          onRemove: () => _notifier.removeRow(invoice.lines[i].id),
                          onQtyChanged: (v) =>
                              _notifier.setQty(invoice.lines[i].id, v),
                          onPriceChanged: (v) =>
                              _notifier.setPrice(invoice.lines[i].id, v),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Invoice Total',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    money(invoice.total),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Small private widgets
// ============================================================================

class _Labeled extends StatelessWidget {
  final String label;
  final Widget child;
  const _Labeled(this.label, this.child);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _RecordNavBar extends StatelessWidget {
  final bool canTop, canPrior, canNext, canBottom, canLookup;
  final VoidCallback onTop, onPrior, onNext, onBottom, onSearch, onList;

  const _RecordNavBar({
    required this.canTop,
    required this.canPrior,
    required this.canNext,
    required this.canBottom,
    required this.canLookup,
    required this.onTop,
    required this.onPrior,
    required this.onNext,
    required this.onBottom,
    required this.onSearch,
    required this.onList,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavButton(Icons.first_page, 'Top', canTop, onTop),
          _NavButton(Icons.chevron_left, 'Prior', canPrior, onPrior),
          _NavButton(Icons.chevron_right, 'Next', canNext, onNext),
          _NavButton(Icons.last_page, 'Bottom', canBottom, onBottom),
          _NavButton(Icons.search, 'Search', canLookup, onSearch),
          _NavButton(Icons.list_alt, 'List', canLookup, onList),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  const _NavButton(this.icon, this.label, this.enabled, this.onTap);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = enabled ? scheme.primary : scheme.outline.withValues(alpha: 0.5);
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateBar extends StatelessWidget {
  final bool busy, canAdd, canEditOrDelete, canSaveOrCancel;
  final VoidCallback onAdd, onEdit, onDelete, onSave, onCancel;

  const _UpdateBar({
    required this.busy,
    required this.canAdd,
    required this.canEditOrDelete,
    required this.canSaveOrCancel,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    ButtonStyle style({Color? bg, Color? fg}) => FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: EdgeInsets.zero,
          backgroundColor: bg,
          foregroundColor: fg,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: canAdd ? onAdd : null,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: EdgeInsets.zero,
                textStyle:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Add'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilledButton.tonal(
              onPressed: canEditOrDelete ? onEdit : null,
              style: style(),
              child: const Text('Edit'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilledButton.tonal(
              onPressed: canEditOrDelete ? onDelete : null,
              style: style(bg: scheme.errorContainer, fg: scheme.onErrorContainer),
              child: const Text('Delete'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilledButton(
              onPressed: canSaveOrCancel ? onSave : null,
              style: style(),
              child: busy
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: OutlinedButton(
              onPressed: canSaveOrCancel ? onCancel : null,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: EdgeInsets.zero,
                textStyle:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Cancel'),
            ),
          ),
        ],
      ),
    );
  }
}