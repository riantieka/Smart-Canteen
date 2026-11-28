import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_page.dart';
import 'seller_menu_page.dart';

class SellerDashboard extends StatelessWidget {
  const SellerDashboard({super.key});

  static const Color hijauTua = Color(0xFF164E3B);
  static const Color hijau = Color(0xFF18865A);
  static const Color latar = Color(0xFFF5F7F5);

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _updateOrderStatus(
    BuildContext context,
    String orderId,
    String newStatus,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status pesanan menjadi $newStatus'),
          backgroundColor: hijauTua,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui pesanan: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatRupiah(dynamic value) {
    final angka = value is num
        ? value.toInt()
        : int.tryParse(value?.toString() ?? '') ?? 0;
    final formatted = angka.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp $formatted';
  }

  Color _statusColor(String status) {
  switch (status) {
    case 'Menunggu':
    case 'Pending':
      return const Color(0xFFB7791F); // Kuning kecokelatan

    case 'Dimasak':
    case 'Diproses':
      return const Color(0xFF18865A); // Hijau utama

    case 'Siap Diambil':
      return const Color(0xFF164E3B); // Hijau tua

    case 'Selesai':
      return Colors.grey;

    default:
      return const Color(0xFF18865A);
  }
}

  String? _nextStatus(String status) {
    switch (status) {
      case 'Menunggu':
      case 'Pending':
        return 'Dimasak';
      case 'Dimasak':
      case 'Diproses':
        return 'Siap Diambil';
      case 'Siap Diambil':
        return 'Selesai';
      default:
        return null;
    }
  }

  String _buttonLabel(String? nextStatus) {
    switch (nextStatus) {
      case 'Dimasak':
        return 'Mulai Proses';
      case 'Siap Diambil':
        return 'Siap Diambil';
      case 'Selesai':
        return 'Selesaikan';
      default:
        return 'Selesai';
    }
  }

  Widget _buildOrderCard(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> order,
  ) {
    final data = order.data();
    final nomorAntrean = data['nomorAntrean']?.toString() ?? 'Tanpa Nomor';
    final status = data['status']?.toString() ?? 'Menunggu';
    final totalHarga = data['totalHarga'] ?? 0;
    final items = data['items'] is List
        ? List<dynamic>.from(data['items'] as List)
        : <dynamic>[];
    final nextStatus = _nextStatus(status);
    final warnaStatus = _statusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: hijauTua,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    nomorAntrean,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: warnaStatus.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: warnaStatus,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Detail Pesanan',
              style: TextStyle(
                color: hijauTua,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 9),
            if (items.isNotEmpty)
              ...items.map((rawItem) {
                if (rawItem is! Map) {
                  return const SizedBox.shrink();
                }
                final item = Map<String, dynamic>.from(rawItem);
                final nama = item['nama']?.toString() ?? 'Menu';
                final jumlah = item['jumlah'] ?? 1;
                final varian = item['varian'] is Map
                    ? Map<String, dynamic>.from(item['varian'] as Map)
                    : <String, dynamic>{};
                final catatan = item['catatan']?.toString() ?? '';
                final varianText = varian.entries
                    .map((entry) => '${entry.key}: ${entry.value}')
                    .join(', ');

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2F2E9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${jumlah}x',
                          style: const TextStyle(
                            color: hijau,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: hijauTua,
                              ),
                            ),
                            if (varianText.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  varianText,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            if (catatan.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  'Catatan: $catatan',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      
                    ],
                  ),
                );
              })
            else
              const Text(
                'Detail item pesanan tidak tersedia.',
                style: TextStyle(color: Colors.grey),
              ),
            const Divider(height: 22),
            Row(
              children: [
                const Icon(
                  Icons.payments_outlined,
                  size: 18,
                  color: hijau,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _formatRupiah(totalHarga),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: hijauTua,
                    ),
                  ),
                ),
                
