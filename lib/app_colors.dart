import 'package:flutter/material.dart';

class AppColors {
  // ── Warna Utama ──────────────────────────────────────────
  static const Color primary     = Color(0xFF4DC9F0); // Biru muda
  static const Color primaryDark = Color(0xFF1BA8D5); // Biru gelap
  static const Color white       = Color(0xFFFFFFFF);
  static const Color background  = Color(0xFFFFFFFF);
  static const Color surface     = Color(0xFFF5F5F5);
  static const Color textDark    = Color(0xFF1A1A1A);
  static const Color textGrey    = Color(0xFF8A8A8A);

  // ── Warna Status Kualitas Udara ───────────────────────────
  static const Color sangatRendah = Color(0xFF4DC9F0);
  static const Color rendah       = Color(0xFF0085FF);
  static const Color stabil       = Color(0xFF42C200);
  static const Color tinggi       = Color(0xFFFF5C00);
  static const Color sangatTinggi = Color(0xFFFF0000);

  static Color statusColor(String status) {
    switch (status) {
      case 'Sangat Rendah': return sangatRendah;
      case 'Rendah':        return rendah;
      case 'Stabil':        return stabil;
      case 'Tinggi':        return tinggi;
      case 'Sangat Tinggi': return sangatTinggi;
      default:              return Colors.grey;
    }
  }
}
