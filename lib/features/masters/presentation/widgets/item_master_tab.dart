import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/entities.dart';
import '../controllers/masters_providers.dart';
import 'master_widgets.dart';

class ItemMasterTab extends ConsumerStatefulWidget {
  const ItemMasterTab({super.key});

  @override
  ConsumerState<ItemMasterTab> createState() => _ItemMasterTabState();
}

class _ItemMasterTabState extends ConsumerState<ItemMasterTab> with MasterForm {
  final _code = TextEditingController(),
      _desc = TextEditingController(),
      _cost = TextEditingController(),
      _price = TextEditingController(),
      _stock = TextEditingController(),
      _reorder = TextEditingController(),
      _brand = TextEditingController(),
      _supplier = TextEditingController();
  String _unit = 'PCS';
  String? _photo;
  bool _stockTracked = false;

  @override
  void dispose() {
    for (final c in [
      _code,
      _desc,
      _cost,
      _price,
      _stock,
      _reorder,
      _brand,
      _supplier,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill([Item? i]) {
    formKey.currentState?.reset();
    setState(() {
      editingCode = i?.code;
      _code.text = i?.code ?? '';
      _desc.text = i?.description ?? '';
      _cost.text = i?.cost.toStringAsFixed(2) ?? '';
      _price.text = i?.price.toStringAsFixed(2) ?? '';
      _stock.text = i?.stockOnHand.toString() ?? '0';
      _reorder.text = i?.reorderLevel.toString() ?? '0';
      _stockTracked = i?.stockTracked ?? false;
      _brand.text = i?.brand ?? '';
      _supplier.text = i?.supplier ?? '';
      _unit = i?.unit ?? 'PCS';
      _photo = i?.photo;
    });
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 60,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 700000) return toast('Image is too large');
    setState(() => _photo = base64Encode(bytes));
  }

  void _save() {
    if (!formKey.currentState!.validate()) return;
    final item = Item(
      code: _code.text.trim().toUpperCase(),
      description: _desc.text.trim(),
      unit: _unit,
      cost: double.parse(_cost.text.trim()),
      price: double.parse(_price.text.trim()),
      brand: _brand.text.trim(),
      supplier: _supplier.text.trim(),
      photo: _photo,
      stockTracked: _stockTracked,
      stockOnHand: double.tryParse(_stock.text.trim()) ?? 0,
      reorderLevel: double.tryParse(_reorder.text.trim()) ?? 0,
    );
    run(
      () => ref.read(saveItemProvider)(item, isNew: editingCode == null),
      'Item ${item.code} saved',
      _fill,
    );
  }

  Future<void> _delete() async {
    final code = editingCode!;
    if (!await confirmDelete(code) || !mounted) return;
    run(() => ref.read(deleteItemProvider)(code), 'Item $code deleted', _fill);
  }

  Widget _field(
    String label,
    TextEditingController c, {
    String? Function(String?)? check,
    bool number = false,
    bool locked = false,
  }) => Labeled(
    label,
    TextFormField(
      controller: c,
      validator: check,
      readOnly: locked,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
    ),
  );

  Widget _thumb(String? photo) => SizedBox.square(
    dimension: 44,
    child: photo == null
        ? const Icon(Icons.inventory_2_outlined, color: AppColors.primary)
        : ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(
              base64Decode(photo),
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          ),
  );

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(itemsProvider);
    return SingleChildScrollView(
      controller: scroll,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          AppCard(
            padding: 16,
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      _thumb(_photo),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                        ),
                        icon: const Icon(Icons.upload, size: 16),
                        label: const Text('Upload image'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Pair(
                    _field(
                      'Item code',
                      _code,
                      check: validCode,
                      locked: editingCode != null,
                    ),
                    Labeled(
                      'Unit',
                      DropdownButtonFormField<String>(
                        initialValue: _unit,
                        items: [
                          for (final u in ['PCS', 'UNIT', 'BOX', 'SET'])
                            DropdownMenuItem(value: u, child: Text(u)),
                        ],
                        onChanged: (v) => setState(() => _unit = v!),
                      ),
                    ),
                  ),
                  _field('Description', _desc, check: notEmpty),
                  Pair(
                    _field(
                      'Cost (AED)',
                      _cost,
                      check: validAmount,
                      number: true,
                    ),
                    _field(
                      'Sales price (AED)',
                      _price,
                      check: validAmount,
                      number: true,
                    ),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Track inventory for this item'),
                    value: _stockTracked,
                    onChanged: (value) =>
                        setState(() => _stockTracked = value ?? false),
                  ),
                  if (_stockTracked)
                    Pair(
                      _field(
                        'Stock on hand',
                        _stock,
                        check: validAmount,
                        number: true,
                      ),
                      _field(
                        'Low-stock alert at',
                        _reorder,
                        check: validAmount,
                        number: true,
                      ),
                    ),
                  Pair(_field('Brand', _brand), _field('Supplier', _supplier)),
                  FormActions(
                    busy: busy,
                    saveLabel: 'Save item',
                    onSave: _save,
                    onClear: _fill,
                    onDelete: editingCode == null ? null : _delete,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          items.when(
            loading: () => const CircularProgressIndicator(),
            error: (e, _) => Text('Could not load items: $e'),
            data: (list) => Column(
              children: [
                Text(
                  list.isEmpty
                      ? 'No items yet. Add one above.'
                      : 'Catalog (${list.length}), tap to edit',
                ),
                const SizedBox(height: 10),
                for (final i in list)
                  Card(
                    child: AppCard(
                      padding: 0,
                      child: ListTile(
                        leading: _thumb(i.photo),
                        title: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              i.brand,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(i.description),
                          ],
                        ),
                        subtitle: Text(
                          '${i.code}, ${i.unit}, cost AED ${i.cost.toStringAsFixed(2)}'
                          '${i.stockTracked ? ' · Stock ${i.stockOnHand.toStringAsFixed(0)}${i.stockOnHand <= i.reorderLevel ? ' · LOW STOCK' : ''}' : ''}',
                        ),
                        trailing: Text('AED ${i.price.toStringAsFixed(2)}'),
                        onTap: busy
                            ? null
                            : () {
                                _fill(i);
                                toTop();
                              },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
