import 'package:flutter/material.dart';

class TransactionsPlaceholderScreen extends StatelessWidget {
  const TransactionsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi')),
      body: const Center(child: Text('Halaman Daftar Transaksi (Tahap 5)')),
    );
  }
}

class TransactionFormPlaceholderScreen extends StatelessWidget {
  const TransactionFormPlaceholderScreen({required this.type, super.key});

  final String type;

  @override
  Widget build(BuildContext context) {
    final label = type == 'income' ? 'Pendapatan' : 'Pengeluaran';
    return Scaffold(
      appBar: AppBar(title: Text('Tambah $label')),
      body: Center(child: Text('Form Tambah $label (Tahap 5)')),
    );
  }
}

class TransactionDetailPlaceholderScreen extends StatelessWidget {
  const TransactionDetailPlaceholderScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: Center(child: Text('Detail Transaksi $id (Tahap 5)')),
    );
  }
}

class TransactionEditPlaceholderScreen extends StatelessWidget {
  const TransactionEditPlaceholderScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Transaksi')),
      body: Center(child: Text('Ubah Transaksi $id (Tahap 5)')),
    );
  }
}
