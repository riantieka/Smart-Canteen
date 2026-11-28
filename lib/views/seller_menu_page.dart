
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SellerMenuPage extends StatefulWidget {
  final String warungId;

  const SellerMenuPage({
    super.key,
    required this.warungId,
  });

  @override
  State<SellerMenuPage> createState() => _SellerMenuPageState();
}

class _SellerMenuPageState extends State<SellerMenuPage> {
  static const Color hijauTua = Color(0xFF164E3B);
  static const Color hijau = Color(0xFF18865A);
  static const Color latar = Color(0xFFF5F7F5);

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String rupiah(dynamic value) {
    final angka = value is num
        ? value.toInt()
        : int.tryParse(value.toString()) ?? 0;

    return 'Rp ${angka.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => '.',
    )}';
  }

  // Mengubah teks varian menjadi struktur yang dibaca katalog siswa.
  // Format per baris: Nama kelompok: pilihan 1, pilihan 2
  List<Map<String, dynamic>> parseVarian(String teks) {
    final hasil = <Map<String, dynamic>>[];

    for (final baris in teks.split('\n')) {
      if (!baris.contains(':')) continue;

      final bagian = baris.split(':');
      final nama = bagian.first.trim();
      final opsi = bagian.skip(1).join(':')
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      if (nama.isNotEmpty && opsi.isNotEmpty) {
        hasil.add({nama: opsi});
      }
    }

    return hasil;
  }

  String formatVarian(dynamic sumber) {
    if (sumber is! List) return '';

    final hasil = <String>[];

    for (final item in sumber) {
      if (item is! Map) continue;

      if (item['nama'] != null && item['opsi'] is List) {
        hasil.add(
          '${item['nama']}: ${(item['opsi'] as List).join(', ')}',
        );
      } else {
        for (final entry in item.entries) {
          if (entry.value is List) {
            hasil.add('${entry.key}: ${(entry.value as List).join(', ')}');
          }
        }
      }
    }

    return hasil.join('\n');
  }

  Future<void> simpanMenu({
    String? menuId,
    Map<String, dynamic>? dataLama,
  }) async {
    final namaController = TextEditingController(
      text: dataLama?['Nama']?.toString() ?? '',
    );
    final hargaController = TextEditingController(
      text: dataLama?['Harga']?.toString() ?? '',
    );
    final kategoriController = TextEditingController(
      text: dataLama?['kategori']?.toString() ??
          dataLama?['Kategori']?.toString() ?? '',
    );
    final stokController = TextEditingController(
      text: dataLama?['stok']?.toString() ?? '0',
    );
    final gambarController = TextEditingController(
      text: dataLama?['gambarUrl']?.toString() ?? '',
    );
    final varianController = TextEditingController(
      text: formatVarian(dataLama?['varian']),
    );

    bool tersedia = dataLama?['Tersedia'] == true;

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                menuId == null ? 'Tambah Menu' : 'Edit Menu',
                style: const TextStyle(
                  color: hijauTua,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _field(namaController, 'Nama Menu'),
                        _field(
                          hargaController,
                          'Harga',
                          numeric: true,
                        ),
                        _field(kategoriController, 'Kategori'),
                        _field(
                          stokController,
                          'Stok',
                          numeric: true,
                        ),
                        _field(
                          gambarController,
                          'URL Gambar',
                          requiredField: false,
                        ),
                        _field(
                          varianController,
                          'Varian (opsional)',
                          requiredField: false,
                          maxLines: 4,
                          hint: 'Contoh:\nRasa: Coklat, Stroberi\nUkuran: Kecil, Besar',
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Menu tersedia'),
                          value: tersedia,
                          activeThumbColor: hijau,
                          onChanged: (value) {
                            setDialogState(() {
                              tersedia = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hijau,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    final harga = int.tryParse(hargaController.text.trim());
                    final stok = int.tryParse(stokController.text.trim());

                    if (harga == null || stok == null) return;

                    final data = <String, dynamic>{
                      'Nama': namaController.text.trim(),
                      'Harga': harga,
                      'kategori': kategoriController.text.trim(),
                      'stok': stok,
                      'Tersedia': tersedia && stok > 0,
                      'gambarUrl': gambarController.text.trim(),
                      'warungId': widget.warungId,
                      'varian': parseVarian(varianController.text),
                    };

                    try {
                      if (menuId == null) {
                        await firestore.collection('menus').add(data);
                      } else {
                        await firestore
                            .collection('menus')
                            .doc(menuId)
                            .update(data);
                      }

                      if (!mounted) return;
                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(
                            menuId == null
                                ? 'Menu berhasil ditambahkan'
                                : 'Menu berhasil diperbarui',
                          ),
                          backgroundColor: hijau,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(content: Text('Gagal menyimpan menu: $e')),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    namaController.dispose();
    hargaController.dispose();
    kategoriController.dispose();
    stokController.dispose();
    gambarController.dispose();
    varianController.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool numeric = false,
    bool requiredField = true,
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: hijau, width: 1.5),
          ),
        ),
        validator: (value) {
          if (requiredField && (value == null || value.trim().isEmpty)) {
            return '$label wajib diisi';
          }

          if (numeric && value != null && value.trim().isNotEmpty) {
            final angka = int.tryParse(value.trim());
            if (angka == null || angka < 0) {
              return 'Masukkan angka yang valid';
            }
          }

          return null;
        },
      ),
    );
  }

  Future<void> ubahStok(
    String menuId,
    Map<String, dynamic> data,
  ) async {
    final controller = TextEditingController(
      text: (data['stok'] ?? 0).toString(),
    );

    final stokBaru = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Atur Stok Menu'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Jumlah stok'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final nilai = int.tryParse(controller.text.trim());
              if (nilai == null || nilai < 0) return;
              Navigator.pop(context, nilai);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (stokBaru == null) return;

    try {
      await firestore.collection('menus').doc(menuId).update({
        'stok': stokBaru,
        'Tersedia': stokBaru > 0,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok berhasil diperbarui')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui stok: $e')),
      );
    }
  }

 Future<void> hapusMenu(String menuId, String namaMenu) async {
  final konfirmasi = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Hapus Menu?'),
      content: Text('Yakin ingin menghapus "$namaMenu"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );

  if (konfirmasi != true) return;

  try {
    await FirebaseFirestore.instance
        .collection('menus')
        .doc(menuId)
        .delete();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Menu berhasil dihapus')),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal menghapus menu: $e')),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        title: const Text(
          'Kelola Menu',
          style: TextStyle(
            color: hijauTua,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: hijauTua,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        onPressed: () => simpanMenu(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Menu'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: firestore
            .collection('menus')
            .where('warungId', isEqualTo: widget.warungId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat menu: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: hijau),
            );
          }

          final menus = snapshot.data?.docs ?? [];

          if (menus.isEmpty) {
            return const Center(
              child: Text('Belum ada menu. Tekan Tambah Menu untuk memulai.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: menus.length,
            itemBuilder: (context, index) {
              final doc = menus[index];
              final data = doc.data();
              final nama = data['Nama']?.toString() ?? 'Menu';
              final stok = data['stok'] ?? 0;
              final tersedia = data['Tersedia'] == true;

              return Card(
                color: Colors.white,
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: data['gambarUrl'] != null &&
                                data['gambarUrl'].toString().isNotEmpty
                            ? Image.network(
                                data['gambarUrl'].toString(),
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const SizedBox(
                                  width: 76,
                                  height: 76,
                                  child: Icon(Icons.fastfood, color: hijau),
                                ),
                              )
                            : const SizedBox(
                                width: 76,
                                height: 76,
                                child: Icon(Icons.fastfood, color: hijau),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: hijauTua,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(rupiah(data['Harga'] ?? 0)),
                            Text(
                              'Stok: $stok',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              tersedia ? 'Tersedia' : 'Tidak tersedia',
                              style: TextStyle(
                                color: tersedia ? hijau : Colors.red,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      PopupMenuButton<String>(
                        onSelected: (pilihan) {
                          if (pilihan == 'edit') {
                            simpanMenu(menuId: doc.id, dataLama: data);
                          } else if (pilihan == 'stok') {
                            ubahStok(doc.id, data);
                          } else if (pilihan == 'hapus') {
                            hapusMenu(doc.id, nama);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit Menu'),
                          ),
                          PopupMenuItem(
                            value: 'stok',
                            child: Text('Atur Stok'),
                          ),
                          PopupMenuItem(
                            value: 'hapus',
                            child: Text('Hapus Menu'),
                          ),
                        ],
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
