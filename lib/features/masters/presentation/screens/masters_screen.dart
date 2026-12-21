import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';

class MastersScreen extends ConsumerStatefulWidget {
  const MastersScreen({super.key});

  @override
  ConsumerState<MastersScreen> createState() => _MastersPageState();
}

class _MastersPageState extends ConsumerState<MastersScreen> {
  int _tabIndex = 0; // 0 = Item Master, 1 = Customer Master

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Segmented tab switcher
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentTab(
                        label: 'Item Master',
                        selected: _tabIndex == 0,
                        onTap: () => setState(() => _tabIndex = 0),
                      ),
                    ),
                    Expanded(
                      child: _SegmentTab(
                        label: 'Customer Master',
                        selected: _tabIndex == 1,
                        onTap: () => setState(() => _tabIndex = 1),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            Expanded(
              child: _tabIndex == 0
                  ? const _ItemMasterTab()
                  : const _CustomerMasterTab(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerBtn(IconData icon) {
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
// SEGMENT TAB
// ============================================================================
class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ITEM MASTER TAB
// ============================================================================
class _ItemMasterTab extends StatefulWidget {
  const _ItemMasterTab();

  @override
  State<_ItemMasterTab> createState() => _ItemMasterTabState();
}

class _ItemMasterTabState extends State<_ItemMasterTab> {
  final _itemCodeCtrl = TextEditingController(text: 'ITM-1042');
  final _descCtrl = TextEditingController(
    text: 'Apex Industrial Hammer Drill 18V',
  );
  final _costCtrl = TextEditingController(text: '124.00');
  final _priceCtrl = TextEditingController(text: '189.00');
  final _brandCtrl = TextEditingController(text: 'Bosch Pro');
  final _supplierCtrl = TextEditingController(text: 'Metro Hardware');
  String _unit = 'PCS';

  static const _units = ['PCS', 'UNIT', 'BOX', 'SET'];

  final List<_CatalogItem> _catalog = const [
    _CatalogItem(
      code: 'ITM-2088',
      name: 'Laser Distance Meter',
      unit: 'UNIT',
      brand: 'Leica',
      price: 145.00,
      cost: 92.00,
    ),
    _CatalogItem(
      code: 'ITM-3015',
      name: 'Air Compressor 24L',
      unit: 'BOX',
      brand: 'Makita',
      price: 320.00,
      cost: 215.00,
    ),
  ];

  @override
  void dispose() {
    _itemCodeCtrl.dispose();
    _descCtrl.dispose();
    _costCtrl.dispose();
    _priceCtrl.dispose();
    _brandCtrl.dispose();
    _supplierCtrl.dispose();
    super.dispose();
  }

  void _clear() {
    setState(() {
      _itemCodeCtrl.clear();
      _descCtrl.clear();
      _costCtrl.clear();
      _priceCtrl.clear();
      _brandCtrl.clear();
      _supplierCtrl.clear();
      _unit = 'PCS';
    });
  }

  void _save() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Item ${_itemCodeCtrl.text} saved')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item Details Card
          AppCard(
            padding: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Item Details',
                      style: t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.chip,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'CRUD Editor',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Photo upload row
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Icons.build_circle_outlined,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Item Photo (Base64 / URL)',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            OutlinedButton.icon(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 32),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(Icons.upload, size: 14),
                              label: const Text(
                                'Upload Image',
                                style: TextStyle(fontSize: 11.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Item Code & Unit
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Item Code'),
                          TextFormField(
                            controller: _itemCodeCtrl,
                            style: AppTheme.mono(13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Unit'),
                          DropdownButtonFormField<String>(
                            value: _unit,
                            items: _units
                                .map(
                                  (u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(u),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _unit = v);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                const _FieldLabel('Description'),
                TextFormField(controller: _descCtrl),
                const SizedBox(height: 12),

                // Cost & Sales Price
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Cost (\$)'),
                          TextFormField(
                            controller: _costCtrl,
                            keyboardType: TextInputType.number,
                            style: AppTheme.mono(13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Sales Price (\$)'),
                          TextFormField(
                            controller: _priceCtrl,
                            keyboardType: TextInputType.number,
                            style: AppTheme.mono(13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Brand & Supplier
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Brand'),
                          TextFormField(controller: _brandCtrl),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Supplier'),
                          TextFormField(controller: _supplierCtrl),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Clear / Save buttons
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _clear,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.chip,
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size.fromHeight(44),
                        ),
                        child: const Text('Clear Form'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                        child: const Text('Save Item'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Catalog header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Catalog (${_catalog.length})',
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Tap to edit',
                style: t.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Catalog cards
          ..._catalog.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: 12,
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.code,
                            style: AppTheme.mono(
                              11,
                              FontWeight.w700,
                            ).copyWith(color: AppColors.muted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.unit} · ${item.brand} · Cost \$${item.cost.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${item.price.toStringAsFixed(2)}',
                      style: AppTheme.mono(
                        13,
                        FontWeight.w700,
                      ).copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CUSTOMER MASTER TAB
// ============================================================================
class _CustomerMasterTab extends StatefulWidget {
  const _CustomerMasterTab();

  @override
  State<_CustomerMasterTab> createState() => _CustomerMasterTabState();
}

class _CustomerMasterTabState extends State<_CustomerMasterTab> {
  final _codeCtrl = TextEditingController(text: 'CUS-0041');
  final _nameCtrl = TextEditingController(text: 'Horizon Retail LLC');
  final _addressCtrl = TextEditingController(
    text: '42 Industrial Park Rd, Suite 12',
  );
  final _mobileCtrl = TextEditingController(text: '+1 555-019-4820');
  final _emailCtrl = TextEditingController(text: 'ap@horizon.co');
  String _category = 'Wholesale';

  static const _categories = ['Wholesale', 'Contractor', 'Retail'];

  final List<_CustomerItem> _directory = const [
    _CustomerItem(
      code: 'CUS-0042',
      name: 'Al-Futtaim Trading Co.',
      category: 'Contractor',
      mobile: '+1 555-014-9031',
      email: 'orders@alfuttaim.com',
    ),
  ];

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _delete() {
    setState(() {
      _codeCtrl.clear();
      _nameCtrl.clear();
      _addressCtrl.clear();
      _mobileCtrl.clear();
      _emailCtrl.clear();
      _category = 'Wholesale';
    });
  }

  void _save() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Customer ${_nameCtrl.text} saved')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Customer Profile Card
          AppCard(
            padding: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Customer Profile',
                      style: t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.chip,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'CRUD Editor',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Customer Code & Category
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Customer Code'),
                          TextFormField(
                            controller: _codeCtrl,
                            style: AppTheme.mono(13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Category'),
                          DropdownButtonFormField<String>(
                            value: _category,
                            items: _categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _category = v);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                const _FieldLabel('Customer Name'),
                TextFormField(controller: _nameCtrl),
                const SizedBox(height: 12),

                const _FieldLabel('Address'),
                TextFormField(controller: _addressCtrl),
                const SizedBox(height: 12),

                // Mobile & Email
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Mobile'),
                          TextFormField(
                            controller: _mobileCtrl,
                            style: AppTheme.mono(13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('Email'),
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Delete / Save
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _delete,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.dangerBg,
                          foregroundColor: AppColors.danger,
                          minimumSize: const Size.fromHeight(44),
                        ),
                        child: const Text('Delete'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                        child: const Text('Save Customer'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Directory header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Directory (${_directory.length + 1})',
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Active accounts',
                style: t.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Active draft + directory cards
          _CustomerCard(
            code: _codeCtrl.text,
            name: _nameCtrl.text,
            category: _category,
            contact: '${_mobileCtrl.text} · ${_emailCtrl.text}',
          ),
          const SizedBox(height: 10),
          ..._directory.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CustomerCard(
                code: c.code,
                name: c.name,
                category: c.category,
                contact: '${c.mobile} · ${c.email}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final String code;
  final String name;
  final String category;
  final String contact;

  const _CustomerCard({
    required this.code,
    required this.name,
    required this.category,
    required this.contact,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                code,
                style: AppTheme.mono(
                  11,
                  FontWeight.w700,
                ).copyWith(color: AppColors.muted),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            contact,
            style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// DUMMY MODELS & HELPERS
// ============================================================================
class _CatalogItem {
  final String code;
  final String name;
  final String unit;
  final String brand;
  final double price;
  final double cost;

  const _CatalogItem({
    required this.code,
    required this.name,
    required this.unit,
    required this.brand,
    required this.price,
    required this.cost,
  });
}

class _CustomerItem {
  final String code;
  final String name;
  final String category;
  final String mobile;
  final String email;

  const _CustomerItem({
    required this.code,
    required this.name,
    required this.category,
    required this.mobile,
    required this.email,
  });
}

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
