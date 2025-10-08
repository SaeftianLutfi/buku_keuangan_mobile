import 'package:intl/intl.dart';

class Helpers {
  /// Format angka menjadi format mata uang Indonesia
  static String formatRupiah(num number, {bool withSymbol = true}) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: withSymbol ? 'Rp ' : '', decimalDigits: 0);
    return formatter.format(number);
  }

  /// Validasi apakah string kosong atau hanya whitespace
  static bool isEmpty(String? value) {
    return value == null || value.trim().isEmpty;
  }

  /// Validasi apakah string bisa dikonversi menjadi integer
  static bool isNumeric(String? value) {
    if (value == null) return false;
    return int.tryParse(value) != null;
  }

  /// Mengubah string ke integer dengan nilai default jika gagal
  static int toInt(String? value, {int defaultValue = 0}) {
    return int.tryParse(value ?? '') ?? defaultValue;
  }

  /// Mengubah DateTime ke format yang lebih ringkas (dd/MM/yyyy)
  static String formatShortDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Capitalize huruf pertama pada string
  static String capitalize(String input) {
    if (input.isEmpty) return '';
    return input[0].toUpperCase() + input.substring(1);
  }

  String formatCurrency(int value) {
    final format = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return format.format(value);
  }
}
