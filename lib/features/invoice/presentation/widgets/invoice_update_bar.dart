import 'package:flutter/material.dart';

class InvoiceUpdateBar extends StatelessWidget {
  final bool busy;
  final bool canAdd;
  final bool canEditOrDelete;
  final bool canSaveOrCancel;
  final VoidCallback onAdd;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const InvoiceUpdateBar({
    super.key,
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _BarButton(
              label: 'Add',
              kind: _BarButtonKind.outlined,
              onPressed: canAdd ? onAdd : null,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _BarButton(
              label: 'Edit',
              kind: _BarButtonKind.tonal,
              onPressed: canEditOrDelete ? onEdit : null,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _BarButton(
              label: 'Delete',
              kind: _BarButtonKind.danger,
              onPressed: canEditOrDelete ? onDelete : null,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _BarButton(
              label: 'Save',
              kind: _BarButtonKind.primary,
              loading: busy,
              onPressed: canSaveOrCancel ? onSave : null,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _BarButton(
              label: 'Cancel',
              kind: _BarButtonKind.outlined,
              onPressed: canSaveOrCancel ? onCancel : null,
            ),
          ),
        ],
      ),
    );
  }
}

enum _BarButtonKind { outlined, tonal, danger, primary }

class _BarButton extends StatelessWidget {
  final String label;
  final _BarButtonKind kind;
  final VoidCallback? onPressed;
  final bool loading;

  const _BarButton({
    required this.label,
    required this.kind,
    required this.onPressed,
    this.loading = false,
  });

  static const _textStyle = TextStyle(fontSize: 12, fontWeight: FontWeight.w700);
  static const _minSize = Size(0, 40);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
    final child = loading
        ? const SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label);

    return switch (kind) {
      _BarButtonKind.outlined => OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: _minSize,
            padding: EdgeInsets.zero,
            textStyle: _textStyle,
            shape: shape,
          ),
          child: child,
        ),
      _BarButtonKind.tonal => FilledButton.tonal(
          onPressed: onPressed,
          style: _filled(shape),
          child: child,
        ),
      _BarButtonKind.danger => FilledButton.tonal(
          onPressed: onPressed,
          style: _filled(
            shape,
            background: scheme.errorContainer,
            foreground: scheme.onErrorContainer,
          ),
          child: child,
        ),
      _BarButtonKind.primary => FilledButton(
          onPressed: onPressed,
          style: _filled(shape),
          child: child,
        ),
    };
  }

  ButtonStyle _filled(
    OutlinedBorder shape, {
    Color? background,
    Color? foreground,
  }) {
    return FilledButton.styleFrom(
      minimumSize: _minSize,
      padding: EdgeInsets.zero,
      backgroundColor: background,
      foregroundColor: foreground,
      textStyle: _textStyle,
      shape: shape,
    );
  }
}