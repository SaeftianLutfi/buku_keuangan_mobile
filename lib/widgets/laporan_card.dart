import 'package:flutter/material.dart';
import '../../models/laporan_model.dart';
import '../utils/date_helper.dart';
import '../utils/helpers.dart';

class LaporanCard extends StatelessWidget {
  final LaporanModel laporan;

  const LaporanCard({super.key, required this.laporan});

  @override
  Widget build(BuildContext context) {
    final isPenjualan = laporan.sumber.toLowerCase() == 'penjualan';
    final nominal = isPenjualan ? laporan.totalPendapatan : laporan.totalBiaya;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(
          isPenjualan ? Icons.trending_up : Icons.trending_down,
          color: isPenjualan ? Colors.green : Colors.red,
          size: 32,
        ),
        title: Text(
          laporan.keterangan,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              DateHelper.formatTanggal(laporan.tanggal),
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              isPenjualan
                  ? "Pendapatan: Rp${Helpers.formatRupiah(nominal)}"
                  : "Biaya: Rp${Helpers.formatRupiah(nominal)}",
            ),
          ],
        ),
        trailing: Text(
          "Rp${Helpers.formatRupiah(laporan.keuntungan)}",
          style: TextStyle(
            color: laporan.keuntungan >= 0 ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
