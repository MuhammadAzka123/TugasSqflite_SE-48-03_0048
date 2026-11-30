import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite_app/data/repo/barang_repo.dart';
import 'package:sqflite_app/model/barang.dart';

class BarangController extends GetxController {
  final BarangRepo repo;

  BarangController({required this.repo});

  var listBarang = <Barang>[].obs;

  @override
  void onInit() {
    super.onInit();
    getBarang();
  }

  Future<void> getBarang() async {
    try {
      listBarang.value = await repo.getAll();
    } catch (e) {
      Get.snackbar("Error", "Error. $e", backgroundColor: Colors.red);
    }
  }

  Future<void> tambahBarang(Barang barang) async {
    try {
      await repo.insert(barang);
      await getBarang();

      Get.snackbar(
        "Success",
        "Data ${barang.nama} berhasil ditambahkan",
        backgroundColor: Colors.green,
      );
    } catch (e) {
      Get.snackbar("Error", "Error. $e", backgroundColor: Colors.red);
    }
  }

  Future<void> ubahBarang(Barang barang) async {
    try {
      final hasil = await repo.update(barang);

      if (hasil > 0) {
        await getBarang();

        Get.snackbar(
          "Success",
          "Data ${barang.nama} berhasil diubah",
          backgroundColor: Colors.green,
        );
      } else {
        Get.snackbar(
          "Info",
          "Data barang tidak ditemukan",
          backgroundColor: Colors.orange,
        );
      }
    } catch (e) {
      Get.snackbar("Error", "Error. $e", backgroundColor: Colors.red);
    }
  }

  Future<void> hapusBarang(int id, String nama) async {
    try {
      final hasil = await repo.delete(id);

      if (hasil > 0) {
        await getBarang();

        Get.snackbar(
          "Success",
          "Data $nama berhasil dihapus",
          backgroundColor: Colors.green,
        );
      } else {
        Get.snackbar(
          "Info",
          "Data barang tidak ditemukan",
          backgroundColor: Colors.orange,
        );
      }
    } catch (e) {
      Get.snackbar("Error", "Error. $e", backgroundColor: Colors.red);
    }
  }
}
