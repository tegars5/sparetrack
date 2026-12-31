import 'package:flutter/material.dart';

class CategoriesPlaceholderScreen extends StatelessWidget {
  const CategoriesPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      body: const Center(child: Text('Halaman Kelola Kategori (Tahap 4)')),
    );
  }
}
