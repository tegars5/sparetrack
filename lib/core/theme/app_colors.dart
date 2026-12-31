import 'package:flutter/material.dart';

/// Palet warna dan penanda visual SpareTrack.
///
/// Pendapatan dan pengeluaran tidak boleh dibedakan dengan warna saja
/// (PRD 6); selalu pasangkan dengan ikon dan label teks.
abstract final class AppColors {
  static const Color primary = Color(0xFF1565C0);
  static const Color surface = Color(0xFFFAFAFA);

  static const Color income = Color(0xFF1B7F3B);
  static const Color incomeContainer = Color(0xFFE6F4EA);
  static const IconData incomeIcon = Icons.arrow_downward_rounded;
  static const String incomeLabel = 'Pendapatan';

  static const Color expense = Color(0xFFC62828);
  static const Color expenseContainer = Color(0xFFFDECEA);
  static const IconData expenseIcon = Icons.arrow_upward_rounded;
  static const String expenseLabel = 'Pengeluaran';

  static const Color neutral = Color(0xFF455A64);
}
