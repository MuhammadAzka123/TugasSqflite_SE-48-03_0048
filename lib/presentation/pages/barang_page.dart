import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite_app/presentation/controller/barang_controller.dart';
import 'package:sqflite_app/model/barang.dart';

class BarangPage extends StatelessWidget {
  const BarangPage({super.key});

  Future<void> formBarang(
    BuildContext context,
    BarangController controller, {
    Barang? barang,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return BarangFormDialog(
          barang: barang,
          onSubmit: (data) async {
            if (barang == null) {
              await controller.tambahBarang(data);
            } else {
              await controller.ubahBarang(data);
            }
          },
        );
      },
    );
  }

  Future<void> konfirmasiHapus(
    BuildContext context,
    BarangController controller,
    Barang barang,
  ) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Hapus Barang"),
          content: Text("Apakah kamu yakin ingin menghapus ${barang.nama}?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text("Hapus"),
            ),
          ],
        );
      },
    );

    if (yakin == true && barang.id != null) {
      await controller.hapusBarang(barang.id!, barang.nama);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BarangController>();

    return Scaffold(
      appBar: AppBar(title: const Text("Barang Home")),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "Daftar Barang",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.listBarang.isEmpty) {
                return const Center(child: Text("Belum ada data"));
              }

              return ListView.builder(
                itemCount: controller.listBarang.length,
                itemBuilder: (context, index) {
                  final barang = controller.listBarang[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: ListTile(
                      title: Text(barang.nama),
                      subtitle: Text(
                        "Harga: ${barang.harga}\nStok: ${barang.stok}",
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              formBarang(context, controller, barang: barang);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              konfirmasiHapus(context, controller, barang);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          formBarang(context, controller);
        },
        tooltip: "Tambah Barang",
        child: const Icon(Icons.add),
      ),
    );
  }
}

class BarangFormDialog extends StatefulWidget {
  final Barang? barang;
  final Future<void> Function(Barang data) onSubmit;

  const BarangFormDialog({super.key, this.barang, required this.onSubmit});

  @override
  State<BarangFormDialog> createState() => _BarangFormDialogState();
}

class _BarangFormDialogState extends State<BarangFormDialog> {
  late final TextEditingController namaController;
  late final TextEditingController hargaController;
  late final TextEditingController stokController;

  @override
  void initState() {
    super.initState();

    namaController = TextEditingController(text: widget.barang?.nama ?? '');

    hargaController = TextEditingController(
      text: widget.barang?.harga.toString() ?? '',
    );

    stokController = TextEditingController(
      text: widget.barang?.stok.toString() ?? '',
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    hargaController.dispose();
    stokController.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    final nama = namaController.text.trim();
    final harga = int.tryParse(hargaController.text);
    final stok = int.tryParse(stokController.text);

    if (nama.isEmpty || harga == null || stok == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua data harus diisi dengan benar")),
      );
      return;
    }

    final data = Barang(
      id: widget.barang?.id,
      nama: nama,
      harga: harga,
      stok: stok,
    );

    Navigator.pop(context);

    await widget.onSubmit(data);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.barang == null ? "Tambah Barang" : "Edit Barang"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: namaController,
              decoration: const InputDecoration(labelText: "Nama Barang"),
            ),
            TextField(
              controller: hargaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Harga"),
            ),
            TextField(
              controller: stokController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Stok"),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text("Batal"),
        ),
        ElevatedButton(
          onPressed: simpan,
          child: Text(widget.barang == null ? "Simpan" : "Simpan Perubahan"),
        ),
      ],
    );
  }
}
