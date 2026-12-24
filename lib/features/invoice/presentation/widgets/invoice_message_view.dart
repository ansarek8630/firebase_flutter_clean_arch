import 'package:flutter/material.dart';

class InvoiceMessageView extends StatelessWidget {
  final String? message;
  final bool loading;

  const InvoiceMessageView({super.key, this.message, this.loading = false});

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message ?? '', textAlign: TextAlign.center),
      ),
    );
  }
}
