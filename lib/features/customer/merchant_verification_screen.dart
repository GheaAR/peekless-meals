import 'package:material_ui/material_ui.dart';

class MerchantVerificationScreen extends StatelessWidget {
  final String merchantCode;
  final String restaurantName;
  final String status; // verifying | approved | rejected
  final VoidCallback? onOpenDashboard;

  const MerchantVerificationScreen({
    super.key,
    required this.merchantCode,
    required this.restaurantName,
    this.status = 'verifying',
    this.onOpenDashboard,
  });

  static const Color orange = Color(0xFFF47B20);
  static const Color brown = Color(0xFF96500E);
  static const Color greenSoft = Color(0xFF8EF06C);

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final isApproved = normalized == 'approved';
    final isRejected = normalized == 'rejected';

    final statusLabel = isApproved
        ? 'Terverifikasi'
        : isRejected
        ? 'Ditolak'
        : 'Dalam Peninjauan';

    final badgeColor = isApproved
        ? greenSoft
        : isRejected
        ? const Color(0xFFFFD6D6)
        : const Color(0xFFFFF3CD);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 62,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.black, width: 2.5),
                ),
              ),
              child: Row(
                children: [
                  Image.asset('assets/images/logo.png', width: 34, height: 34),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'PEEKLESS MEALS',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: brown,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Buka Pusat Bantuan untuk status verifikasi.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.help_outline, color: brown),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 32, 22, 24),
                child: Column(
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: badgeColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2.5),
                        boxShadow: const [
                          BoxShadow(color: Colors.black, offset: Offset(3, 4)),
                        ],
                      ),
                      child: Icon(
                        isApproved
                            ? Icons.check
                            : isRejected
                            ? Icons.close
                            : Icons.hourglass_top,
                        size: 56,
                        color: isApproved
                            ? const Color(0xFF1F6E1B)
                            : isRejected
                            ? const Color(0xFFB3261E)
                            : brown,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      isApproved
                          ? 'Merchant Terverifikasi!'
                          : isRejected
                          ? 'Pengajuan Perlu Revisi'
                          : 'Pendaftaran Berhasil Dikirim!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isApproved
                          ? 'Restoran $restaurantName sudah aktif. Kamu bisa masuk ke Dashboard Merchant.'
                          : isRejected
                          ? 'Pengajuan $restaurantName belum disetujui. Silakan periksa kembali data lalu daftar ulang.'
                          : 'Terima kasih telah mendaftarkan $restaurantName di Peekless Meals. Tim admin sedang meninjau data restoran Anda (estimasi 1–2 hari kerja).',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF555555),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.black, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black, offset: Offset(3, 4)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE5B4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.black,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.assignment_turned_in_outlined,
                              color: brown,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'STATUS PENDAFTARAN',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  statusLabel,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.black,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              normalized.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          if (!isApproved) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Dashboard Merchant aktif setelah admin menyetujui pengajuan.',
                                ),
                              ),
                            );
                            return;
                          }
                          if (onOpenDashboard != null) {
                            onOpenDashboard!();
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(
                              color: Colors.black,
                              width: 2,
                            ),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Ke Dashboard',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: orange, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Butuh Bantuan? Hubungi Kami',
                          style: TextStyle(
                            color: orange,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'ID Merchant: $merchantCode',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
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
