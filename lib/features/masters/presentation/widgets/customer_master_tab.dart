import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/entities.dart';
import '../controllers/masters_providers.dart';
import 'master_widgets.dart';

class CustomerMasterTab extends ConsumerStatefulWidget {
  const CustomerMasterTab({super.key});

  @override
  ConsumerState<CustomerMasterTab> createState() => _CustomerMasterTabState();
}

class _CustomerMasterTabState extends ConsumerState<CustomerMasterTab>
    with MasterForm {
  final _code = TextEditingController(),
      _name = TextEditingController(),
      _address = TextEditingController(),
      _mobile = TextEditingController(),
      _email = TextEditingController();
  String _category = 'Wholesale';

  @override
  void dispose() {
    for (final c in [_code, _name, _address, _mobile, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill([Customer? c]) {
    formKey.currentState?.reset();
    setState(() {
      editingCode = c?.code;
      _code.text = c?.code ?? '';
      _name.text = c?.name ?? '';
      _address.text = c?.address ?? '';
      _mobile.text = c?.mobile ?? '';
      _email.text = c?.email ?? '';
      _category = c?.category ?? 'Wholesale';
    });
  }

  void _save() {
    if (!formKey.currentState!.validate()) return;
    final customer = Customer(
      code: _code.text.trim().toUpperCase(),
      name: _name.text.trim(),
      category: _category,
      address: _address.text.trim(),
      mobile: _mobile.text.trim(),
      email: _email.text.trim(),
    );
    run(
      () => ref
          .read(customerRepositoryProvider)
          .save(customer, isNew: editingCode == null),
      'Customer ${customer.name} saved',
      _fill,
    );
  }

  Future<void> _delete() async {
    final code = editingCode!;
    if (!await confirmDelete(code) || !mounted) return;
    run(
      () => ref.read(customerRepositoryProvider).delete(code),
      'Customer $code deleted',
      _fill,
    );
  }

  Widget _field(
    String label,
    TextEditingController c, {
    String? Function(String?)? check,
    TextInputType? type,
    bool locked = false,
  }) => Labeled(
    label,
    TextFormField(
      controller: c,
      validator: check,
      keyboardType: type,
      readOnly: locked,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider);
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
                  Pair(
                    _field(
                      'Customer code',
                      _code,
                      check: validCode,
                      locked: editingCode != null,
                    ),
                    Labeled(
                      'Category',
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        isExpanded: true,
                        items: [
                          for (final c in ['Wholesale', 'Contractor', 'Retail'])
                            DropdownMenuItem(value: c, child: Text(c)),
                        ],
                        onChanged: (v) => setState(() => _category = v!),
                      ),
                    ),
                  ),
                  _field('Customer name', _name, check: notEmpty),
                  _field('Address', _address),
                  Pair(
                    _field('Mobile', _mobile, type: TextInputType.phone),
                    _field('Email', _email, type: TextInputType.emailAddress),
                  ),
                  FormActions(
                    busy: busy,
                    saveLabel: 'Save customer',
                    onSave: _save,
                    onClear: _fill,
                    onDelete: editingCode == null ? null : _delete,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          customers.when(
            loading: () => const CircularProgressIndicator(),
            error: (e, _) => Text('Could not load customers: $e'),
            data: (list) => Column(
              children: [
                Text(
                  list.isEmpty
                      ? 'No customers yet. Add one above.'
                      : 'Directory (${list.length}), tap to edit',
                ),
                const SizedBox(height: 10),
                for (final c in list)
                  AppCard(
                    padding: 4,
                    child: ListTile(
                      title: Text(c.name),
                      subtitle: Text('${c.code}\n${c.mobile}  ${c.email}'),
                      trailing: Text(c.category),
                      onTap: busy
                          ? null
                          : () {
                              _fill(c);
                              toTop();
                            },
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
