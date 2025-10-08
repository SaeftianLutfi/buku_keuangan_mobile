import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../controllers/laporan_controller.dart';

class LaporanChartScreen extends StatelessWidget {
  const LaporanChartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LaporanController(),
      child: const _ChartView(),
    );
  }
}

class _ChartView extends StatefulWidget {
  const _ChartView();

  @override
  State<_ChartView> createState() => _ChartViewState();
}

class _ChartViewState extends State<_ChartView> {
  String chartType = "Bar"; // default

  @override
  Widget build(BuildContext context) {
    return Consumer<LaporanController>(
      builder: (context, controller, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("Chart Laporan"),
            actions: [
              IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: controller.selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) controller.setDate(picked);
                },
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Filter Hari, Minggu, Bulan
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text("Hari"),
                      selected: controller.filterType == "Hari",
                      onSelected: (_) => controller.setFilter("Hari"),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text("Minggu"),
                      selected: controller.filterType == "Minggu",
                      onSelected: (_) => controller.setFilter("Minggu"),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text("Bulan"),
                      selected: controller.filterType == "Bulan",
                      onSelected: (_) => controller.setFilter("Bulan"),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Tombol Pilih Chart
                ToggleButtons(
                  isSelected: [
                    chartType == "Bar",
                    chartType == "Line",
                    chartType == "Pie",
                  ],
                  onPressed: (index) {
                    setState(() {
                      chartType = ["Bar", "Line", "Pie"][index];
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text("Bar"),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text("Line"),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text("Pie"),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Chart Dinamis
                Expanded(
                  child: _buildChart(chartType, controller),
                ),

                const SizedBox(height: 20),

                // Ringkasan total
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSummaryRow("Total Penjualan",
                            controller.totalPenjualan, Colors.green),
                        _buildSummaryRow(
                            "Total Belanja", controller.totalBelanja, Colors.red),
                        const Divider(),
                        _buildSummaryRow(
                          "Keuntungan",
                          controller.totalKeuntungan,
                          controller.totalKeuntungan >= 0
                              ? Colors.blue
                              : Colors.orange,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Chart dinamis
  Widget _buildChart(String type, LaporanController controller) {
    if (type == "Line") {
      return LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: controller.laporanData
                  .where((d) => d['tipe'] == 'Penjualan')
                  .map((d) => FlSpot(
                        d['tanggal'].millisecondsSinceEpoch.toDouble(),
                        d['jumlah'].toDouble(),
                      ))
                  .toList(),
              isCurved: true,
              color: Colors.green,
              barWidth: 3,
              dotData: const FlDotData(show: true),
            ),
          ],
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  DateTime date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
                  return Text(DateFormat("dd/MM").format(date),
                      style: const TextStyle(fontSize: 10));
                },
              ),
            ),
          ),
        ),
      );
    } else if (type == "Pie") {
        // Hitung jumlah penjualan per produk
        final Map<String, double> produkCounter = {};
        for (var d in controller.laporanData.where((d) => d['tipe'] == 'Penjualan')) {
          final idProduk = d['idProduk'];
          final jumlah = (d['jumlah'] as num).toDouble();
          final namaProduk = controller.getNamaProdukById(idProduk);

          if (produkCounter.containsKey(namaProduk)) {
            produkCounter[namaProduk] = produkCounter[namaProduk]! + jumlah;
          } else {
            produkCounter[namaProduk] = jumlah;
          }
        }

        // Konversi ke PieChartSectionData
        final List<PieChartSectionData> sections = [];
        final List<Color> colors = [
          Colors.green,
          Colors.blue,
          Colors.orange,
          Colors.purple,
          Colors.red,
          Colors.brown,
          Colors.teal,
        ];

        int colorIndex = 0;
        produkCounter.forEach((produk, total) {
          sections.add(
            PieChartSectionData(
              value: total,
              title: produk,
              color: colors[colorIndex % colors.length],
              radius: 60,
              titleStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          );
          colorIndex++;
        });

        return PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: 40,
            sectionsSpace: 2,
          ),
        );
    } else {
      // Default Bar Chart
      return BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: [
                controller.totalPenjualan,
                controller.totalBelanja,
                controller.totalKeuntungan
              ].reduce((a, b) => a > b ? a : b) +
              50,
          barGroups: [
            BarChartGroupData(x: 0, barRods: [
              BarChartRodData(
                  toY: controller.totalPenjualan, color: Colors.green, width: 20)
            ]),
            BarChartGroupData(x: 1, barRods: [
              BarChartRodData(
                  toY: controller.totalBelanja, color: Colors.red, width: 20)
            ]),
            BarChartGroupData(x: 2, barRods: [
              BarChartRodData(
                  toY: controller.totalKeuntungan,
                  color: Colors.blue,
                  width: 20)
            ]),
          ],
        ),
      );
    }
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
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
