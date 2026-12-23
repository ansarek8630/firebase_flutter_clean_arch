import 'package:flutter/material.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Center(child: Text(label));
}
