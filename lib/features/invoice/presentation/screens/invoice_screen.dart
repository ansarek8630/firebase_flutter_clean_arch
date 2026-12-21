import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';

class InvoiceScreen extends ConsumerStatefulWidget {
  const InvoiceScreen({super.key});

  @override
  ConsumerState<InvoiceScreen> createState() => _InvoiceEntryPageState();
}

class _InvoiceEntryPageState extends ConsumerState<InvoiceScreen> {
  final _formKey = GlobalKey<FormState>();

  // Dummy metadata controllers
  String _invoiceType = 'Cash Sales';
  final _invoiceNumberController = TextEditingController(text: 'INV-2026-084');
  final _invoiceDateController = TextEditingController(text: '20/12/2026');
  String _selectedCustomer = 'Horizon Retail LLC';
  final _descriptionController = TextEditingController(
    text: 'Q4 site equipment restock — Bay 3',
  );

  // Dummy line items
  final List<_LineItem> _lineItems = [
    _LineItem(
      itemCode: 'ITM-1042',
      description: 'Apex Industrial Drill',
      unit: 'PCS',
      qty: 4,
      unitPrice: 189.00,
    ),
    _LineItem(
      itemCode: 'ITM-2088',
      description: 'Laser Distance Meter',
      unit: 'UNIT',
      qty: 6,
      unitPrice: 145.00,
    ),
  ];

  static const List<String> _invoiceTypes = [
    'Cash Sales',
    'Credit Sales',
    'Quotation',
  ];

  static const List<String> _customers = [
    'Horizon Retail LLC',
    'Al-Futtaim Trading Co.',
    'Metro Hardware',
  ];

  double get _invoiceTotal =>
      _lineItems.fold(0, (sum, item) => sum + (item.qty * item.unitPrice));

