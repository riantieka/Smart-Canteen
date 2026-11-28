import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <--- Pastikan baris ini ada di paling atas!
// ======================================================
// 1. DASHBOARD SISWA - DAFTAR WARUNG
// ======================================================

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final TextEditingController _searchController = TextEditingController();

  String _kategoriTerpilih = 'Semua';

  static const Color hijauTua = Color(0xFF164E3B);
  static const Color hijau = Color(0xFF18865A);
  static const Color background = Color(0xFFF5F7F5);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('warungs')
              .where('statusAktif', isEqualTo: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      const Text(
                        'Gagal memuat daftar warung',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: hijau),
              );
            }

            final semuaWarung = snapshot.data?.docs ?? [];

            // Mengambil kategori yang tersedia dari Firestore.
            final kategoriList = semuaWarung
                .map((doc) {
                  final data = doc.data();
                  return (data['kategori'] ?? 'Lainnya').toString();
                })
                .where((kategori) => kategori.isNotEmpty)
                .toSet()
                .toList()
              ..sort();

            final daftarKategori = ['Semua', ...kategoriList];

            // Jika kategori yang dipilih sudah tidak tersedia,
            // kembalikan filter ke Semua.
            if (!daftarKategori.contains(_kategoriTerpilih)) {
              _kategoriTerpilih = 'Semua';
            }

            final kataKunci = _searchController.text.toLowerCase().trim();

            final warungs = semuaWarung.where((doc) {
              final data = doc.data();
              final nama =
                  (data['Nama'] ?? data['nama'] ?? '').toString();
              final kategori =
                  (data['kategori'] ?? 'Lainnya').toString();

              final cocokNama =
                  nama.toLowerCase().contains(kataKunci);
              final cocokKategori =
                  _kategoriTerpilih == 'Semua' ||
                  kategori == _kategoriTerpilih;

              return cocokNama && cocokKategori;
            }).toList();

            return CustomScrollView(
              slivers: [
                // HEADER
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SMART CANTEEN',
                                style: TextStyle(
                                  color: hijau,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Halo, selamat datang! 👋',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: hijauTua,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Mau makan apa hari ini?',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
  tooltip: 'Riwayat Pesanan',
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RiwayatPesananPage(),
      ),
    );
  },
  icon: Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: const Color(0xFFE2F2E9),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Icon(
      Icons.receipt_long,
      color: hijau,
      size: 26,
    ),
  ),
),
                      ],
                    ),
                  ),
                ),

                // BANNER
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [hijauTua, hijau],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Lapar? Tenang aja!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Temukan makanan favoritmu di kantin sekolah.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.lunch_dining,
                          size: 65,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),

                // SEARCH
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Cari warung favoritmu...',
                        hintStyle: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: hijau,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close),
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),

                // KATEGORI
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Kategori Warung',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: hijauTua,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 42,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20),
                            scrollDirection: Axis.horizontal,
                            itemCount: daftarKategori.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final kategori = daftarKategori[index];
                              final aktif =
                                  _kategoriTerpilih == kategori;

                              return ChoiceChip(
                                label: Text(kategori),
                                selected: aktif,
                                onSelected: (_) {
                                  setState(() {
                                    _kategoriTerpilih = kategori;
                                  });
                                },
                                selectedColor: hijau,
                                backgroundColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: aktif
                                      ? Colors.white
                                      : hijauTua,
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // JUDUL DAFTAR WARUNG
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Warung Pilihan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: hijauTua,
                            ),
                          ),
                        ),
                        Text(
                          '${warungs.length} warung tersedia',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // GRID WARUNG
                if (warungs.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.storefront_outlined,
                            size: 55,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Warung tidak ditemukan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: hijauTua,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Coba kata kunci atau kategori lain.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final lebar = constraints.crossAxisExtent;
                        final jumlahKolom = lebar > 650 ? 3 : 2;

                        return SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: jumlahKolom,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.78,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final doc = warungs[index];
                              final data = doc.data();

                              final nama = data['Nama'] ??
                                  data['nama'] ??
                                  'Nama Warung';
                              final gambarUrl =
                                  data['gambarUrl']?.toString() ?? '';
                              final kategori =
                                  data['kategori'] ?? 'Lainnya';

                              return InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => WarungMenuPage(
                                        warungId: doc.id,
                                        namaWarung: nama.toString(),
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.04),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            gambarUrl.isNotEmpty
                                                ? Image.network(
                                                    gambarUrl,
                                                    fit: BoxFit.cover,
                                                    webHtmlElementStrategy:
                                                        WebHtmlElementStrategy
                                                            .fallback,
                                                    errorBuilder:
                                                        (context, error, stack) {
                                                      return Container(
                                                        color: const Color(
                                                            0xFFE8F2EB),
                                                        child: const Icon(
                                                          Icons.storefront,
                                                          size: 50,
                                                          color: hijau,
                                                        ),
                                                      );
                                                    },
                                                  )
                                                : Container(
                                                    color: const Color(
                                                        0xFFE8F2EB),
                                                    child: const Icon(
                                                      Icons.storefront,
                                                      size: 50,
                                                      color: hijau,
                                                    ),
                                                  ),
                                            Positioned(
                                              top: 10,
                                              left: 10,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.95),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  kategori.toString(),
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    color: hijauTua,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              nama.toString(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: hijauTua,
                                              ),
                                            ),
                                            const SizedBox(height: 9),
                                            Row(
                                              children: [
                                                const Expanded(
                                                  child: Text(
                                                    'Lihat Menu',
                                                    style: TextStyle(
                                                      color: hijau,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  width: 27,
                                                  height: 27,
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Color(0xFFE2F2E9),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.arrow_forward,
                                                    size: 15,
                                                    color: hijau,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            childCount: warungs.length,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}


// ======================================================
// 2. HALAMAN MENU WARUNG
// ======================================================

class WarungMenuPage extends StatefulWidget {
  final String warungId;
  final String namaWarung;

  const WarungMenuPage({
    super.key,
    required this.warungId,
    required this.namaWarung,
  });

  @override
  State<WarungMenuPage> createState() => _WarungMenuPageState();
}

class _WarungMenuPageState extends State<WarungMenuPage> {
  // Keranjang hanya berlaku selama halaman warung ini masih aktif.
  final List<Map<String, dynamic>> keranjang = [];
String kataKunci = '';
String kategoriDipilih = 'Semua';

String _kategoriMenu(Map<String, dynamic> data) {
  return (data['kategori'] ?? data['Kategori'] ?? 'Lainnya')
      .toString();
}

bool _menuTersedia(Map<String, dynamic> data) {
  final rawTersedia = data['Tersedia'] ?? data['tersedia'] ?? false;
  final tersedia = rawTersedia == true;

  final rawStok = data['stok'] ?? data['Stok'];

  if (rawStok == null) return tersedia;

  final stok = rawStok is num
      ? rawStok.toInt()
      : int.tryParse(rawStok.toString()) ?? 0;

  return tersedia && stok > 0;
}

String _formatRupiah(dynamic harga) {
  final angka = _angkaHarga(harga);
  final formatted = angka.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp $formatted';
}
  int get jumlahItemKeranjang {
    return keranjang.fold<int>(
      0,
      (total, item) => total + ((item['jumlah'] as num?)?.toInt() ?? 1),
    );
  }

  int _angkaHarga(dynamic harga) {
    if (harga is num) return harga.toInt();
    final bersih = harga.toString().replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(bersih) ?? 0;
  }

  int get totalBelanja {
    return keranjang.fold<int>(0, (total, item) {
      final harga = _angkaHarga(item['harga']);
      final jumlah = (item['jumlah'] as num?)?.toInt() ?? 1;
      return total + (harga * jumlah);
    });
  }

  void _tambahKeKeranjang(Map<String, dynamic> item) {
    setState(() {
      // Setiap konfirmasi masuk sebagai baris pesanan tersendiri.
      keranjang.add(Map<String, dynamic>.from(item));
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item['nama']} ditambahkan ke keranjang'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  // Checkout: validasi stok, kurangi stok, buat antrean, dan simpan order
  // dalam satu transaksi Firestore agar tidak ada penulisan ganda.
  Future<void> _prosesCheckout(BuildContext context) async {
    if (keranjang.isEmpty) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF18865A)),
      ),
    );

    bool loadingDitutup = false;
    void tutupLoading() {
      if (!loadingDitutup && context.mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
        loadingDitutup = true;
      }
    }

    try {
      final firestore = FirebaseFirestore.instance;
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        tutupLoading();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Silakan login terlebih dahulu.')),
        );
        return;
      }

      // Salin isi keranjang agar data yang diproses tidak berubah di tengah checkout.
      final List<Map<String, dynamic>> itemPesanan = keranjang.map((item) {
        final Map<String, dynamic> varianBersih = {};
        if (item['varian'] is Map) {
          (item['varian'] as Map).forEach((key, value) {
            if (value != null && value.toString().trim().isNotEmpty) {
              varianBersih[key.toString()] = value.toString();
            }
          });
        }
        return <String, dynamic>{
          'menuId': item['menuId']?.toString() ?? '',
          'nama': item['nama']?.toString() ?? 'Menu',
          'harga': _angkaHarga(item['harga']),
          'jumlah': (item['jumlah'] as num?)?.toInt() ?? 1,
          'varian': varianBersih,
          'catatan': item['catatan']?.toString() ?? '',
        };
      }).toList();

      if (itemPesanan.any((item) => (item['menuId'] as String).isEmpty)) {
        throw Exception('Ada menu dengan ID tidak valid. Silakan hapus dan tambahkan kembali menu tersebut.');
      }
      if (itemPesanan.any((item) => (item['jumlah'] as int) < 1)) {
        throw Exception('Jumlah pesanan tidak valid.');
      }

      // Jika menu yang sama dimasukkan beberapa kali (misalnya varian berbeda),
      // stok tetap dikurangi berdasarkan total seluruh jumlah menu tersebut.
      final Map<String, int> totalJumlahPerMenu = {};
      for (final item in itemPesanan) {
        final id = item['menuId'] as String;
        totalJumlahPerMenu[id] = (totalJumlahPerMenu[id] ?? 0) + (item['jumlah'] as int);
      }

      final counterRef = firestore.collection('counters').doc('antrean_harian');
      final orderRef = firestore.collection('orders').doc();
      final totalHargaPesanan = itemPesanan.fold<int>(0, (total, item) {
        return total + ((item['harga'] as int) * (item['jumlah'] as int));
      });

      final nomorAntreanStr = await firestore.runTransaction<String>((transaction) async {
        // Firestore mewajibkan seluruh pembacaan selesai sebelum penulisan dimulai.
        final Map<String, DocumentSnapshot<Map<String, dynamic>>> menuSnapshots = {};
        for (final menuId in totalJumlahPerMenu.keys) {
          final menuRef = firestore.collection('menus').doc(menuId);
          menuSnapshots[menuId] = await transaction.get(menuRef);
        }
        final counterSnapshot = await transaction.get(counterRef);

        final Map<String, int> stokBaru = {};
        final Map<String, bool> statusAwal = {};

        for (final entry in totalJumlahPerMenu.entries) {
          final menuId = entry.key;
          final snapshot = menuSnapshots[menuId]!;
          if (!snapshot.exists) {
            throw Exception('Salah satu menu tidak ditemukan. Silakan muat ulang halaman.');
          }

          final data = snapshot.data();
          if (data == null) throw Exception('Data menu tidak dapat dibaca.');
          if (data['warungId']?.toString() != widget.warungId) {
            throw Exception('Ada menu yang bukan milik warung ini.');
          }

          final rawStok = data['stok'] ?? data['Stok'];
          if (rawStok == null) {
            throw Exception('Field stok untuk ${data['Nama'] ?? 'menu'} belum tersedia di Firestore.');
          }
          final stok = rawStok is num
              ? rawStok.toInt()
              : int.tryParse(rawStok.toString()) ?? 0;
          final rawTersedia = data['Tersedia'] ?? data['tersedia'] ?? true;
          final tersedia = rawTersedia is bool
              ? rawTersedia
              : rawTersedia.toString().toLowerCase() == 'true';
          final jumlahDipesan = entry.value;

          if (!tersedia || stok < jumlahDipesan) {
            final namaMenu = data['Nama'] ?? data['nama'] ?? 'Menu';
            throw Exception('Stok $namaMenu tidak mencukupi. Sisa stok: $stok.');
          }
          stokBaru[menuId] = stok - jumlahDipesan;
          statusAwal[menuId] = tersedia;
        }

        final rawLast = counterSnapshot.data()?['lastNumber'] ?? 0;
        final lastNumber = rawLast is num
            ? rawLast.toInt()
            : int.tryParse(rawLast.toString()) ?? 0;
        final nomorUrut = lastNumber + 1;
        final nomor = 'A-${nomorUrut.toString().padLeft(3, '0')}';

        // Tulis stok setiap dokumen menu tepat satu kali.
        for (final entry in stokBaru.entries) {
          transaction.update(firestore.collection('menus').doc(entry.key), {
            'stok': entry.value,
            'Tersedia': statusAwal[entry.key]! && entry.value > 0,
          });
        }

        transaction.set(counterRef, {'lastNumber': nomorUrut}, SetOptions(merge: true));
        transaction.set(orderRef, {
          'orderId': orderRef.id,
          'nomorAntrean': nomor,
          'siswaId': currentUser.uid,
          'warungId': widget.warungId,
          'namaWarung': widget.namaWarung,
          'items': itemPesanan,
          'totalHarga': totalHargaPesanan,
          'metodePembayaran': 'Tunai saat pengambilan',
          'status': 'Menunggu',
          'createdAt': FieldValue.serverTimestamp(),
        });
        return nomor;
      });

      if (!context.mounted) return;
      setState(() => keranjang.clear());
      tutupLoading();
      if (!context.mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: const Icon(Icons.check_circle, color: Color(0xFF18865A), size: 48),
          title: const Text('Checkout Berhasil!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Pesananmu berhasil dikirim ke penjual.'),
              const SizedBox(height: 16),
              const Text('Nomor antrean kamu', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(nomorAntreanStr, style: const TextStyle(
                fontSize: 30, fontWeight: FontWeight.bold, color: Color(0xFF164E3B),
              )),
              const SizedBox(height: 12),
              const Text(
                'Pembayaran dilakukan secara tunai saat pengambilan. Pantau status pesanan di riwayat.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Selesai', style: TextStyle(color: Color(0xFF18865A))),
            ),
          ],
        ),
      );
    } catch (e, stackTrace) {
      tutupLoading();
      debugPrint('Checkout error: $e');
      debugPrintStack(stackTrace: stackTrace);
      if (!context.mounted) return;
      var pesanError = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Checkout gagal: $pesanError'),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }
  // Batas akhir fungsi checkout.
  void _bukaKeranjang() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, ubahIsiSheet) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.78,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Keranjang Belanja',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: keranjang.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.shopping_cart_outlined,
                                  size: 58,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 10),
                                Text('Keranjang masih kosong'),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(14),
                            itemCount: keranjang.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 22),
                            itemBuilder: (context, index) {
                              final item = keranjang[index];
                              final varian =
                                  item['varian'] as Map<String, dynamic>? ??
                                      <String, dynamic>{};
                              final jumlah =
                                  (item['jumlah'] as num?)?.toInt() ?? 1;
                              final harga = _angkaHarga(item['harga']);
                              final daftarVarian = varian.entries
                                  .where((entry) => entry.value != null)
                                  .map((entry) =>
                                      '${entry.key}: ${entry.value}')
                                  .join('\n');
                              final catatan =
                                  item['catatan']?.toString() ?? '';

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Icon(
                                      Icons.fastfood,
                                      color: const Color(0xFF18865A),
                                      size: 30,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['nama'].toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        if (daftarVarian.isNotEmpty)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4),
                                            child: Text(
                                              daftarVarian,
                                              style: TextStyle(
                                                color: Colors.grey[700],
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        if (catatan.isNotEmpty)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4),
                                            child: Text(
                                              'Catatan: $catatan',
                                              style: TextStyle(
                                                color: Colors.grey[700],
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        const SizedBox(height: 5),
                                        Text(
                                          'Rp ${harga * jumlah}',
                                          style: const TextStyle(
                                            color: const Color(0xFF18865A),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: jumlah > 1
                                                  ? () {
                                                      ubahIsiSheet(() {
                                                        setState(() {
                                                          item['jumlah'] =
                                                              jumlah - 1;
                                                        });
                                                      });
                                                    }
                                                  : null,
                                              icon: const Icon(
                                                Icons.remove_circle_outline,
                                              ),
                                            ),
                                            Text(
                                              '$jumlah',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: () {
                                                ubahIsiSheet(() {
                                                  setState(() {
                                                    item['jumlah'] =
                                                        jumlah + 1;
                                                  });
                                                });
                                              },
                                              icon: const Icon(
                                                Icons.add_circle,
                                                color: const Color(0xFF18865A),
                                              ),
                                            ),
                                            const Spacer(),
                                            IconButton(
                                              tooltip: 'Hapus menu',
                                              onPressed: () {
                                                ubahIsiSheet(() {
                                                  setState(() {
                                                    keranjang.removeAt(index);
                                                  });
                                                });
                                              },
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 8,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Belanja',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Rp $totalBelanja',
                              style: const TextStyle(
                                fontSize: 18,
                                color: const Color(0xFF18865A),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
  
                            SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            // 👇 UBAH BAGIAN INI 👇
                            onPressed: keranjang.isEmpty
                                ? null
                                : () {
                                    Navigator.pop(context); // Tutup modal keranjang
                                    _prosesCheckout(this.context); // Jalankan fungsi checkout
                                  },
                            // 👆 ----------------- 👆
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF18865A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.all(14),
                            ),
                            child: const Text('Lanjut Checkout'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const hijauTua = Color(0xFF164E3B);
    const hijau = Color(0xFF18865A);
    const latar = Color(0xFFF5F7F5);

    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: hijauTua,
        elevation: 0,
        title: Text(widget.namaWarung, style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Keranjang',
            onPressed: _bukaKeranjang,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_bag_outlined, size: 25),
                if (jumlahItemKeranjang > 0)
                  Positioned(
                    right: -8,
                    top: -7,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: hijau, shape: BoxShape.circle),
                      child: Text('$jumlahItemKeranjang', style: const TextStyle(
                        color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold,
                      )),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('menus')
            .where('warungId', isEqualTo: widget.warungId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Gagal memuat menu.\n${snapshot.error}', textAlign: TextAlign.center),
            ));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: hijau));
          }

          final semuaMenu = snapshot.data?.docs ?? [];
          if (semuaMenu.isEmpty) {
            return const Center(child: Text('Belum ada menu di warung ini.'));
          }

          final kategoriList = semuaMenu
              .map((doc) => _kategoriMenu(doc.data()))
              .where((kategori) => kategori.trim().isNotEmpty)
              .toSet()
              .toList()
            ..sort();
          final daftarKategori = ['Semua', ...kategoriList];
          final kategoriAktif = daftarKategori.contains(kategoriDipilih)
              ? kategoriDipilih
              : 'Semua';
          final kata = kataKunci.toLowerCase().trim();
          final menuTampil = semuaMenu.where((doc) {
            final data = doc.data();
            final nama = (data['Nama'] ?? data['nama'] ?? '').toString().toLowerCase();
            final cocokNama = nama.contains(kata);
            final cocokKategori = kategoriAktif == 'Semua' || _kategoriMenu(data) == kategoriAktif;
            return cocokNama && cocokKategori;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => kataKunci = value),
                  decoration: InputDecoration(
                    hintText: 'Cari makanan atau minuman...',
                    prefixIcon: const Icon(Icons.search, color: hijau),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: hijau, width: 1.3)),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  scrollDirection: Axis.horizontal,
                  itemCount: daftarKategori.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final kategori = daftarKategori[index];
                    final selected = kategoriAktif == kategori;
                    return ChoiceChip(
                      label: Text(kategori),
                      selected: selected,
                      onSelected: (_) => setState(() => kategoriDipilih = kategori),
                      selectedColor: hijau,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : hijauTua,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    );
                  },
                ),
              ),
              Expanded(
                child: menuTampil.isEmpty
                    ? const Center(child: Text('Menu tidak ditemukan. Coba kata kunci lain.'))
                    : LayoutBuilder(builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 650 ? 3 : 2;
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                          itemCount: menuTampil.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          itemBuilder: (context, index) {
                            final doc = menuTampil[index];
                            final data = doc.data();
                            final nama = (data['Nama'] ?? data['nama'] ?? 'Nama Menu').toString();
                            final harga = data['Harga'] ?? data['harga'] ?? 0;
                            final gambarUrl = data['gambarUrl']?.toString() ?? '';
                            final tersedia = _menuTersedia(data);

                            return Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: tersedia ? () async {
                                  final hasil = await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => MenuDetailPage(menuId: doc.id, data: data)),
                                  );
                                  if (!context.mounted) return;
                                  if (hasil != null) _tambahKeKeranjang(Map<String, dynamic>.from(hasil));
                                } : null,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          gambarUrl.isNotEmpty
                                              ? Image.network(
                                                  gambarUrl,
                                                  fit: BoxFit.cover,
                                                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                                                  errorBuilder: (_, __, ___) => Container(
                                                    color: const Color(0xFFE8EFEA),
                                                    child: const Icon(Icons.fastfood_outlined, size: 42, color: hijau),
                                                  ),
                                                )
                                              : Container(
                                                  color: const Color(0xFFE8EFEA),
                                                  child: const Icon(Icons.fastfood_outlined, size: 42, color: hijau),
                                                ),
                                          if (!tersedia)
                                            Container(
                                              color: Colors.black.withValues(alpha: 0.42),
                                              alignment: Alignment.center,
                                              child: const Text('HABIS', style: TextStyle(
                                                color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2,
                                              )),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 4,
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(11, 10, 11, 9),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(nama, maxLines: 2, overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: hijauTua)),
                                            const Spacer(),
                                            Text(_formatRupiah(harga), style: const TextStyle(
                                              color: hijau, fontWeight: FontWeight.bold, fontSize: 14,
                                            )),
                                            const SizedBox(height: 5),
                                            Row(children: [
                                              Icon(tersedia ? Icons.check_circle : Icons.remove_circle,
                                                size: 13, color: tersedia ? hijau : Colors.red),
                                              const SizedBox(width: 4),
                                              Text(tersedia ? 'Tersedia' : 'Stok habis', style: TextStyle(
                                                fontSize: 11, color: tersedia ? hijau : Colors.red,
                                                fontWeight: FontWeight.w600,
                                              )),
                                            ]),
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
                      }),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: jumlahItemKeranjang > 0
          ? SafeArea(
              top: false,
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: hijauTua,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [BoxShadow(color: hijauTua.withValues(alpha: 0.18), blurRadius: 14, offset: const Offset(0, 5))],
                ),
                child: Row(children: [
                  Expanded(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('$jumlahItemKeranjang item di keranjang', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 3),
                    Text(_formatRupiah(totalBelanja), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ])),
                  ElevatedButton.icon(
                    onPressed: _bukaKeranjang,
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: const Text('Lihat Keranjang'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: hijauTua,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ]),
              ),
            )
          : null,
    );
  }
}

