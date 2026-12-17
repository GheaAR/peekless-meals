import 'package:material_ui/material_ui.dart';

const Color helpOrange = Color(0xFFF47B20);
const Color helpBrown = Color(0xFFB8753F);
const Color helpGreen = Color(0xFF25D366);

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});
}

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int? _expandedIndex;

  final List<_FaqItem> _faqs = const [
    _FaqItem(
      question: 'Cara pesan makanan?',
      answer: 'Pilih menu Surprise Deal di halaman Explore atau Map, tekan "Pesan Sekarang", lalu selesaikan pembayaran. Setelah berhasil, tunjukkan kode QR di tab Orders ke staf toko saat pengambilan.',
    ),
    _FaqItem(
      question: 'Masalah dengan pembayaran?',
      answer: 'Pastikan saldo atau jaringan internet stabil. Jika pembayaran sudah terpotong tetapi status pesanan belum berubah, tunggu 5–10 menit atau hubungi tim kami melalui tombol WhatsApp di bawah.',
    ),
    _FaqItem(
      question: 'Cara refund saldo?',
      answer: 'Refund dapat diajukan jika toko membatalkan pesanan atau kehabisan stok saat pengambilan. Silakan kirimkan Order ID kamu ke layanan WhatsApp kami untuk proses pengembalian dana.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_FaqItem> get _filteredFaqs {
    if (_query.trim().isEmpty) return _faqs;
    final q = _query.trim().toLowerCase();
    return _faqs
        .where(
          (faq) =>
              faq.question.toLowerCase().contains(q) ||
              faq.answer.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final faqs = _filteredFaqs;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // =================================
            // HEADER
            // =================================
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.black, width: 2.5),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: helpBrown),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Pusat Bantuan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: helpBrown,
                    ),
                  ),
                ],
              ),
            ),

            // =================================
            // KONTEN UTAMA
            // =================================
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SEARCH BAR
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black, offset: Offset(3, 4)),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _query = value;
                            _expandedIndex = null;
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: 'Cari bantuan...',
                          hintStyle: TextStyle(
                            color: Color(0xFF777777),
                            fontSize: 15,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Color(0xFF555555),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // KARTU UTAMA: BUTUH BANTUAN LEBIH LANJUT?
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.black, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black, offset: Offset(3, 4)),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 78,
                            height: 78,
                            decoration: BoxDecoration(
                              color: helpOrange,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black,
                                width: 2.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black,
                                  offset: Offset(2, 3),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.help_rounded,
                                color: Colors.white,
                                size: 46,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'BUTUH BANTUAN\nLEBIH LANJUT?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Kami siap membantu Anda kapan saja 24/7 untuk setiap pesanan misterius Anda.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              color: Color(0xFF555555),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),

                    // HEADER PERTANYAAN UMUM
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 22,
                          decoration: BoxDecoration(
                            color: helpOrange,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Pertanyaan Umum',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // LIST FAQ ACCORDION
                    if (faqs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Tidak ada pertanyaan yang cocok dengan pencarianmu.',
                          style: TextStyle(color: Color(0xFF666666)),
                        ),
                      )
                    else
                      ...List.generate(faqs.length, (index) {
                        final faq = faqs[index];
                        final isExpanded = _expandedIndex == index;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.black, width: 2),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black,
                                offset: Offset(3, 4),
                              ),
                            ],
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              setState(() {
                                _expandedIndex = isExpanded ? null : index;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          faq.question,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        isExpanded
                                            ? Icons.keyboard_arrow_up
                                            : Icons.keyboard_arrow_down,
                                        color: Colors.black,
                                      ),
                                    ],
                                  ),
                                  if (isExpanded) ...[
                                    const SizedBox(height: 10),
                                    const Divider(
                                      height: 1,
                                      color: Color(0xFFDDDDDD),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      faq.answer,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        height: 1.45,
                                        color: Color(0xFF444444),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                    const SizedBox(height: 14),

                    // TOMBOL HUBUNGI WHATSAPP
                    Container(
                      width: double.infinity,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black, offset: Offset(3, 4)),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Membuka layanan pelanggan WhatsApp Peekless Meals...',
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble,
                                color: helpGreen,
                                size: 22,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Hubungi WhatsApp',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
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
