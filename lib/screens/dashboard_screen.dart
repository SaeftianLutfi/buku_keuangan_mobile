import 'package:flutter/material.dart';
import 'belanja_screen.dart';
import 'penjualan_screen.dart';
import 'laporan_screen.dart';
import 'produk_screen.dart';
import '../services/backup_services.dart'; // ✅ Import backup
import 'package:hive/hive.dart';
import '../models/penjualan_model.dart';
import '../models/belanja_model.dart';
import '../models/produk_model.dart';
import '../models/laporan_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          '📊 Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        elevation: 4,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildDashboardCard(
              context,
              title: 'Catat Belanja',
              icon: Icons.shopping_cart,
              colors: [Colors.orange, Colors.deepOrangeAccent],
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const BelanjaScreen()));
              },
            ),
            _buildDashboardCard(
              context,
              title: 'Catat Penjualan',
              icon: Icons.point_of_sale,
              colors: [Colors.green, Colors.teal],
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PenjualanScreen()));
              },
            ),
            _buildDashboardCard(
              context,
              title: 'Lihat Laporan',
              icon: Icons.bar_chart,
              colors: [Colors.blue, Colors.indigo],
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LaporanScreen()));
              },
            ),
            _buildDashboardCard(
              context,
              title: 'Kelola Produk',
              icon: Icons.inventory,
              colors: [Colors.purple, Colors.deepPurpleAccent],
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ProdukScreen()));
              },
            ),
            _buildDashboardCard(
              context,
              title: 'Backup Data', // ✅ Menu backup
              icon: Icons.backup,
              colors: [Colors.red, Colors.deepOrange],
              onTap: () async {
                try {
                  // 🔥 Ambil semua box Hive
                  var produkBox = Hive.box<ProdukModel>("produkBox");
                  var penjualanBox = Hive.box<PenjualanModel>("penjualanBox");
                  var belanjaBox = Hive.box<BelanjaModel>("belanjaBox");
                  var laporanBox = Hive.box<LaporanModel>("laporanBox");

                  // 🔄 Tampilkan loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const Center(child: CircularProgressIndicator()),
                  );

                  // 🚀 Jalankan backup
                  Map<String, String> result = await BackupService.backupAll(
                    produkBox: produkBox,
                    penjualanBox: penjualanBox,
                    belanjaBox: belanjaBox,
                    laporanBox: laporanBox,
                  );

                  if (context.mounted) {
                    Navigator.pop(context); // tutup loading

                    // 📂 Tampilkan dialog sukses
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("✅ Backup Berhasil"),
                        content: Text(
                          result.entries
                              .map((e) =>
                                  "${e.key}: Download/${e.value.split('/').last}")
                              .join("\n\n"),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text("OK"),
                          ),
                        ],
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(context); // tutup loading jika error
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("❌ Backup Gagal"),
                        content: Text("Terjadi kesalahan:\n$e"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text("OK"),
                          ),
                        ],
                      ),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 50, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(color: Colors.black26, blurRadius: 3),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