// ======================================================
// 3. HALAMAN DETAIL MENU
// ======================================================

class MenuDetailPage extends StatefulWidget {
  final String menuId;
  final Map<String, dynamic> data;

  const MenuDetailPage({
    super.key,
    required this.menuId,
    required this.data,
  });

  @override
  State<MenuDetailPage> createState() => _MenuDetailPageState();
}

class _MenuDetailPageState extends State<MenuDetailPage> {
  int jumlah = 1;

  // Pentol Pak Ji dan menu lain: satu pilihan untuk setiap kelompok.
  final Map<String, String?> pilihanPerKelompok = {};

  // Khusus Es Pop ICE: hanya satu pilihan untuk seluruh kelompok.
  String? pilihanPopIceKey;
  String? kelompokPopIceTerpilih;
  String? opsiPopIceTerpilih;

  final TextEditingController catatanController =
      TextEditingController();

  @override
  void dispose() {
    catatanController.dispose();
    super.dispose();
  }

  // Struktur Firestore yang didukung:
  //
  // varian: [
  //   {
  //     "Rasa Coklat & Susu": ["Milk Chocolate", "Choco Cookie"]
  //   },
  //   {
  //     "Rasa Kopi & Cappuccino": ["Cappuccino", "Moccaccino"]
  //   }
  // ]
  //
  // Setiap Map menjadi satu kelompok pilihan terpisah.
  
