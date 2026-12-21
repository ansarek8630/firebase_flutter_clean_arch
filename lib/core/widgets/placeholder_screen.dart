import 'package:flutter/material.dart';

/// Temporary body used until each feature is built in later steps.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Center(child: Text(label));
}