                if (nextStatus != null)
                  ElevatedButton(
                    onPressed: () => _updateOrderStatus(
                      context,
                      order.id,
                      nextStatus,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hijau,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: Text(_buttonLabel(nextStatus)),
                  )
                else
                  const Text(
                    'Pesanan selesai',
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrders(String warungId) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where('warungId', isEqualTo: warungId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: hijau),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Gagal memuat pesanan.\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final orders = snapshot.data?.docs ?? [];
        if (orders.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE2F2E9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: hijau,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada pesanan masuk',
                    style: TextStyle(
                      color: hijauTua,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pesanan dari siswa untuk warung ini akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          );
        }

        final pesananAktif = orders.where((order) {
          final status = order.data()['status']?.toString() ?? '';
          return status != 'Selesai';
        }).length;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pesanan Masuk',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: hijauTua,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2F2E9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$pesananAktif aktif',
                      style: const TextStyle(
                        color: hijau,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
  child: _OrderFilterList(
    orders: orders,
    itemBuilder: (context, order) {
      return _buildOrderCard(context, order);
    },
  ),
),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Sesi login tidak ditemukan. Silakan login ulang.')),
      );
    }

    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: hijauTua,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SMART CANTEEN',
              style: TextStyle(
                color: hijau,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Dashboard Penjual',
              style: TextStyle(
                color: hijauTua,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: hijau),
            );
          }

          if (userSnapshot.hasError) {
            return Center(
              child: Text('Gagal membaca akun: ${userSnapshot.error}'),
            );
          }

          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Data akun penjual tidak ditemukan di koleksi users.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final userData = userSnapshot.data!.data()!;
          final role = userData['role']?.toString();
          final warungId = userData['warungId']?.toString() ?? '';

          if (role != 'penjual') {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Akun ini bukan akun penjual.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (warungId.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Akun penjual belum memiliki warungId. Isi field warungId pada dokumen users.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: FirebaseFirestore.instance
                .collection('warungs')
                .doc(warungId)
                .get(),
            builder: (context, warungSnapshot) {
              if (warungSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: hijau),
                );
              }

              final warungData = warungSnapshot.data?.data();
              final namaWarung = warungData?['Nama'] ??
                  warungData?['nama'] ??
                  'Warung Penjual';

              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [hijauTua, hijau],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            color: Colors.white,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Mengelola warung',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                namaWarung.toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
OutlinedButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SellerMenuPage(
          warungId: warungId,
        ),
      ),
    );
  },
  icon: const Icon(Icons.restaurant_menu, size: 17),
  label: const Text('Kelola Menu'),
  style: OutlinedButton.styleFrom(
    foregroundColor: Colors.white,
    side: const BorderSide(color: Colors.white70),
  ),
),
                      ],
                    ),
                  ),
                  Expanded(child: _buildOrders(warungId)),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
class _OrderFilterList extends StatefulWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> orders;
  final Widget Function(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> order,
  ) itemBuilder;

  const _OrderFilterList({
    required this.orders,
    required this.itemBuilder,
  });

  @override
  State<_OrderFilterList> createState() => _OrderFilterListState();
}

class _OrderFilterListState extends State<_OrderFilterList> {
  String selectedStatus = 'Semua';

  final List<String> filterStatus = [
    'Semua',
    'Menunggu',
    'Dimasak',
    'Siap Diambil',
    'Selesai',
  ];

  String _normalisasiStatus(String status) {
    if (status == 'Pending') return 'Menunggu';
    if (status == 'Diproses') return 'Dimasak';
    return status;
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders = widget.orders.where((order) {
      if (selectedStatus == 'Semua') return true;

      final status =
          _normalisasiStatus(order.data()['status']?.toString() ?? 'Menunggu');

      return status == selectedStatus;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: filterStatus.map((status) {
                final isSelected = selectedStatus == status;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(status),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        selectedStatus = status;
                      });
                    },
                    selectedColor: const Color(0xFF164E3B),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF164E3B),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? const Color(0xFF164E3B)
                          : Colors.grey.shade300,
                    ),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 6,
          ),
          child: Text(
            '${filteredOrders.length} pesanan ${selectedStatus == 'Semua' ? 'ditampilkan' : selectedStatus.toLowerCase()}',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ),

        Expanded(
          child: filteredOrders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tidak ada pesanan $selectedStatus',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    return widget.itemBuilder(
                      context,
                      filteredOrders[index],
                    );
                  },
                ),
        ),
      ],
    );
  }
}