  List<Map<String, dynamic>> bacaKelompokVarian(dynamic sumber) {
    final List<Map<String, dynamic>> kelompok = [];
    

    void tambahKelompok(String nama, dynamic daftarOpsi) {
      if (daftarOpsi is List) {
        final opsi = daftarOpsi
            .where((item) => item != null)
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList();

        if (opsi.isNotEmpty) {
          kelompok.add({
            'nama': nama,
            'opsi': opsi,
          });
        }
      }
    }

    void prosesMap(Map<dynamic, dynamic> map) {
      // Mendukung format alternatif: {nama: ..., opsi: [...]}
      if (map.containsKey('nama') && map['opsi'] is List) {
        tambahKelompok(
          map['nama'].toString(),
          map['opsi'],
        );
        return;
      }

      // Format utama: nama kelompok menjadi key Map,
      // lalu value-nya adalah Array pilihan.
      for (final entry in map.entries) {
        if (entry.value is List) {
          tambahKelompok(
            entry.key.toString(),
            entry.value,
          );
        }
      }
    }

    if (sumber is List) {
      // Penting: setiap Map di dalam Array diproses sendiri-sendiri.
      for (final item in sumber) {
        if (item is Map) {
          prosesMap(item);
        }
      }
    } else if (sumber is Map) {
      // Jika field varian langsung berupa Map.
      prosesMap(sumber);
    }

    return kelompok;
  }