  @override
  void dispose() {
    _invoiceNumberController.dispose();
    _invoiceDateController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addRow() {
    setState(() {
      _lineItems.add(
        _LineItem(
          itemCode: 'ITM-3015',
          description: 'Air Compressor 24L',
          unit: 'BOX',
          qty: 1,
          unitPrice: 320.00,
        ),
      );
    });
  }

  void _clearForm() {
    setState(() {
      _invoiceType = 'Cash Sales';
      _invoiceNumberController.text = '';
      _invoiceDateController.text = '';
      _selectedCustomer = _customers.first;
      _descriptionController.clear();
      _lineItems.clear();
    });
  }

  void _saveInvoice() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Invoice ${_invoiceNumberController.text} saved '
            '(\$${_invoiceTotal.toStringAsFixed(2)})',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  _RecordNavBtn(icon: Icons.first_page, label: 'Top'),
                  _RecordNavBtn(icon: Icons.chevron_left, label: 'Prior'),
                  _RecordNavBtn(icon: Icons.chevron_right, label: 'Next'),
                  _RecordNavBtn(icon: Icons.last_page, label: 'Bottom'),
                  _RecordNavBtn(icon: Icons.search, label: 'Search'),
                  _RecordNavBtn(icon: Icons.list_alt, label: 'List'),
                ],
              ),
            ),

            // -----------------------------------------------------------------
            // Scrollable Body
            // -----------------------------------------------------------------
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Invoice Metadata Card
                      AppCard(
                        padding: 16,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const _FieldLabel('Invoice Type'),
                                      DropdownButtonFormField<String>(
                                        value: _invoiceType,
                                        items: _invoiceTypes
                                            .map(
                                              (type) => DropdownMenuItem(
                                                value: type,
                                                child: Text(type),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) {
                                            setState(() => _invoiceType = v);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const _FieldLabel('Invoice Number'),
                                      TextFormField(
                                        controller: _invoiceNumberController,
                                        style: AppTheme.mono(13),
                                        readOnly: true,
                                        decoration: const InputDecoration(
                                          fillColor: Color(0xFFF3F6F5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const _FieldLabel('Invoice Date'),
                                      TextFormField(
                                        controller: _invoiceDateController,
                                        style: AppTheme.mono(13),
                                        decoration: const InputDecoration(
                                          suffixIcon: Icon(
                                            Icons.calendar_today_outlined,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const _FieldLabel(
                                        'Customer (Searchable)',
                                      ),
                                      DropdownButtonFormField<String>(
                                        value: _selectedCustomer,
                                        isExpanded: true,
                                        items: _customers
                                            .map(
                                              (c) => DropdownMenuItem(
                                                value: c,
                                                child: Text(
                                                  c,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) {
                                            setState(
                                              () => _selectedCustomer = v,
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FieldLabel('Invoice Description'),
                                TextFormField(
                                  controller: _descriptionController,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? 'Enter invoice description'
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Line Items Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Line Items Grid',
                            style: t.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: _addRow,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add Row'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Line Items Grid Card
                      AppCard(
                        padding: 0,
                        child: Column(
                          children: [
                            // Table Header
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: const BoxDecoration(
                                color: Color(0xFFEFF4F2),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      'Item Code',
                                      style: t.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 5,
                                    child: Text(
                                      'Description (RO)',
                                      style: t.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Unit',
                                      style: t.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Qty',
                                      textAlign: TextAlign.right,
                                      style: t.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Rows
                            ...List.generate(_lineItems.length, (index) {
                              final item = _lineItems[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: index == 0
                                          ? Colors.transparent
                                          : AppColors.border,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        item.itemCode,
                                        style: AppTheme.mono(
                                          12,
                                          FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 5,
                                      child: Text(
                                        item.description,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        item.unit,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Container(
                                          width: 44,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: AppColors.border,
                                            ),
                                          ),
                                          child: Text(
                                            '${item.qty}',
                                            textAlign: TextAlign.center,
                                            style: AppTheme.mono(
                                              12,
                                              FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Invoice Total Card
                      AppCard(
                        padding: 16,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Invoice Total',
                              style: t.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                            Text(
                              '\$${_invoiceTotal.toStringAsFixed(2)}',
                              style: t.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // -----------------------------------------------------------------
            // Bottom CRUD Action Bar
            // -----------------------------------------------------------------
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ActionChipBtn(
                      label: 'Add',
                      bg: Colors.white,
                      fg: AppColors.primary,
                      border: AppColors.border,
                      onTap: _addRow,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _ActionChipBtn(
                      label: 'Edit',
                      bg: AppColors.chip,
                      fg: AppColors.primary,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _ActionChipBtn(
                      label: 'Delete',
                      bg: AppColors.dangerBg,
                      fg: AppColors.danger,
                      onTap: _clearForm,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _ActionChipBtn(
                      label: 'Save',
                      bg: AppColors.primary,
                      fg: Colors.white,
                      onTap: _saveInvoice,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _ActionChipBtn(
                      label: 'Cancel',
                      bg: Colors.white,
                      fg: AppColors.muted,
                      border: AppColors.border,
                      onTap: _clearForm,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerCircleBtn(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, size: 18, color: AppColors.primary),
    );
  }
}

// ============================================================================
// DUMMY LINE ITEM MODEL
// ============================================================================
class _LineItem {
  final String itemCode;
  final String description;
  final String unit;
  final int qty;
  final double unitPrice;

  const _LineItem({
    required this.itemCode,
    required this.description,
    required this.unit,
    required this.qty,
    required this.unitPrice,
  });
}

// ============================================================================
// UI HELPERS
// ============================================================================
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class _RecordNavBtn extends StatelessWidget {
  final IconData icon;
  final String label;

  const _RecordNavBtn({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _ActionChipBtn extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final Color? border;
  final VoidCallback onTap;

  const _ActionChipBtn({
    required this.label,
    required this.bg,
    required this.fg,
    this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: border != null ? Border.all(color: border!) : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
