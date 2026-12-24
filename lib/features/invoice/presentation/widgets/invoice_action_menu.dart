import 'package:flutter/material.dart';

class InvoiceActionMenu extends StatefulWidget {
  const InvoiceActionMenu({
    super.key,
    required this.canRecordPayment,
    required this.onRecordPayment,
    required this.onSharePdf,
    required this.onPrintPdf,
  });

  final bool canRecordPayment;
  final VoidCallback onRecordPayment;
  final VoidCallback onSharePdf;
  final VoidCallback onPrintPdf;

  @override
  State<InvoiceActionMenu> createState() => _InvoiceActionMenuState();
}

class _InvoiceActionMenuState extends State<InvoiceActionMenu> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      if (_expanded) ...[
        if (widget.canRecordPayment)
          _actionButton(
            heroTag: 'invoice-payment',
            tooltip: 'Record payment',
            icon: Icons.payments_outlined,
            onPressed: widget.onRecordPayment,
          ),
        _actionButton(
          heroTag: 'invoice-share-pdf',
          tooltip: 'Share PDF',
          icon: Icons.share_outlined,
          onPressed: widget.onSharePdf,
        ),
        _actionButton(
          heroTag: 'invoice-print-pdf',
          tooltip: 'Print PDF',
          icon: Icons.print_outlined,
          onPressed: widget.onPrintPdf,
        ),
      ],
      FloatingActionButton(
        heroTag: 'invoice-actions-toggle',
        tooltip: _expanded ? 'Hide invoice actions' : 'Show invoice actions',
        onPressed: () => setState(() => _expanded = !_expanded),
        child: Icon(_expanded ? Icons.close : Icons.keyboard_arrow_up),
      ),
    ],
  );

  Widget _actionButton({
    required String heroTag,
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: FloatingActionButton.small(
      heroTag: heroTag,
      tooltip: tooltip,
      onPressed: () {
        setState(() => _expanded = false);
        onPressed();
      },
      child: Icon(icon),
    ),
  );
}