  int _parseHargaPilihan(dynamic nilai) {
    if (nilai is num) return nilai.toInt();
    final angka = nilai?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    return int.tryParse(angka) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final nama = data['Nama'] ?? data['nama'] ?? 'Nama Menu';
    final harga = data['Harga'] ?? data['harga'] ?? 0;
    final gambarUrl = data['gambarUrl']?.toString() ?? '';
    final tersedia =
        data['Tersedia'] == true || data['tersedia'] == true;

    final kelompokVarian =
        bacaKelompokVarian(data['varian']);

    // Aturan khusus Es Pop ICE, tanpa mengubah aturan menu lain.
    final bool isPopIce =
        nama.toString().trim().toLowerCase().contains('pop ice');

    // Pentol Pak Ji memakai harga dari kelompok opsi bernama "Harga",
    // bukan dari field Harga etalase yang memang diset Rp0.
    final bool isPentolPakJi =
        nama.toString().trim().toLowerCase().contains('pentol pak ji');
    int hargaTerpilih = _parseHargaPilihan(harga);
    if (isPentolPakJi) {
      for (final kelompok in kelompokVarian) {
        final namaKelompok = kelompok['nama'].toString().toLowerCase();
        if (namaKelompok.contains('harga')) {
          hargaTerpilih = _parseHargaPilihan(
            pilihanPerKelompok[kelompok['nama'] as String],
          );
          break;
        }
      }
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Detail Menu'),
        backgroundColor: const Color(0xFF18865A),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: SizedBox(
                width: double.infinity,
                height: 230,
                child: gambarUrl.isNotEmpty
                    ? Image.network(
                        gambarUrl,
                        fit: BoxFit.cover,
                        webHtmlElementStrategy:
                            WebHtmlElementStrategy.fallback,
                        errorBuilder: (context, error, stack) {
                          debugPrint('Error gambar detail: $error');
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.broken_image,
                              size: 60,
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.fastfood, size: 60),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              nama.toString(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              isPentolPakJi
                  ? (hargaTerpilih > 0
                      ? 'Rp $hargaTerpilih'
                      : 'Pilih harga di bawah')
                  : (harga.toString().isEmpty ? 'Harga belum diatur' : 'Rp $harga'),
              style: const TextStyle(
                fontSize: 20,
                color: Color(0xFF18865A),
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Pilihan Varian',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (kelompokVarian.isEmpty)
              const Text('Menu ini tidak memiliki pilihan varian.')
            else
              ...kelompokVarian.map((kelompok) {
                final namaKelompok = kelompok['nama'] as String;
                final List<String> opsi =
                    List<String>.from(kelompok['opsi'] as List);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          namaKelompok,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Es Pop ICE memakai satu radio group bersama,
                        // sehingga hanya satu opsi boleh dipilih dari semua Map.
                        // Menu lain (termasuk Pentol Pak Ji) tetap memakai
                        // radio group terpisah untuk setiap Map.
                        ...opsi.map((opsiItem) {
                          final pilihanKey =
                              '$namaKelompok|||$opsiItem';

                          return RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text(opsiItem),
                            // Nilai Radio harus sama formatnya dengan groupValue.
                            // Es Pop ICE memakai key unik lintas kelompok;
                            // menu lain memakai teks opsi seperti sebelumnya.
                            value: isPopIce ? pilihanKey : opsiItem,
                            groupValue: isPopIce
                                ? pilihanPopIceKey
                                : pilihanPerKelompok[namaKelompok],
                            activeColor: const Color(0xFF18865A),
                            onChanged: (value) {
                              setState(() {
                                if (isPopIce) {
                                  pilihanPopIceKey = value;
                                  kelompokPopIceTerpilih = namaKelompok;
                                  opsiPopIceTerpilih = opsiItem;
                                } else {
                                  pilihanPerKelompok[namaKelompok] =
                                      opsiItem;
                                }
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 12),

            const Text(
              'Jumlah Pesanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            Row(
              children: [
                IconButton(
                  onPressed: jumlah > 1
                      ? () {
                          setState(() {
                            jumlah--;
                          });
                        }
                      : null,
                  icon: const Icon(Icons.remove_circle),
                ),
                Text(
                  jumlah.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      jumlah++;
                    });
                  },
                  icon: const Icon(
                    Icons.add_circle,
                    color: const Color(0xFF18865A),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            const Text(
              'Catatan Pesanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: catatanController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Contoh: jangan terlalu pedas...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF18865A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: tersedia
                    ? () {
                        // Es Pop ICE: wajib pilih maksimal/satu opsi total.
                        // Menu lain: tetap wajib satu opsi dari setiap kelompok.
                        final belumDipilih = isPopIce
                            ? (kelompokVarian.isNotEmpty &&
                                opsiPopIceTerpilih == null)
                            : kelompokVarian.any((kelompok) {
                                final namaKelompok =
                                    kelompok['nama'] as String;
                                return pilihanPerKelompok[namaKelompok] ==
                                    null;
                              });

                        if (belumDipilih) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isPopIce
                                    ? 'Pilih satu rasa Es Pop ICE terlebih dahulu!'
                                    : 'Pilih satu opsi dari setiap kelompok varian!',
                              ),
                            ),
                          );
                          return;
                        }

                        if (isPentolPakJi && hargaTerpilih <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Pilih harga Pentol Pak Ji terlebih dahulu!'),
                            ),
                          );
                          return;
                        }

                        Navigator.pop(context, {
                          'menuId': widget.menuId,
                          'nama': nama,
                          'harga': hargaTerpilih,
                          'jumlah': jumlah,
                          // Es Pop ICE mengembalikan satu pilihan saja.
                          // Menu lain tetap mengembalikan pilihan per kelompok.
                          'varian': isPopIce
                              ? (opsiPopIceTerpilih == null
                                  ? <String, String?>{}
                                  : <String, String?>{
                                      kelompokPopIceTerpilih!:
                                          opsiPopIceTerpilih,
                                    })
                              : Map<String, String?>.from(
                                  pilihanPerKelompok,
                                ),
                          'catatan': catatanController.text.trim(),
                        });
                      }
                    : null,
                child: const Text(
                  'Konfirmasi Pilihan',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// 4. HALAMAN RIWAYAT PESANAN SISWA
// ======================================================

class RiwayatPesananPage extends StatelessWidget {
  const RiwayatPesananPage({super.key});

  static const Color hijauTua = Color(0xFF164E3B);
  static const Color hijau = Color(0xFF18865A);
  static const Color background = Color(0xFFF5F7F5);

  String formatRupiah(dynamic nilai) {
    final angka = nilai is num
        ? nilai.toInt()
        : int.tryParse(nilai.toString()) ?? 0;

    final formatted = angka.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  String formatTanggal(dynamic nilai) {
    if (nilai == null) return 'Tanggal tidak tersedia';

    DateTime? tanggal;

    if (nilai is Timestamp) {
      tanggal = nilai.toDate();
    } else if (nilai is DateTime) {
      tanggal = nilai;
    }

    if (tanggal == null) return 'Tanggal tidak tersedia';

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final jam = tanggal.hour.toString().padLeft(2, '0');
    final menit = tanggal.minute.toString().padLeft(2, '0');

    return '${tanggal.day} ${bulan[tanggal.month - 1]} '
        '${tanggal.year} • $jam:$menit';
  }

  Color warnaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
      case 'pending':
        return const Color(0xFFB7791F);

      case 'dimasak':
      case 'diproses':
        return const Color(0xFF18865A);

      case 'siap diambil':
        return const Color(0xFF164E3B);

      case 'selesai':
        return Colors.blueGrey;

      default:
        return Colors.grey;
    }
  }

  IconData ikonStatus(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
      case 'pending':
        return Icons.hourglass_empty;

      case 'dimasak':
      case 'diproses':
        return Icons.soup_kitchen_outlined;

      case 'siap diambil':
        return Icons.shopping_bag_outlined;

      case 'selesai':
        return Icons.check_circle_outline;

      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: const Text('Riwayat Pesanan'),
          backgroundColor: Colors.white,
          foregroundColor: hijauTua,
        ),
        body: const Center(
          child: Text('Silakan login terlebih dahulu.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Riwayat Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: hijauTua,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('siswaId', isEqualTo: user.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal memuat riwayat pesanan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: hijau),
            );
          }

          final pesanan = snapshot.data?.docs ?? [];

          if (pesanan.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 105,
                      height: 105,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE2F2E9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        size: 52,
                        color: hijau,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Belum Ada Pesanan',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: hijauTua,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pesanan yang kamu buat akan muncul di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Text(
                  'Pantau pesananmu di sini!',
                  style: TextStyle(
                    color: hijauTua,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              ...pesanan.map((doc) {
                final data = doc.data();

                final nomorAntrean =
                    data['nomorAntrean']?.toString() ?? '-';
                final namaWarung =
                    data['namaWarung']?.toString() ?? 'Warung';
                final status =
                    data['status']?.toString() ?? 'Menunggu';
                final totalHarga = data['totalHarga'] ?? 0;
                final pembayaran =
                    data['metodePembayaran']?.toString() ?? '-';
                final tanggal = formatTanggal(data['createdAt']);

                final items = data['items'] is List
                    ? List<dynamic>.from(data['items'])
                    : <dynamic>[];

                final warna = warnaStatus(status);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // NOMOR ANTREAN DAN STATUS
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ANTREAN $nomorAntrean',
                                    style: const TextStyle(
                                      color: hijau,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    namaWarung,
                                    style: const TextStyle(
                                      color: hijauTua,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: warna.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    ikonStatus(status),
                                    size: 14,
                                    color: warna,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    status,
                                    style: TextStyle(
                                      color: warna,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          tanggal,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),

                        const Divider(height: 25),

                        // DAFTAR MENU
                        const Text(
                          'Detail Pesanan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: hijauTua,
                          ),
                        ),

                        const SizedBox(height: 10),

                        if (items.isEmpty)
                          const Text(
                            'Detail menu tidak tersedia.',
                            style: TextStyle(color: Colors.grey),
                          )
                        else
                          ...items.map((item) {
                            if (item is! Map) {
                              return const SizedBox.shrink();
                            }

                            final nama =
                                item['nama']?.toString() ?? 'Menu';
                            final jumlah = item['jumlah'] ?? 1;
                            final harga = item['harga'] ?? 0;
                            final varian = item['varian'] is Map
                                ? Map<String, dynamic>.from(
                                    item['varian'] as Map,
                                  )
                                : <String, dynamic>{};
                            final catatan =
                                item['catatan']?.toString() ?? '';

                            final daftarVarian = varian.entries
                                .where((entry) =>
                                    entry.value != null &&
                                    entry.value.toString().isNotEmpty)
                                .map((entry) =>
                                    '${entry.key}: ${entry.value}')
                                .join(', ');

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2F2E9),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.fastfood_outlined,
                                      color: hijau,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '$nama  x$jumlah',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: hijauTua,
                                          ),
                                        ),
                                        if (daftarVarian.isNotEmpty)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(
                                              top: 3,
                                            ),
                                            child: Text(
                                              daftarVarian,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ),
                                        if (catatan.isNotEmpty)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(
                                              top: 3,
                                            ),
                                            child: Text(
                                              'Catatan: $catatan',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    formatRupiah(
                                      (harga is num ? harga : 0) *
                                          (jumlah is num ? jumlah : 1),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: hijauTua,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                        const Divider(height: 15),

                        // PEMBAYARAN
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.payments_outlined,
                              size: 18,
                              color: hijau,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                pembayaran,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // TOTAL HARGA
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: hijauTua,
                              ),
                            ),
                            Text(
                              formatRupiah(totalHarga),
                              style: const TextStyle(
                                color: hijau,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        if (status.toLowerCase() == 'siap diambil')
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 14),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2F2E9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.notifications_active_outlined,
                                  color: hijau,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Pesanan siap diambil! Silakan menuju warung.',
                                    style: TextStyle(
                                      color: hijauTua,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

