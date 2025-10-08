import 'package:flutter/material.dart';

/// Konstanta Umum Aplikasi
class AppConstants {
  static const String appName = 'UMKM Penjualan App';
  static const String laporanBoxName = 'laporanBox';
  static const String produkBoxName = 'produkBox';
  static const String penjualanBoxName = 'penjualanBox';
  static const String belanjaBoxName = 'belanjaBox';
}

/// Warna-warna utama aplikasi
class AppColors {
  static const primaryColor = Color(0xFF2C3E50);
  static const secondaryColor = Color(0xFF2980B9);
  static const accentColor = Color(0xFF27AE60);
  static const warningColor = Color(0xFFE67E22);
  static const dangerColor = Color(0xFFE74C3C);
  static const backgroundColor = Color(0xFFF2F2F2);
  static const textColor = Color(0xFF333333);
}

/// Format Tanggal dan Waktu
class DateFormats {
  static const String fullDateTime = 'dd MMM yyyy – HH:mm';
  static const String dateOnly = 'dd MMM yyyy';
  static const String timeOnly = 'HH:mm';
}

/// Filter Mode yang Didukung
class FilterModes {
  static const String semua = 'Semua';
  static const String hari = 'Hari';
  static const String minggu = 'Minggu';
  static const String bulan = 'Bulan';
  static const String tahun = 'Tahun';
}
