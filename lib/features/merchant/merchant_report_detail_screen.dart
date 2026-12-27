import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color reportOrange = Color(0xFFF47B20);
const Color reportBrown = Color(0xFF96500E);

class MerchantReportDetailScreen extends StatefulWidget {
  final Map<String, dynamic> notification;

  const MerchantReportDetailScreen({super.key, required this.notification});

  @override
  State<MerchantReportDetailScreen> createState() =>
      _MerchantReportDetailScreenState();
}

class _MerchantReportDetailScreenState
    extends State<MerchantReportDetailScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  late Future<Map<String, dynamic>?> reportFuture;

  String get reportId {
    final metadata = widget.notification['metadata'];

    if (metadata is Map) {
      return metadata['report_id']?.toString() ?? '';
    }

    return '';
  }

  @override
  void initState() {
    super.initState();
    reportFuture = _fetchReport();
  }

  // ==========================================
  // MENGAMBIL LAPORAN DARI SUPABASE
  // ==========================================

  Future<Map<String, dynamic>?> _fetchReport() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    if (reportId.isEmpty) {
      throw Exception('ID laporan tidak ditemukan dalam notifikasi.');
    }

    final result = await supabase
        .from('reports')
        .select()
        .eq('id', reportId)
        .eq('merchant_id', user.id)
        .maybeSingle();

    if (result == null) {
      throw Exception('Laporan tidak ditemukan atau bukan milik akun ini.');
    }

    return Map<String, dynamic>.from(result);
  }

  // ==========================================
  // FORMAT TANGGAL
  // ==========================================

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString())?.toLocal();

    if (date == null) return '-';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}, '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  // ==========================================
  // MEMBACA DATA JSONB
  // ==========================================

  List<String> _getStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }

    return [];
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: FutureBuilder<Map<String, dynamic>?>(
                future: reportFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: reportOrange),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildError(snapshot.error.toString());
                  }

                  final report = snapshot.data;

                  if (report == null) {
                    return _buildError('Data laporan tidak ditemukan.');
                  }

                  return _buildReportContent(report);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader() {
    return SizedBox(
      height: 60,
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: reportBrown),
          ),
          const Text(
            'Report Details',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: reportBrown,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ERROR
  // ==========================================

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 55),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  reportFuture = _fetchReport();
                });
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // KONTEN LAPORAN
  // ==========================================

  Widget _buildReportContent(Map<String, dynamic> report) {
    final photos = _getStringList(report['evidence_photos']);

    final instructions = _getStringList(report['admin_instructions']);

    final status = report['status']?.toString() ?? '-';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildReportCard(report, status),

          const SizedBox(height: 25),

          _buildSectionTitle(
            Icons.description_outlined,
            'Detail Pelanggaran',
            reportBrown,
          ),

          const SizedBox(height: 12),

          _buildDescription(
            report['description']?.toString() ?? 'Tidak ada deskripsi laporan.',
          ),

          const SizedBox(height: 25),

          _buildSectionTitle(
            Icons.photo_library_outlined,
            'Bukti Foto',
            reportBrown,
          ),

          const SizedBox(height: 12),

          _buildPhotos(photos),

          const SizedBox(height: 25),

          _buildSectionTitle(
            Icons.assignment_outlined,
            'Instruksi Admin',
            Colors.green.shade800,
          ),

          const SizedBox(height: 12),

          _buildInstructions(instructions),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU LAPORAN
  // ==========================================

  Widget _buildReportCard(Map<String, dynamic> report, String status) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDADA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '▲ PENTING',
                  style: TextStyle(
                    color: Color(0xFFB82020),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  report['report_number']?.toString() ?? '-',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Text(
            report['title']?.toString() ?? '-',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 17,
                color: Colors.black54,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Diterima: ${_formatDate(report['created_at'])}',
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(Icons.info_outline, size: 17, color: Colors.black54),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Status: $status',
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // JUDUL BAGIAN
  // ==========================================

  Widget _buildSectionTitle(IconData icon, String title, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // DESKRIPSI
  // ==========================================

  Widget _buildDescription(String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F3),
        borderRadius: BorderRadius.circular(13),
        border: const Border(left: BorderSide(color: reportBrown, width: 4)),
      ),
      child: Text(
        description,
        style: const TextStyle(
          fontSize: 15,
          height: 1.6,
          color: Color(0xFF333333),
        ),
      ),
    );
  }

  // ==========================================
  // BUKTI FOTO
  // ==========================================

  Widget _buildPhotos(List<String> photos) {
    if (photos.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'Belum ada bukti foto yang dilampirkan.',
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: photos.map((url) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            url,
            width: 150,
            height: 165,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) {
              return Container(
                width: 150,
                height: 165,
                color: Colors.grey.shade200,
                child: const Icon(Icons.broken_image),
              );
            },
          ),
        );
      }).toList(),
    );
  }

  // ==========================================
  // INSTRUKSI ADMIN
  // ==========================================

  Widget _buildInstructions(List<String> instructions) {
    if (instructions.isEmpty) {
      return const Text(
        'Belum ada instruksi dari admin.',
        style: TextStyle(color: Colors.black54),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFEAFBE8),
        border: Border.all(color: const Color(0xFFA5E99C)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: instructions.map((instruction) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    instruction,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ==========================================
  // CARD DECORATION
  // ==========================================

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFEAEAEA)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.035),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}
