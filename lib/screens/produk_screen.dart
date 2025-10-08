import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
// import 'package:intl/intl.dart';

import '../models/produk_model.dart';
import '../widgets/input_field.dart';
import '../utils/helpers.dart';
import '../utils/date_helper.dart';

class ProdukScreen extends StatefulWidget {
  const ProdukScreen({super.key});

  @override
  State<ProdukScreen> createState() => _ProdukScreenState();
}

class _ProdukScreenState extends State<ProdukScreen> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _feeController = TextEditingController();

  // Tambahan untuk search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  Box<ProdukModel>? _produkBox;

  @override
  void initState() {
    super.initState();
    _openProdukBox();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  Future<void> _openProdukBox() async {
    if (!Hive.isBoxOpen('produkBox')) {
      _produkBox = await Hive.openBox<ProdukModel>('produkBox');
    } else {
      _produkBox = Hive.box<ProdukModel>('produkBox');
    }
    setState(() {});
  }

  void _tambahAtauUpdateProduk({int? index}) {
    if (_namaController.text.trim().isEmpty || _hargaController.text.trim().isEmpty) {
      _showError("Nama produk dan harga tidak boleh kosong.");
      return;
    }

    final hargaValue = int.tryParse(_hargaController.text);
    if (hargaValue == null || hargaValue <= 0) {
      _showError("Harga harus berupa angka lebih dari 0.");
      return;
    }

    final feeValue = double.tryParse(_feeController.text.isEmpty ? "0" : _feeController.text);
    if (feeValue == null || feeValue < 0 || feeValue > 100) {
      _showError("Fee harus berupa angka 0–100.");
      return;
    }

    final produk = ProdukModel(
      idProduk: index == null
          ? DateTime.now().millisecondsSinceEpoch
          : _produkBox!.getAt(index)!.idProduk,
      namaProduk: _namaController.text.trim(),
      harga: hargaValue,
      fee: feeValue.toInt(),
      tanggalInput: DateTime.now(),
    );

    if (index == null) {
      _produkBox!.add(produk);
    } else {
      _produkBox!.putAt(index, produk);
    }

    _namaController.clear();
    _hargaController.clear();
    _feeController.clear();
    Navigator.of(context).pop();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _hapusProduk(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Produk"),
        content: const Text("Yakin ingin menghapus produk ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              _produkBox!.deleteAt(index);
              Navigator.pop(context);
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }

  void _tampilkanDialogProduk({int? index}) {
    if (index != null) {
      final produk = _produkBox!.getAt(index)!;
      _namaController.text = produk.namaProduk;
      _hargaController.text = produk.harga.toString();
      _feeController.text = produk.fee.toString();
    } else {
      _namaController.clear();
      _hargaController.clear();
      _feeController.clear();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(index == null ? 'Tambah Produk' : 'Edit Produk'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InputField(
                controller: _namaController,
                label: 'Nama Produk',
              ),
              const SizedBox(height: 10),
              InputField(
                controller: _hargaController,
                label: 'Harga Produk',
                keyboardType: TextInputType.number,
              ),
              InputField(
                controller: _feeController,
                label: 'Fee (%)',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.save),
            label: const Text('Simpan'),
            onPressed: () => _tambahAtauUpdateProduk(index: index),
          ),
        ],
      ),
    );
  }

  List<ProdukModel> _getFilteredProduk() {
    if (_searchQuery.isEmpty) {
      return _produkBox!.values.toList();
    }
    return _produkBox!.values.where((produk) {
      final nama = produk.namaProduk.toLowerCase();
      final hargaStr = Helpers.formatRupiah(produk.harga).toLowerCase();
      final feeStr = produk.fee.toString();
      final tanggalStr = DateHelper.formatTanggal(produk.tanggalInput).toLowerCase();
      return nama.contains(_searchQuery) ||
          hargaStr.contains(_searchQuery) ||
          feeStr.contains(_searchQuery) ||
          tanggalStr.contains(_searchQuery);
    }).toList();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _feeController.dispose();
    _searchController.dispose();  // dispose search controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_produkBox == null || !_produkBox!.isOpen) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Produk'),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama, harga, fee, tanggal...',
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tampilkanDialogProduk(),
        icon: const Icon(Icons.add),
        label: const Text("Tambah"),
      ),
      body: ValueListenableBuilder(
        valueListenable: _produkBox!.listenable(),
        builder: (context, Box<ProdukModel> box, _) {
          final filteredProduk = _getFilteredProduk();

          if (filteredProduk.isEmpty) {
            return const Center(child: Text("Tidak ada produk yang cocok."));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(10),
            itemCount: filteredProduk.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final produk = filteredProduk[index];

              // Cari index asli dari produk untuk edit & hapus
              final asliIndex = box.values.toList().indexOf(produk);

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(
                    produk.namaProduk,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    'Harga: ${Helpers.formatRupiah(produk.harga)}\n'
                    'Fee: ${produk.fee}%\n'
                    'Tanggal: ${DateHelper.formatTanggal(produk.tanggalInput)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _tampilkanDialogProduk(index: asliIndex),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _hapusProduk(asliIndex),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
