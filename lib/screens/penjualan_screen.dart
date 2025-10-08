import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/penjualan_model.dart';
import '../models/produk_model.dart';
import '../utils/helpers.dart';

class PenjualanScreen extends StatefulWidget {
  const PenjualanScreen({super.key});

  @override
  State<PenjualanScreen> createState() => _PenjualanScreenState();
}

class _PenjualanScreenState extends State<PenjualanScreen> {
  late Box<PenjualanModel> penjualanBox;
  late Box<ProdukModel> produkBox;
  DateTime selectedDate = DateTime.now();

  // Controller dan variabel untuk search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    penjualanBox = Hive.box<PenjualanModel>('penjualanBox');
    produkBox = Hive.box<ProdukModel>('produkBox');

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  bool _isSameDay(DateTime d1, DateTime d2) =>
      d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;

  String _formatTanggal(DateTime date) =>
      DateFormat('dd MMM yyyy', 'id_ID').format(date);

  double _hitungTotalHargaDenganFee(ProdukModel produk, int jumlah) {
    final harga = produk.harga.toDouble();
    final fee = produk.fee / 100;
    return (harga + harga * fee) * jumlah;
  }

  void _showPenjualanDialog({PenjualanModel? data, int? editIndex}) {
    final formKey = GlobalKey<FormState>();

    int? idProduk = data?.idProduk;
    int jumlah = data?.jumlah ?? 1;
    String metodePembayaran = data?.metodePembayaran ?? "Tunai";
    int pembayaran = data?.pembayaran ?? 0;
    int kembalian = data?.kembalian ?? 0;
    int totalHarga = data?.totalHarga ?? 0;

    final jumlahController = TextEditingController(text: jumlah.toString());
    final pembayaranController =
        TextEditingController(text: pembayaran.toString());
    final kembalianController =
        TextEditingController(text: Helpers.formatRupiah(kembalian));

    void hitungKembalian(StateSetter setStateDialog) {
      if (idProduk != null) {
        final produk = produkBox.values.firstWhere((p) => p.idProduk == idProduk);
        totalHarga = _hitungTotalHargaDenganFee(produk, jumlah).toInt();
        kembalian = pembayaran - totalHarga;
        kembalianController.text = Helpers.formatRupiah(kembalian);
        setStateDialog(() {});
      }
    }

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text(data == null ? "Tambah Penjualan" : "Edit Penjualan"),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      isExpanded: true,
                      value: idProduk,
                      decoration: const InputDecoration(labelText: "Pilih Produk"),
                      items: produkBox.values.map((p) {
                        return DropdownMenuItem<int>(
                          value: p.idProduk,
                          child: Text(
                            "${p.namaProduk} | Fee: ${p.fee}% | Harga: ${Helpers.formatRupiah(p.harga)}",
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        idProduk = val;
                        hitungKembalian(setStateDialog);
                      },
                      validator: (val) => val == null ? "Wajib pilih produk" : null,
                    ),
                    TextFormField(
                      controller: jumlahController,
                      decoration: const InputDecoration(labelText: "Jumlah"),
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        jumlah = int.tryParse(val) ?? 1;
                        hitungKembalian(setStateDialog);
                      },
                    ),
                    const SizedBox(height: 8),
                    const Text("Metode Pembayaran"),
                    RadioListTile<String>(
                      title: const Text("Tunai"),
                      value: "Tunai",
                      groupValue: metodePembayaran,
                      onChanged: (val) =>
                          setStateDialog(() => metodePembayaran = val!),
                    ),
                    RadioListTile<String>(
                      title: const Text("Non-Tunai"),
                      value: "Non-Tunai",
                      groupValue: metodePembayaran,
                      onChanged: (val) =>
                          setStateDialog(() => metodePembayaran = val!),
                    ),
                    TextFormField(
                      controller: pembayaranController,
                      decoration: const InputDecoration(labelText: "Pembayaran"),
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        pembayaran = int.tryParse(val) ?? 0;
                        hitungKembalian(setStateDialog);
                      },
                    ),
                    TextFormField(
                      controller: kembalianController,
                      readOnly: true,
                      decoration: const InputDecoration(labelText: "Kembalian"),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                child: const Text("Batal"),
                onPressed: () => Navigator.pop(context),
              ),
              ElevatedButton(
                child: const Text("Simpan"),
                onPressed: () {
                  if (formKey.currentState!.validate() && idProduk != null) {
                    final newData = PenjualanModel(
                      idPenjualan:
                          data?.idPenjualan ?? DateTime.now().millisecondsSinceEpoch,
                      idProduk: idProduk!,
                      jumlah: jumlah,
                      totalHarga: totalHarga,
                      pembayaran: pembayaran,
                      metodePembayaran: metodePembayaran,
                      kembalian: kembalian,
                      tanggalPenjualan: data?.tanggalPenjualan ?? selectedDate,
                    );

                    if (editIndex != null) {
                      penjualanBox.putAt(editIndex, newData);
                    } else {
                      penjualanBox.add(newData);
                    }
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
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

  // Fungsi untuk filter data sesuai tanggal dan search query
  List<PenjualanModel> _filterData(List<PenjualanModel> data) {
    final filteredByDate =
        data.where((p) => _isSameDay(p.tanggalPenjualan, selectedDate));

    if (_searchQuery.isEmpty) {
      return filteredByDate.toList();
    }

    return filteredByDate.where((pnj) {
      final produk = produkBox.values.firstWhere(
        (p) => p.idProduk == pnj.idProduk,
        orElse: () => ProdukModel(
          idProduk: 0,
          namaProduk: "Tidak ditemukan",
          harga: 0,
          fee: 0,
          tanggalInput: DateTime.now(),
        ),
      );

      final namaProduk = produk.namaProduk.toLowerCase();
      final metode = pnj.metodePembayaran.toLowerCase();

      return namaProduk.contains(_searchQuery) ||
          metode.contains(_searchQuery);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!Hive.isBoxOpen('penjualanBox') || !Hive.isBoxOpen('produkBox')) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Penjualan'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _pickDate,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama produk atau metode pembayaran...',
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPenjualanDialog(),
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: penjualanBox.listenable(),
        builder: (context, Box<PenjualanModel> box, _) {
          final dataList = _filterData(box.values.toList());

          if (dataList.isEmpty) {
            return Center(
              child: Text("Tidak ada data pada ${_formatTanggal(selectedDate)}"),
            );
          }

          return ListView.builder(
            itemCount: dataList.length,
            itemBuilder: (context, index) {
              final pnj = dataList[index];
              final produk = produkBox.values.firstWhere(
                (p) => p.idProduk == pnj.idProduk,
                orElse: () => ProdukModel(
                  idProduk: 0,
                  namaProduk: "Tidak ditemukan",
                  harga: 0,
                  fee: 0,
                  tanggalInput: DateTime.now(),
                ),
              );
              final totalHarga = _hitungTotalHargaDenganFee(produk, pnj.jumlah);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(produk.namaProduk,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Jumlah: ${pnj.jumlah}'),
                      Text('Total Harga: ${Helpers.formatRupiah(totalHarga.toInt())}'),
                      Text('Metode: ${pnj.metodePembayaran}'),
                      Text('Bayar: ${Helpers.formatRupiah(pnj.pembayaran)}'),
                      Text('Kembalian: ${Helpers.formatRupiah(pnj.kembalian)}'),
                      Text('Tanggal: ${_formatTanggal(pnj.tanggalPenjualan)}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          final originalIndex =
                              penjualanBox.values.toList().indexOf(pnj);
                          _showPenjualanDialog(
                            data: pnj,
                            editIndex: originalIndex,
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          final originalIndex =
                              penjualanBox.values.toList().indexOf(pnj);
                          penjualanBox.deleteAt(originalIndex);
                        },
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
