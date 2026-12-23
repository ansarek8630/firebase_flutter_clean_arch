import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';

mixin MasterForm<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  final formKey = GlobalKey<FormState>();
  final scroll = ScrollController();
  String? editingCode;
  bool busy = false;

  void toTop() => scroll.animateTo(
    0,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  void toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> run(
    Future<void> Function() action,
    String done,
    VoidCallback onDone,
  ) async {
    setState(() => busy = true);
    try {
      await action();
      if (!mounted) return;
      onDone();
      toast(done);
    } catch (e) {
      if (mounted) toast('$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> confirmDelete(String code) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Delete $code?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }
}

class Labeled extends StatelessWidget {
  const Labeled(this.label, this.child, {super.key});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 5),
        child,
      ],
    ),
  );
}

class Pair extends StatelessWidget {
  const Pair(this.left, this.right, {super.key});
  final Widget left, right;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: left),
      const SizedBox(width: 12),
      Expanded(child: right),
    ],
  );
}

class FormActions extends StatelessWidget {
  const FormActions({
    super.key,
    required this.busy,
    required this.saveLabel,
    required this.onSave,
    required this.onClear,
    this.onDelete,
  });
  final bool busy;
  final String saveLabel;
  final VoidCallback onSave, onClear;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (onDelete != null)
        IconButton(
          tooltip: 'Delete',
          onPressed: busy ? null : onDelete,
          icon: const Icon(Icons.delete_outline, color: AppColors.danger),
        ),
      Expanded(
        child: OutlinedButton(
          onPressed: busy ? null : onClear,
          child: const Text('Clear form'),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: FilledButton(
          onPressed: busy ? null : onSave,
          child: Text(busy ? 'Saving…' : saveLabel),
        ),
      ),
    ],
  );
}
