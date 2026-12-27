import 'package:material_ui/material_ui.dart';

import 'order_qr_screen.dart';

const Color ordersOrange = Color(0xFFF47B20);
const Color ordersBrown = Color(0xFF96500E);

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _selectedTab = 0; // 0: SEMUA, 1: AKTIF, 2: RIWAYAT

  final List<CustomerOrderItem> _dummyOrders = const [
    CustomerOrderItem(
      id: '1',
      orderCode: 'PKL-2026-081',
      merchantName: 'BAKERY ENAK',
      packageName: 'Bakery Mix Box',
      price: 'Rp25k',
      redeemDeadline: 'Segera Redeem Sebelum Pukul 23:00',
      orderTime: 'Hari ini, 18:15 WIB',
      imageUrl:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400',
      isActive: true,
    ),
    CustomerOrderItem(
      id: '2',
      orderCode: 'PKL-2026-082',
      merchantName: 'WARTEG BAHAGIA',
      packageName: 'Misteri Paket Kenyang',
      price: 'Rp15k',
      redeemDeadline: 'Segera Redeem Sebelum Pukul 22:00',
      orderTime: 'Hari ini, 17:40 WIB',
      imageUrl:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=400',
      isActive: true,
    ),
    CustomerOrderItem(
      id: '3',
      orderCode: 'PKL-2026-064',
      merchantName: 'KOPI KENANGAN SENJA',
      packageName: 'Coffee & Croissant Mystery',
      price: 'Rp18k',
      redeemDeadline: 'Sudah diklaim pada 15 Des 2026',
      orderTime: '15 Des 2026, 19:10 WIB',
      imageUrl:
          'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=400',
      isActive: false,
    ),
  ];

  List<CustomerOrderItem> get _filteredOrders {
    if (_selectedTab == 1) {
      return _dummyOrders.where((o) => o.isActive).toList();
    }
    if (_selectedTab == 2) {
      return _dummyOrders.where((o) => !o.isActive).toList();
    }
    return _dummyOrders;
  }

  void _showRedeemHelp(CustomerOrderItem order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Colors.black, width: 2),
        ),
        title: const Text(
          'Cara Klaim Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold, color: ordersBrown),
        ),
        content: Text(
          '1. Datang ke ${order.merchantName} sebelum batas waktu pengambilan.\n'
          '2. Tekan tombol "Lihat QR" lalu tunjukkan kode QR (${order.orderCode}) ke kasir.\n'
          '3. Staf toko akan memindai QR untuk menyerahkan paket misteri kamu.',
          style: const TextStyle(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'MENGERTI',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: ordersOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = _filteredOrders;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // =================================
            // HEADER
            // =================================
            Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 17),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.black, width: 3),
                ),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.receipt_long,
                      color: ordersOrange,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Pesanan Saya',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB8753F),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // =================================
            // FILTER TABS: SEMUA | AKTIF | RIWAYAT
            // =================================
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 16, 17, 12),
              child: Row(
                children: [
                  _buildFilterButton(label: 'SEMUA', index: 0),
                  const SizedBox(width: 10),
                  _buildFilterButton(label: 'AKTIF', index: 1),
                  const SizedBox(width: 10),
                  _buildFilterButton(label: 'RIWAYAT', index: 2),
                ],
              ),
            ),

            // =================================
            // SECTION TITLE + LIST PESANAN
            // =================================
            Expanded(
              child: orders.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada pesanan pada kategori ini.',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(17, 4, 17, 24),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            _selectedTab == 2
                                ? 'RIWAYAT PESANAN'
                                : 'SEDANG BERLANGSUNG',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: Color(0xFF555555),
                            ),
                          ),
                        ),
                        ...orders.map((order) => _buildOrderCard(order)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton({required String label, required int index}) {
    final isSelected = _selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? ordersOrange : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black, width: 2),
            boxShadow: const [
              BoxShadow(color: Colors.black, offset: Offset(2, 3)),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(CustomerOrderItem order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BARIS ATAS: FOTO + NAMA TOKO + PAKET + HARGA
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  order.imageUrl,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 72,
                    height: 72,
                    color: const Color(0xFFFFF3E8),
                    child: const Icon(Icons.fastfood, color: ordersOrange),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.merchantName,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: Color(0xFF777777),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      order.packageName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      order.price,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: ordersOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // KOTAK BATAS WAKTU REDEEM
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFFEAEAEA),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: Colors.black, width: 1.5),
            ),
            child: Row(
              children: [
                Icon(
                  order.isActive
                      ? Icons.access_time
                      : Icons.check_circle_outline,
                  size: 18,
                  color: Colors.black87,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    order.redeemDeadline,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF222222),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // BARIS BAWAH: TOMBOL LIHAT QR + TOMBOL BANTUAN (?)
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrderQrScreen(order: order),
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code_2, size: 22),
                    label: Text(
                      order.isActive ? 'Lihat QR' : 'Detail Struk QR',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: order.isActive
                          ? ordersOrange
                          : const Color(0xFF555555),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      side: const BorderSide(color: Colors.black, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => _showRedeemHelp(order),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Colors.black, offset: Offset(2, 3)),
                    ],
                  ),
                  child: const Icon(
                    Icons.help_outline,
                    color: Colors.black,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
