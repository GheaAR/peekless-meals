import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'main_navigation.dart';

const Color qrOrange = Color(0xFFF47B20);
const Color qrBrown = Color(0xFF96500E);
const Color qrGreen = Color(0xFF1DB954);

class CustomerOrderItem {
  final String id;
  final String orderCode;
  final String merchantName;
  final String packageName;
  final String price;
  final String redeemDeadline;
  final String orderTime;
  final String imageUrl;
  final bool isActive;

  const CustomerOrderItem({
    required this.id,
    required this.orderCode,
    required this.merchantName,
    required this.packageName,
    required this.price,
    required this.redeemDeadline,
    required this.orderTime,
    required this.imageUrl,
    required this.isActive,
  });
}

class OrderQrScreen extends StatelessWidget {
  final CustomerOrderItem order;

  const OrderQrScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.black, width: 2),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: qrBrown),
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'Pesanan Saya',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: qrBrown,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  children: [
                    // BADGE CENTANG HIJAU
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        color: qrGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2.5),
                        boxShadow: const [
                          BoxShadow(color: Colors.black, offset: Offset(3, 4)),
                        ],
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'PEMBAYARAN BERHASIL!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Tunjukkan QR ke staf toko untuk klaim',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                    ),

                    const SizedBox(height: 24),

                    // KARTU QR REDEMPTION
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.black, width: 2),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black,
                                offset: Offset(4, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // KOTAK QR CODE
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAF8F5),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.black,
                                    width: 1.8,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      'Redeem Your Surprise Meal',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      'Scan to Claim',
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: Color(0xFF666666),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    QrImageView(
                                      data: order.orderCode,
                                      version: QrVersions.auto,
                                      size: 185,
                                      backgroundColor: Colors.transparent,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 18),

                              // NAMA PAKET & TOKO
                              Text(
                                order.packageName,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.storefront,
                                    size: 16,
                                    color: Color(0xFF555555),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    order.merchantName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF555555),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // GARIS PUTUS-PUTUS PEMISAH
                              Row(
                                children: List.generate(
                                  32,
                                  (index) => Expanded(
                                    child: Container(
                                      height: 1.5,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      color: index.isEven
                                          ? Colors.black54
                                          : Colors.transparent,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // WAKTU ORDER & ORDER ID
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'WAKTU ORDER',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF888888),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        order.orderTime,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text(
                                        'ORDER ID',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF888888),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        order.orderCode,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.bold,
                                          color: qrOrange,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // AKSEN RIBBON ORANYE DI SUDUT KANAN ATAS KARTU
                        Positioned(
                          top: -8,
                          right: -6,
                          child: Transform.rotate(
                            angle: 0.25,
                            child: Container(
                              width: 34,
                              height: 22,
                              decoration: BoxDecoration(
                                color: qrOrange,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: Colors.black,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // TOMBOL KEMBALI KE BERANDA
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const MainNavigation(initialIndex: 0),
                            ),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: qrOrange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          side: const BorderSide(color: Colors.black, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text(
                          'KEMBALI KE BERANDA',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
