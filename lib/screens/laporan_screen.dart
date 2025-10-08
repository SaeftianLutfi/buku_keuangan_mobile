import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'laporan_chart_screen.dart';
import '../controllers/laporan_controller.dart';

class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LaporanController(), // Provider lokal hanya untuk halaman ini
      child: const _LaporanView(),
    );
  }
}

class _LaporanView extends StatelessWidget {
  const _LaporanView();

  @override
  Widget build(BuildContext context) {
    return Consumer<LaporanController>(
      builder: (context, controller, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Laporan Keuangan'),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) => controller.setFilter(value),
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'Hari',
                    child: Text('Hari'),
                  ),
                  PopupMenuItem(
                    value: 'Minggu',
                    child: Text('Minggu'),
                  ),
                  PopupMenuItem(
                    value: 'Bulan',
                    child: Text('Bulan'),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    controller.setDate(picked);
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.bar_chart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LaporanChartScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Ringkasan
              Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildSummaryRow(
                        'Total Penjualan',
                        controller.totalPenjualan,
                        Colors.green,
                      ),
                      _buildSummaryRow(
                        'Total Belanja',
                        controller.totalBelanja,
                        Colors.red,
                      ),
                      const Divider(),
                      _buildSummaryRow(
                        'Keuntungan',
                        controller.totalKeuntungan,
                        controller.totalKeuntungan >= 0
                            ? Colors.blue
                            : Colors.orange,
                      ),
                    ],
                  ),
                ),
              ),

              // List Laporan
              Expanded(
                child: controller.laporanData.isEmpty
                    ? const Center(child: Text('Tidak ada data laporan'))
                    : ListView.builder(
                        itemCount: controller.laporanData.length,
                        itemBuilder: (context, index) {
                          final item = controller.laporanData[index];
                          return ListTile(
                            leading: Icon(
                              item['tipe'] == 'Penjualan'
                                  ? Icons.arrow_upward
                                  : Icons.arrow_downward,
                              color: item['tipe'] == 'Penjualan'
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            title: Text(item['deskripsi']),
                            subtitle: Text(
                              DateFormat('dd MMM yyyy').format(item['tanggal']),
                            ),
                            trailing: Text(
                              NumberFormat.currency(
                                locale: 'id',
                                symbol: 'Rp ',
                                decimalDigits: 0,
                              ).format(item['jumlah']),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: item['tipe'] == 'Penjualan'
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(String title, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            NumberFormat.currency(
              locale: 'id',
              symbol: 'Rp ',
              decimalDigits: 0,
            ).format(value),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
