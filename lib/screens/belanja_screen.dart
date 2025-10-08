// import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:csv/csv.dart';
import '../models/belanja_model.dart';
import '../models/penjualan_model.dart';
import '../utils/helpers.dart';

class BelanjaScreen extends StatefulWidget {
  const BelanjaScreen({super.key});

  @override
  State<BelanjaScreen> createState() => _BelanjaScreenState();
}

class _BelanjaScreenState extends State<BelanjaScreen> {
  Box<BelanjaModel>? belanjaBox;
  Box<PenjualanModel>? penjualanBox;

  final TextEditingController _keteranganController = TextEditingController();
  final TextEditingController _totalBiayaController = TextEditingController();
  final TextEditingController _tanggalBelanjaController = TextEditingController();

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  DateTime selectedDate = DateTime.now();

  int? _selectedIdPenjualan;

  @override
  void initState() {
    super.initState();
    _openBoxes();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  bool _isSameDay(DateTime d1, DateTime d2) =>
      d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;

  Future<void> _openBoxes() async {
    if (!Hive.isBoxOpen('belanjaBox')) {
      await Hive.openBox<BelanjaModel>('belanjaBox');
      if (!mounted) return;
    }
    if (!Hive.isBoxOpen('penjualanBox')) {
      await Hive.openBox<PenjualanModel>('penjualanBox');
      if (!mounted) return;
    }
    setState(() {
      belanjaBox = Hive.box<BelanjaModel>('belanjaBox');
      penjualanBox = Hive.box<PenjualanModel>('penjualanBox');
    });
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  void _showDetailPenjualan(int idPenjualan) {
    final penjualan = penjualanBox!.values.firstWhere(
      (p) => p.idPenjualan == idPenjualan,
      orElse: () => PenjualanModel(
        idPenjualan: 0,
        idProduk: 0,
        jumlah: 0,
        totalHarga: 0,
        pembayaran: 0,
        metodePembayaran: '-',
        kembalian: 0,
        tanggalPenjualan: DateTime.now(),
      ),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Detail Penjualan #${penjualan.idPenjualan}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID Produk: ${penjualan.idProduk}'),
            Text('Jumlah: ${penjualan.jumlah}'),
            Text('Total Harga: ${Helpers.formatRupiah(penjualan.totalHarga)}'),
            Text('Pembayaran: ${Helpers.formatRupiah(penjualan.pembayaran)}'),
            Text('Metode: ${penjualan.metodePembayaran}'),
            Text('Kembalian: ${Helpers.formatRupiah(penjualan.kembalian)}'),
            Text('Tanggal: ${DateFormat('dd/MM/yyyy').format(penjualan.tanggalPenjualan)}'),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Tutup'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showBelanjaDialog({BelanjaModel? belanja, int? index}) {
    if (penjualanBox == null || penjualanBox!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data penjualan kosong, isi dulu data penjualan')),
      );
      return;
    }

    // Ambil tanggal penjualan unik dari semua penjualan
    List<DateTime> uniqueTanggalPenjualan = penjualanBox!.values
        .map((p) => DateTime(p.tanggalPenjualan.year, p.tanggalPenjualan.month, p.tanggalPenjualan.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a)); // urut terbaru ke lama

    DateTime? selectedTanggalPenjualan;
    if (belanja != null) {
      final penjualanTerkait = penjualanBox!.values.firstWhere(
        (p) => p.idPenjualan == belanja.idPenjualan,
        orElse: () => penjualanBox!.values.first,
      );
      selectedTanggalPenjualan = DateTime(
        penjualanTerkait.tanggalPenjualan.year,
        penjualanTerkait.tanggalPenjualan.month,
        penjualanTerkait.tanggalPenjualan.day,
      );
      _keteranganController.text = belanja.keterangan;
      _totalBiayaController.text = Helpers.formatRupiah(belanja.totalBiaya, withSymbol: false);
      _tanggalBelanjaController.text = DateFormat('dd/MM/yyyy').format(belanja.tanggalBelanja);
    } else {
      selectedTanggalPenjualan = uniqueTanggalPenjualan.isNotEmpty ? uniqueTanggalPenjualan.first : null;
      _keteranganController.clear();
      _totalBiayaController.clear();
      _tanggalBelanjaController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    }

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          // Fungsi hitung total biaya belanja di tanggal yang dipilih (kecuali data yang sedang diedit)
          int hitungTotalBiayaBelanja(DateTime tanggal) {
            return belanjaBox!.values
                .where((b) =>
                    _isSameDay(b.tanggalBelanja, tanggal) &&
                    (belanja == null || b.idBelanja != belanja.idBelanja)) // kecuali data yang diedit
                .fold<int>(0, (sum, b) => sum + b.totalBiaya);
          }

          // Hitung dana modal total penjualan tanggal itu
          int hitungDanaModal() {
            if (selectedTanggalPenjualan == null) return 0;
            final totalPenjualan = penjualanBox!.values
                .where((p) {
                  final pDate = DateTime(p.tanggalPenjualan.year, p.tanggalPenjualan.month, p.tanggalPenjualan.day);
                  return pDate == selectedTanggalPenjualan;
                })
                .fold<int>(0, (sum, p) => sum + p.totalHarga);

            final totalBelanja = hitungTotalBiayaBelanja(selectedTanggalPenjualan!);

            return totalPenjualan - totalBelanja; // sisa dana yang tersedia
          }

          final danaModal = hitungDanaModal();

          return AlertDialog(
            title: Text(belanja == null ? 'Tambah Belanja' : 'Edit Belanja'),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  DropdownButtonFormField<DateTime>(
                    decoration: const InputDecoration(labelText: 'Tanggal Penjualan'),
                    value: selectedTanggalPenjualan,
                    items: uniqueTanggalPenjualan.map((date) {
                      return DropdownMenuItem<DateTime>(
                        value: date,
                        child: Text(DateFormat('dd/MM/yyyy').format(date)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setStateDialog(() {
                        selectedTanggalPenjualan = value;
                        if (value != null) {
                          final firstPenjualan = penjualanBox!.values.firstWhere((p) {
                            final dt = DateTime(p.tanggalPenjualan.year, p.tanggalPenjualan.month, p.tanggalPenjualan.day);
                            return dt == value;
                          });
                          _selectedIdPenjualan = firstPenjualan.idPenjualan;
                        } else {
                          _selectedIdPenjualan = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _tanggalBelanjaController,
                    readOnly: true,
                    decoration: const InputDecoration(labelText: 'Tanggal Belanja'),
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateFormat('dd/MM/yyyy').parse(_tanggalBelanjaController.text),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setStateDialog(() {
                          _tanggalBelanjaController.text = DateFormat('dd/MM/yyyy').format(picked);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Text('Dana Modal (sisa dana tersedia): ${Helpers.formatRupiah(danaModal)}'),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _keteranganController,
                    decoration: const InputDecoration(labelText: 'Keterangan'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _totalBiayaController,
                    decoration: const InputDecoration(labelText: 'Total Biaya'),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
                      if (cleaned.isEmpty) {
                        _totalBiayaController.clear();
                        return;
                      }
                      final numeric = int.parse(cleaned);
                      final formatted = Helpers.formatRupiah(numeric, withSymbol: false);
                      if (formatted != _totalBiayaController.text) {
                        _totalBiayaController.value = TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(offset: formatted.length),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: const Text('Batal'),
                onPressed: () => Navigator.pop(context),
              ),
              ElevatedButton(
                child: const Text('Simpan'),
                onPressed: () {
                  final keterangan = _keteranganController.text.trim();
                  final totalBiaya = int.tryParse(
                          _totalBiayaController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
                      0;

                  if (keterangan.isEmpty || totalBiaya <= 0 || _selectedIdPenjualan == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Input tidak valid!')),
                    );
                    return;
                  }

                  if (totalBiaya > danaModal) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Total biaya melebihi dana modal tersedia!')),
                    );
                    return;
                  }

                  // final penjualanData = penjualanBox!.values.firstWhere(
                  //   (p) => p.idPenjualan == _selectedIdPenjualan,
                  // );

                  DateTime tanggalBelanjaFinal =
                      DateFormat('dd/MM/yyyy').parse(_tanggalBelanjaController.text);

                  int idBelanja = belanja != null
                      ? belanja.idBelanja
                      : (belanjaBox!.isNotEmpty
                          ? belanjaBox!.values
                                  .map((b) => b.idBelanja)
                                  .reduce((a, b) => a > b ? a : b) +
                              1
                          : 1);

                  final keuntungan = danaModal - totalBiaya;

                  final belanjaBaru = BelanjaModel(
                    idBelanja: idBelanja,
                    idPenjualan: _selectedIdPenjualan!,
                    keterangan: keterangan,
                    totalBiaya: totalBiaya,
                    dana: danaModal,
                    keuntungan: keuntungan,
                    tanggalBelanja: tanggalBelanjaFinal,
                  );

                  if (belanja == null) {
                    belanjaBox!.add(belanjaBaru);
                  } else {
                    belanjaBox!.putAt(index!, belanjaBaru);
                  }

                  Navigator.pop(context);
                },
              ),
            ],
          );
        },
      ),
    );
  }


  void _hapusBelanja(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Yakin ingin menghapus data ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              belanjaBox!.deleteAt(index);
              Navigator.pop(context);
            },
            child: const Text('Hapus'),
          )
        ],
      ),
    );
  }

  // void _exportCSV() async {
  //   final List<List<dynamic>> rows = [];
  //   rows.add(['ID Belanja', 'ID Penjualan', 'Keterangan', 'Total Biaya', 'Dana', 'Keuntungan', 'Tanggal Belanja']);

  //   for (var b in belanjaBox!.values) {
  //     rows.add([
  //       b.idBelanja,
  //       b.idPenjualan,
  //       b.keterangan,
  //       b.totalBiaya,
  //       b.dana,
  //       b.keuntungan,
  //       DateFormat('dd/MM/yyyy').format(b.tanggalBelanja),
  //     ]);
  //   }

  //   String csvData = const ListToCsvConverter().convert(rows);

  //   final dir = await getApplicationDocumentsDirectory();
  //   final file = File('${dir.path}/data_belanja.csv');
  //   await file.writeAsString(csvData);

  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(content: Text('Data berhasil diexport: ${file.path}')),
  //   );
  // }

  List<BelanjaModel> _getFilteredData(Box<BelanjaModel> box) {
    final filteredByDate = box.values.where((b) => _isSameDay(b.tanggalBelanja, selectedDate));

    if (_searchQuery.isEmpty) {
      return filteredByDate.toList();
    }

    return filteredByDate.where((b) {
      final keteranganLower = b.keterangan.toLowerCase();
      final idBelanjaStr = b.idBelanja.toString();

      return keteranganLower.contains(_searchQuery) || idBelanjaStr.contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (belanjaBox == null || penjualanBox == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Belanja'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _pickDate,
          ),
          // IconButton(
          //   icon: const Icon(Icons.download),
          //   onPressed: _exportCSV,
          // ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari belanja...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: belanjaBox!.listenable(),
        builder: (context, Box<BelanjaModel> box, _) {
          final filteredData = _getFilteredData(box);
          if (filteredData.isEmpty) {
            return Center(
              child: Text('Tidak ada data pada ${DateFormat('dd MMM yyyy', 'id_ID').format(selectedDate)}'),
            );
          }
          return ListView.builder(
            itemCount: filteredData.length,
            itemBuilder: (context, index) {
              final belanja = filteredData[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  title: GestureDetector(
                    onTap: () => _showDetailPenjualan(belanja.idPenjualan),
                    child: Text(
                      'ID: ${belanja.idBelanja} - Penjualan: ${belanja.idPenjualan}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ),
                  subtitle: Text(
                    'Keterangan: ${belanja.keterangan}\n'
                    'Total Biaya: ${Helpers.formatRupiah(belanja.totalBiaya)}\n'
                    'Dana: ${Helpers.formatRupiah(belanja.dana)}\n'
                    'Keuntungan: ${Helpers.formatRupiah(belanja.keuntungan)}\n'
                    'Tanggal Belanja: ${DateFormat('dd/MM/yyyy').format(belanja.tanggalBelanja)}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showBelanjaDialog(belanja: belanja, index: box.values.toList().indexOf(belanja)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _hapusBelanja(box.values.toList().indexOf(belanja)),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBelanjaDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Belanja'),
      ),
    );
  }
}
