import 'package:intl/intl.dart';

class DateHelper {
  /// Format tanggal penuh: 29 Juli 2025
  static String formatTanggal(DateTime date) {
    return DateFormat('d MMMM yyyy', 'id_ID').format(date);
  }

  /// Format bulan: Juli 2025
  static String formatBulan(DateTime date) {
    return DateFormat('MMMM yyyy', 'id_ID').format(date);
  }

  /// Format minggu: Minggu ke-3 Juli 2025
  static String formatMinggu(DateTime date) {
    int minggu = ((date.day - 1) ~/ 7) + 1;
    String namaBulan = DateFormat('MMMM', 'id_ID').format(date);
    return 'Minggu ke-$minggu $namaBulan ${date.year}';
  }

  /// Format tahun: 2025
  static String formatTahun(DateTime date) {
    return date.year.toString();
  }

  /// Mendapatkan minggu keberapa dari suatu tanggal
  static int getMingguKe(DateTime date) {
    return ((date.day - 1) ~/ 7) + 1;
  }

  /// Mengubah tanggal ke awal hari (jam 00:00:00)
  static DateTime atStartOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Bandingkan dua tanggal apakah di hari yang sama
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Bandingkan apakah dalam bulan yang sama
  static bool isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  /// Bandingkan apakah dalam minggu yang sama (berdasarkan logika aplikasi)
  static bool isSameWeek(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        getMingguKe(a) == getMingguKe(b);
  }

  /// Bandingkan apakah dalam tahun yang sama
  static bool isSameYear(DateTime a, DateTime b) {
    return a.year == b.year;
  }
}
