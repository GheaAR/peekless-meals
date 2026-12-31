import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ============================================================================
// 1. PUSH NOTIFICATION BROADCAST
// ============================================================================
class PushNotificationBroadcastScreen extends StatefulWidget {
  const PushNotificationBroadcastScreen({super.key});

  @override
  State<PushNotificationBroadcastScreen> createState() =>
      _PushNotificationBroadcastScreenState();
}

class _PushNotificationBroadcastScreenState
    extends State<PushNotificationBroadcastScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _accentGreen = Color(0xFF267B24);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  String _targetAudience = 'Semua Pengguna & Merchant';
  bool _isSending = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendBroadcast() async {
    if (_titleController.text.trim().isEmpty ||
        _messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan isi pesan wajib diisi.')),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      await Supabase.instance.client.from('broadcast_notifications').insert({
        'title': _titleController.text.trim(),
        'message': _messageController.text.trim(),
        'target': _targetAudience,
      });
    } catch (_) {}

    if (!mounted) return;
    setState(() => _isSending = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _accentGreen,
        content: Text('Broadcast berhasil dikirim ke $_targetAudience!'),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final targets = [
      'Semua Pengguna & Merchant',
      'Hanya Customer Aktif',
      'Hanya Merchant Aktif',
    ];

    return Scaffold(
      backgroundColor: _scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _secondaryBrown),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Push Notification Broadcast',
          style: TextStyle(
            color: _textDark,
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEDE6DF)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Target Penerima',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _targetAudience,
                items: targets
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _targetAudience = val);
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Judul Notifikasi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Flash Sale Mystery Box Malam Ini!',
                  hintStyle: const TextStyle(fontSize: 13, color: _textMuted),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _primaryOrange),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Isi Pesan Broadcast',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _messageController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tulis pengumuman atau info promo untuk pengguna...',
                  hintStyle: const TextStyle(fontSize: 13, color: _textMuted),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _primaryOrange),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSending ? null : _sendBroadcast,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: Text(
                    _isSending ? 'Mengirim...' : 'Kirim Pesan Broadcast',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _secondaryBrown,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 2. BANNER / PROMO MANAGEMENT
// ============================================================================
class BannerPromoManagementScreen extends StatefulWidget {
  const BannerPromoManagementScreen({super.key});

  @override
  State<BannerPromoManagementScreen> createState() =>
      _BannerPromoManagementScreenState();
}

class _BannerPromoManagementScreenState
    extends State<BannerPromoManagementScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _softOrangeBg = Color(0xFFFFF4E8);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  final TextEditingController _bannerTitleController = TextEditingController();
  final TextEditingController _bannerSubtitleController =
      TextEditingController();

  final List _banners = [
    {
      'title': 'Flash Sale Mystery Box 62%',
      'subtitle': 'Berakhir pukul 21:00 WIB • Halaman Utama',
      'active': true,
    },
    {
      'title': 'Selamatkan Bumi dari Food Waste',
      'subtitle': 'Edukasi Sustainability • Halaman Utama',
      'active': true,
    },
    {
      'title': 'Promo Pengguna Baru Rp 10.000',
      'subtitle': 'Khusus transaksi pertama • Nonaktif',
      'active': false,
    },
  ];

  @override
  void dispose() {
    _bannerTitleController.dispose();
    _bannerSubtitleController.dispose();
    super.dispose();
  }

  void _showAddBannerDialog() {
    _bannerTitleController.clear();
    _bannerSubtitleController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Tambah Banner Promo',
          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _bannerTitleController,
              decoration: InputDecoration(
                hintText: 'Judul banner promo...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bannerSubtitleController,
              decoration: InputDecoration(
                hintText: 'Keterangan singkat / periode...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: _textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              if (_bannerTitleController.text.trim().isNotEmpty) {
                setState(() {
                  _banners.add({
                    'title': _bannerTitleController.text.trim(),
                    'subtitle': _bannerSubtitleController.text.trim().isEmpty
                        ? 'Banner Aktif • Halaman Utama'
                        : _bannerSubtitleController.text.trim(),
                    'active': true,
                  });
                });
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryOrange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _secondaryBrown),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Banner / Promo Management',
          style: TextStyle(
            color: _textDark,
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showAddBannerDialog,
            icon: const Icon(Icons.add_circle_rounded, color: _primaryOrange),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _banners.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = Map<String, dynamic>.from(_banners[index] as Map);
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFEDE6DF)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _softOrangeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.view_carousel_rounded,
                    color: _primaryOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title'].toString(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item['subtitle'].toString(),
                        style: const TextStyle(fontSize: 12, color: _textMuted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  activeThumbColor: _primaryOrange,
                  value: item['active'] == true,
                  onChanged: (v) {
                    setState(() {
                      item['active'] = v;
                      _banners[index] = item;
                    });
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// 3. KATEGORI MAKANAN
// ============================================================================
class FoodCategoryManagementScreen extends StatefulWidget {
  const FoodCategoryManagementScreen({super.key});

  @override
  State<FoodCategoryManagementScreen> createState() =>
      _FoodCategoryManagementScreenState();
}

class _FoodCategoryManagementScreenState
    extends State<FoodCategoryManagementScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _softOrangeBg = Color(0xFFFFF4E8);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  final TextEditingController _catController = TextEditingController();

  final List _categories = [
    {'name': 'Makanan Berat', 'active': true},
    {'name': 'Bakery & Pastry', 'active': true},
    {'name': 'Dessert & Camilan', 'active': true},
    {'name': 'Coffee & Minuman', 'active': true},
    {'name': 'Main Course', 'active': true},
  ];

  @override
  void dispose() {
    _catController.dispose();
    super.dispose();
  }

  void _addCategory() {
    _catController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Tambah Kategori Makanan',
          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: _catController,
          decoration: InputDecoration(
            hintText: 'Nama kategori mystery meals...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: _textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              if (_catController.text.trim().isNotEmpty) {
                setState(() {
                  _categories.add({
                    'name': _catController.text.trim(),
                    'active': true,
                  });
                });
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryOrange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _secondaryBrown),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Daftar Kategori Makanan',
          style: TextStyle(
            color: _textDark,
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _addCategory,
            icon: const Icon(Icons.add_circle_rounded, color: _primaryOrange),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = Map<String, dynamic>.from(_categories[index] as Map);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFEDE6DF)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _softOrangeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.restaurant_rounded,
                    color: _primaryOrange,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item['name'].toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                ),
                Switch(
                  activeThumbColor: _primaryOrange,
                  value: item['active'] == true,
                  onChanged: (v) {
                    setState(() {
                      item['active'] = v;
                      _categories[index] = item;
                    });
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade600,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _categories.removeAt(index));
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// 4. TERMS & CONDITIONS MANAGEMENT (PRO STRUCTURE)
// ============================================================================
class TermsConditionsManagementScreen extends StatefulWidget {
  const TermsConditionsManagementScreen({super.key});

  @override
  State<TermsConditionsManagementScreen> createState() =>
      _TermsConditionsManagementScreenState();
}

class _TermsConditionsManagementScreenState
    extends State<TermsConditionsManagementScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _softOrangeBg = Color(0xFFFFF4E8);
  static const Color _accentGreen = Color(0xFF267B24);
  static const Color _softGreenBg = Color(0xFFEAF6EA);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  String _targetRole = 'Customer & Merchant';

  final List _clauses = [
    {
      'title': 'Pasal 1 • Ketentuan Umum Mystery Box',
      'content':
          'Setiap paket Mystery Box berisi makanan surplus layak konsumsi pada hari yang sama. Pengguna hanya mengetahui kategori makanan dan estimasi nilai porsi tanpa rincian menu spesifik sebelum pengambilan.',
    },
    {
      'title': 'Pasal 2 • Jadwal & Mekanisme QR Redemption',
      'content':
          'Kode QR penukaran aktif mulai pukul 20:00 WIB hingga batas jam tutup operasional masing-masing merchant. Satu kode QR hanya berlaku untuk satu kali pemindaian di lokasi outlet.',
    },
    {
      'title': 'Pasal 3 • Kebijakan Pembatalan & Refund Balance',
      'content':
          'Pesanan yang dibatalkan oleh pihak merchant atau mengalami kendala kualitas akan dikembalikan otomatis ke saldo Refund Balance pengguna dan dapat digunakan kembali atau ditarik.',
    },
    {
      'title': 'Pasal 4 • Standar Keamanan Pangan Mitra',
      'content':
          'Seluruh mitra restoran, kafe, dan bakery wajib memastikan makanan surplus dikemas secara higienis, bebas kontaminasi, dan memenuhi standar kelayakan konsumsi.',
    },
  ];

  void _openClauseEditor({int? index}) {
    final bool isEdit = index != null;
    final existing = isEdit
        ? Map<String, dynamic>.from(_clauses[index] as Map)
        : <String, dynamic>{};

    final titleCtrl =
        TextEditingController(text: existing['title']?.toString() ?? '');
    final bodyCtrl =
        TextEditingController(text: existing['content']?.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0D7CE),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEdit ? 'Edit Pasal Syarat & Ketentuan' : 'Tambah Pasal Baru',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Judul Pasal / Bagian',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  hintText: 'Contoh: Pasal 5 • Hak Kekayaan Intelektual',
                  filled: true,
                  fillColor: _scaffoldBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5DDD5)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Isi Ketentuan',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: bodyCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tuliskan rincian aturan pada pasal ini...',
                  filled: true,
                  fillColor: _scaffoldBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5DDD5)),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty ||
                        bodyCtrl.text.trim().isEmpty) {
                      return;
                    }
                    setState(() {
                      final entry = {
                        'title': titleCtrl.text.trim(),
                        'content': bodyCtrl.text.trim(),
                      };
                      if (isEdit) {
                        _clauses[index] = entry;
                      } else {
                        _clauses.add(entry);
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isEdit ? 'Perbarui Pasal' : 'Tambahkan Pasal',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPreviewModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.9,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Pratinjau Tampilan Pengguna',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: _secondaryBrown,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Berlaku untuk: $_targetRole • Versi 2.4',
              style: const TextStyle(fontSize: 12, color: _textMuted),
            ),
            const Divider(height: 24),
            for (final raw in _clauses) ...[
              Text(
                (raw as Map)['title'].toString(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                raw['content'].toString(),
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: _textMuted,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _secondaryBrown),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Terms & Conditions',
          style: TextStyle(
            color: _textDark,
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showPreviewModal,
            tooltip: 'Pratinjau Pengguna',
            icon: const Icon(Icons.visibility_outlined, color: _secondaryBrown),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                // Header Status Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEDE6DF)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: _softOrangeBg,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.gavel_rounded,
                              color: _primaryOrange,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dokumen Syarat & Ketentuan',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: _textDark,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Versi 2.4 • Diperbarui 31 Des 2026',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: _textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _softGreenBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'AKTIF',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: _accentGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          for (final role in [
                            'Customer & Merchant',
                            'Khusus Merchant',
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(
                                  role,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: _targetRole == role
                                        ? Colors.white
                                        : _textMuted,
                                  ),
                                ),
                                selected: _targetRole == role,
                                selectedColor: _secondaryBrown,
                                backgroundColor: _scaffoldBg,
                                onSelected: (_) =>
                                    setState(() => _targetRole = role),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daftar Pasal (${_clauses.length})',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: _secondaryBrown,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _openClauseEditor(),
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        size: 18,
                        color: _primaryOrange,
                      ),
                      label: const Text(
                        'Tambah Pasal',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _primaryOrange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (int i = 0; i < _clauses.length; i++) ...[
                  _buildClauseCard(
                    i,
                    Map<String, dynamic>.from(_clauses[i] as Map),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          _buildBottomPublishBar(
            label: 'Publikasikan Pembaruan S&K',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: _accentGreen,
                  content: Text('Terms & Conditions berhasil dipublikasikan!'),
                ),
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildClauseCard(int index, Map<String, dynamic> clause) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFEDE6DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  clause['title'].toString(),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
              ),
              InkWell(
                onTap: () => _openClauseEditor(index: index),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: _primaryOrange,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () => setState(() => _clauses.removeAt(index)),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: Colors.red.shade600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            clause['content'].toString(),
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: _textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomPublishBar({
    required String label,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDE6DF))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.publish_rounded, size: 19),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryOrange,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 5. FAQ & HELP CENTER MANAGEMENT (PRO Q&A BUILDER)
// ============================================================================
class FaqManagementScreen extends StatefulWidget {
  const FaqManagementScreen({super.key});

  @override
  State<FaqManagementScreen> createState() => _FaqManagementScreenState();
}

class _FaqManagementScreenState extends State<FaqManagementScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _softOrangeBg = Color(0xFFFFF4E8);
  static const Color _accentGreen = Color(0xFF267B24);
  static const Color _softGreenBg = Color(0xFFEAF6EA);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  final List _faqs = [
    {
      'category': 'Pemesanan & QR',
      'question': 'Bagaimana cara menukar Mystery Box di restoran?',
      'answer':
          'Buka halaman Pesanan Saya, pilih pesanan aktif, lalu tunjukkan kode QR kepada kasir atau staf merchant mulai pukul 20:00 WIB.',
    },
    {
      'category': 'Refund & Saldo',
      'question': 'Bagaimana jika pesanan tidak diambil atau dibatalkan?',
      'answer':
          'Dana transaksi yang memenuhi ketentuan akan otomatis masuk ke Refund Balance dan dapat ditarik ke GoPay, OVO, ShopeePay, atau Transfer Bank.',
    },
    {
      'category': 'Pemesanan & QR',
      'question': 'Apakah saya bisa memilih isi menu di dalam Mystery Box?',
      'answer':
          'Tidak bisa. Sesuai konsep Mystery Box Dining, Anda hanya memilih kategori makanan dan restoran, sementara isinya merupakan kejutan makanan surplus terbaik hari itu.',
    },
    {
      'category': 'Mitra Merchant',
      'question': 'Berapa lama proses verifikasi pendaftaran merchant baru?',
      'answer':
          'Tim Admin Peekless Meals akan meninjau kelengkapan SIUP, KTP pemilik, dan data outlet maksimal dalam 1x24 jam kerja.',
    },
  ];

  List get _filteredFaqs {
    return _faqs.where((raw) {
      final item = Map<String, dynamic>.from(raw as Map);
      final matchCat =
          _selectedCategory == 'Semua' || item['category'] == _selectedCategory;
      final q = _searchQuery.toLowerCase();
      final matchQuery = q.isEmpty ||
          item['question'].toString().toLowerCase().contains(q) ||
          item['answer'].toString().toLowerCase().contains(q);
      return matchCat && matchQuery;
    }).toList();
  }

  void _openFaqEditor({int? realIndex}) {
    final bool isEdit = realIndex != null;
    final existing = isEdit
        ? Map<String, dynamic>.from(_faqs[realIndex] as Map)
        : <String, dynamic>{};

    final qCtrl =
        TextEditingController(text: existing['question']?.toString() ?? '');
    final aCtrl =
        TextEditingController(text: existing['answer']?.toString() ?? '');
    String chosenCat = existing['category']?.toString() ?? 'Pemesanan & QR';

    final categories = ['Pemesanan & QR', 'Refund & Saldo', 'Mitra Merchant'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0D7CE),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEdit ? 'Edit Pertanyaan FAQ' : 'Tambah Pertanyaan FAQ Baru',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Kategori Topik',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: chosenCat,
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => chosenCat = v);
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _scaffoldBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pertanyaan (Question)',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: qCtrl,
                decoration: InputDecoration(
                  hintText: 'Tulis pertanyaan yang sering diajukan...',
                  filled: true,
                  fillColor: _scaffoldBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Jawaban (Answer)',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: aCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Tulis penjelasan jawaban yang jelas...',
                  filled: true,
                  fillColor: _scaffoldBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    if (qCtrl.text.trim().isEmpty || aCtrl.text.trim().isEmpty) {
                      return;
                    }
                    setState(() {
                      final entry = {
                        'category': chosenCat,
                        'question': qCtrl.text.trim(),
                        'answer': aCtrl.text.trim(),
                      };
                      if (isEdit) {
                        _faqs[realIndex] = entry;
                      } else {
                        _faqs.insert(0, entry);
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isEdit ? 'Simpan Perubahan FAQ' : 'Tambahkan ke Pusat Bantuan',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cats = ['Semua', 'Pemesanan & QR', 'Refund & Saldo', 'Mitra Merchant'];
    final visibleList = _filteredFaqs;

    return Scaffold(
      backgroundColor: _scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _secondaryBrown),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'FAQ & Help Center',
          style: TextStyle(
            color: _textDark,
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => _openFaqEditor(),
              icon: const Icon(Icons.add_rounded, size: 19, color: _primaryOrange),
              label: const Text(
                'Tambah',
                style: TextStyle(
                  color: _primaryOrange,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Cari pertanyaan di pusat bantuan...',
                    hintStyle: const TextStyle(fontSize: 13, color: _textMuted),
                    prefixIcon: const Icon(Icons.search_rounded, color: _textMuted),
                    filled: true,
                    fillColor: _scaffoldBg,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: cats.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final c = cats[idx];
                      final selected = _selectedCategory == c;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = c),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? _primaryOrange : _scaffoldBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? _primaryOrange
                                  : const Color(0xFFE5DDD5),
                            ),
                          ),
                          child: Text(
                            c,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : _textMuted,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              itemCount: visibleList.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final item =
                    Map<String, dynamic>.from(visibleList[index] as Map);
                final realIndex = _faqs.indexOf(visibleList[index]);

                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color(0xFFEDE6DF)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: item['category'] == 'Mitra Merchant'
                                  ? _softGreenBg
                                  : _softOrangeBg,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              item['category'].toString(),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: item['category'] == 'Mitra Merchant'
                                    ? _accentGreen
                                    : _secondaryBrown,
                              ),
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () => _openFaqEditor(realIndex: realIndex),
                            child: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: _primaryOrange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () =>
                                setState(() => _faqs.removeAt(realIndex)),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: Colors.red.shade600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['question'].toString(),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item['answer'].toString(),
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: _textMuted,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 6. PRIVACY POLICY UPDATES (PRO POLICY MANAGER)
// ============================================================================
class PrivacyPolicyManagementScreen extends StatefulWidget {
  const PrivacyPolicyManagementScreen({super.key});

  @override
  State<PrivacyPolicyManagementScreen> createState() =>
      _PrivacyPolicyManagementScreenState();
}

class _PrivacyPolicyManagementScreenState
    extends State<PrivacyPolicyManagementScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _accentGreen = Color(0xFF267B24);
  static const Color _softGreenBg = Color(0xFFEAF6EA);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  final TextEditingController _versionController =
      TextEditingController(text: 'v1.3 — Berlaku Efektif 2026');
  bool _requireUserReconsent = true;

  final List _sections = [
    {
      'title': '1. Data yang Kami Kumpulkan',
      'body':
          'Peekless Meals mengumpulkan nama lengkap, nomor WhatsApp aktif, alamat email, koordinat lokasi untuk pencarian restoran terdekat, serta dokumen legalitas (SIUP & KTP) khusus mitra merchant.',
    },
    {
      'title': '2. Penggunaan Data & Lokasi',
      'body':
          'Data lokasi hanya digunakan saat aplikasi aktif untuk menampilkan penawaran Mystery Box di sekitar pengguna dan memvalidasi jarak pengambilan pesanan.',
    },
    {
      'title': '3. Keamanan & Penyimpanan Data',
      'body':
          'Seluruh data akun dan riwayat transaksi dienkripsi dan disimpan melalui infrastruktur cloud terproteksi serta tidak pernah diperjualbelikan kepada pihak ketiga.',
    },
  ];

  @override
  void dispose() {
    _versionController.dispose();
    super.dispose();
  }

  void _editSection(int index) {
    final sec = Map<String, dynamic>.from(_sections[index] as Map);
    final titleCtrl = TextEditingController(text: sec['title'].toString());
    final bodyCtrl = TextEditingController(text: sec['body'].toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Perbarui Bagian Kebijakan Privasi',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(
                labelText: 'Judul Bagian',
                filled: true,
                fillColor: _scaffoldBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bodyCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Isi Kebijakan',
                filled: true,
                fillColor: _scaffoldBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _sections[index] = {
                      'title': titleCtrl.text.trim(),
                      'body': bodyCtrl.text.trim(),
                    };
                  });
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Simpan Bagian',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _secondaryBrown),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Privacy Policy Updates',
          style: TextStyle(
            color: _textDark,
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEDE6DF)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: _softGreenBg,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              color: _accentGreen,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Metadata Kebijakan Privasi',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: _textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _versionController,
                        decoration: InputDecoration(
                          labelText: 'Label Versi & Tanggal Berlaku',
                          filled: true,
                          fillColor: _scaffoldBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFE5DDD5),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: _primaryOrange,
                        title: const Text(
                          'Notifikasi Persetujuan Ulang',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                          ),
                        ),
                        subtitle: const Text(
                          'Minta pengguna menyetujui pembaruan privasi saat membuka aplikasi',
                          style: TextStyle(fontSize: 11.5, color: _textMuted),
                        ),
                        value: _requireUserReconsent,
                        onChanged: (v) =>
                            setState(() => _requireUserReconsent = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Klausul Perlindungan Data',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: _secondaryBrown,
                  ),
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < _sections.length; i++) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFEDE6DF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                (_sections[i] as Map)['title'].toString(),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: _textDark,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => _editSection(i),
                              icon: const Icon(
                                Icons.edit_note_rounded,
                                color: _primaryOrange,
                              ),
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (_sections[i] as Map)['body'].toString(),
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: _textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFEDE6DF))),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: _accentGreen,
                      content: Text('Privacy Policy berhasil diperbarui!'),
                    ),
                  );
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.shield_outlined, size: 19),
                label: const Text(
                  'Simpan & Terapkan Kebijakan',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _secondaryBrown,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}