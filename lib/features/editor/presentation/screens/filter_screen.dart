import 'package:flutter/material.dart';

// Placeholder for filter screen - functionality is in editor_screen.dart
class FilterScreen extends StatelessWidget {
  const FilterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filters')),
      body: const Center(
        child: Text('Filter selection is available in the Editor screen'),
      ),
    );
  }
}
