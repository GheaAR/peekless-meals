import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'merchant_report_detail_screen.dart';

const Color orange = Color(0xFFF47B20);
const Color brown = Color(0xFF96500E);

class MerchantNotificationScreen extends StatefulWidget {
  final Future<void> Function(Map<String, dynamic>)? onReviewReport;

  const MerchantNotificationScreen({super.key, this.onReviewReport});

  @override
  State<MerchantNotificationScreen> createState() =>
      _MerchantNotificationScreenState();
}

class _MerchantNotificationScreenState
    extends State<MerchantNotificationScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  int selectedTab = 0;

  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> notifications = [];

  RealtimeChannel? notificationChannel;

  final List<String> tabs = [
    'Semua',
    'Peringatan',
    'Pesanan',
    'Produk',
    'Pelanggan',
    'Informasi',
    'Sistem',
  ];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  // ==========================================
  // INISIALISASI NOTIFIKASI
  // ==========================================

  Future<void> _initializeNotifications() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Silakan login sebagai Merchant terlebih dahulu.';
      });

      return;
    }

    notificationChannel = supabase
        .channel('merchant-notifications-${user.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: user.id,
          ),
          callback: (payload) {
            _fetchNotifications();
          },
        )
        .subscribe((status, error) {
          debugPrint('Merchant realtime status: $status');

          if (error != null) {
            debugPrint('Merchant realtime error: $error');
          }
        });

    await _fetchNotifications(showLoading: true);
  }

  // ==========================================
  // MENGAMBIL DATA NOTIFIKASI
  // ==========================================

  Future<void> _fetchNotifications({bool showLoading = false}) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Silakan login terlebih dahulu.';
      });

      return;
    }

    if (showLoading && mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      debugPrint('MERCHANT USER ID: ${user.id}');

      // Mengambil notifikasi berdasarkan user_id.
      // Tidak menggunakan actor_role karena kolom tersebut
      // belum dipastikan tersedia pada tabel notifications.

      final result = await supabase
          .from('notifications')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        notifications = List<Map<String, dynamic>>.from(result);

        isLoading = false;
        errorMessage = null;
      });

      debugPrint('Jumlah notifikasi merchant: ${notifications.length}');
    } catch (e) {
      debugPrint('Merchant notification error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Gagal mengambil notifikasi. Silakan coba lagi.';
      });
    }
  }

  // ==========================================
  // MEMBACA METADATA
  // ==========================================

  Map<String, dynamic> _getMetadata(Map<String, dynamic> notification) {
    final metadata = notification['metadata'];

    if (metadata is Map) {
      return Map<String, dynamic>.from(metadata);
    }

    return {};
  }

  // ==========================================
  // MENDAPATKAN KATEGORI
  // ==========================================

  String _getCategory(Map<String, dynamic> notification) {
    final metadata = _getMetadata(notification);

    final category = metadata['category']?.toString();

    if (category != null && category.isNotEmpty) {
      return category;
    }

    final type = notification['type']?.toString();

    switch (type) {
      case 'Pesanan':
        return 'Pesanan';

      case 'Promo':
        return 'Informasi';

      case 'Aktivitas':
        return 'Sistem';

      default:
        return 'Informasi';
    }
  }

  // ==========================================
  // FILTER KATEGORI
  // ==========================================

  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedTab == 0) {
      return notifications;
    }

    final selectedCategory = tabs[selectedTab];

    return notifications.where((item) {
      return _getCategory(item) == selectedCategory;
    }).toList();
  }

  // ==========================================
  // JUMLAH BELUM DIBACA
  // ==========================================

  int get unreadCount {
    return notifications.where((item) {
      return item['is_read'] != true;
    }).length;
  }

  // ==========================================
  // MENANDAI SUDAH DIBACA
  // ==========================================

  Future<void> _markAsRead(Map<String, dynamic> notification) async {
    if (notification['is_read'] == true) return;

    final user = supabase.auth.currentUser;

    if (user == null) return;

    try {
      await supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notification['id'])
          .eq('user_id', user.id);

      if (!mounted) return;

      setState(() {
        notification['is_read'] = true;
      });
    } catch (e) {
      debugPrint('Mark as read error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memperbarui notifikasi.')),
      );
    }
  }

  // ==========================================
  // TOMBOL AKSI NOTIFIKASI
  // ==========================================

  Future<void> _handleNotificationAction(
    Map<String, dynamic> notification,
  ) async {
    final metadata = _getMetadata(notification);

    final actionLabel = metadata['action_label']?.toString() ?? '';

    if (actionLabel.isEmpty) return;

    if (actionLabel.toLowerCase() == 'tinjau laporan') {
      await _openReportDetail(notification, metadata);
      return;
    }

    await _markAsRead(notification);

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$actionLabel dipilih.')));
  }

  // ==========================================
  // MEMBUKA DETAIL LAPORAN
  // ==========================================

  Future<void> _openReportDetail(
    Map<String, dynamic> notification,
    Map<String, dynamic> metadata,
  ) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      _showMessage('Silakan login terlebih dahulu.');
      return;
    }

    final reportId = metadata['report_id']?.toString();

    if (reportId == null || reportId.isEmpty) {
      _showMessage('ID laporan tidak ditemukan di metadata notifikasi.');
      return;
    }

    try {
      debugPrint('========== DETAIL LAPORAN ==========');
      debugPrint('CURRENT USER ID: ${user.id}');
      debugPrint('REPORT ID: $reportId');

      // Mengambil laporan berdasarkan ID laporan
      // dan ID merchant yang sedang login.

      final report = await supabase
          .from('reports')
          .select()
          .eq('id', reportId)
          .eq('merchant_id', user.id)
          .maybeSingle();

      if (report == null) {
        debugPrint('Laporan tidak ditemukan atau akses ditolak.');

        _showMessage('Laporan tidak ditemukan atau kamu tidak memiliki akses.');

        return;
      }

      debugPrint('REPORT DATA: $report');

      if (!mounted) return;

      // Menggabungkan data laporan dengan metadata notifikasi.

      final detailNotification = {
        ...notification,
        'metadata': {
          ...metadata,
          'report_id': report['id'],
          'report_number': report['report_number'],
          'report_title': report['title'],
          'report_description': report['description'],
          'report_type': report['report_type'],
          'report_status': report['status'],
          'evidence_photos': report['evidence_photos'] ?? [],
          'admin_instructions': report['admin_instructions'] ?? [],
          'created_at': report['created_at'],
        },
      };

      // Tandai notifikasi sebagai sudah dibaca.

      await _markAsRead(notification);

      if (!mounted) return;

      // Membuka halaman detail laporan.

      if (widget.onReviewReport != null) {
        await widget.onReviewReport!(detailNotification);
      } else {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                MerchantReportDetailScreen(notification: detailNotification),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('DETAIL LAPORAN ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      _showMessage('Gagal mengambil data laporan: $e');
    }
  }

  // ==========================================
  // MENAMPILKAN PESAN
  // ==========================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 5)),
    );
  }

  // ==========================================
  // FORMAT WAKTU
  // ==========================================

  String _formatDate(dynamic value) {
    if (value == null) return '';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return '';

    final difference = DateTime.now().difference(date.toLocal());

    if (difference.isNegative || difference.inMinutes < 1) {
      return 'Baru saja';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} jam yang lalu';
    }

    if (difference.inDays == 1) {
      return 'Kemarin';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} hari yang lalu';
    }

    final localDate = date.toLocal();

    String twoDigits(int number) => number.toString().padLeft(2, '0');

    return '${twoDigits(localDate.day)}/'
        '${twoDigits(localDate.month)}/'
        '${localDate.year}';
  }

  // ==========================================
  // ICON KATEGORI
  // ==========================================

  IconData _getIcon(String category) {
    switch (category) {
      case 'Peringatan':
        return Icons.warning_amber_rounded;

      case 'Pesanan':
        return Icons.shopping_bag_outlined;

      case 'Produk':
        return Icons.inventory_2_outlined;

      case 'Pelanggan':
        return Icons.people_alt_outlined;

      case 'Informasi':
        return Icons.info_outline_rounded;

      case 'Sistem':
        return Icons.settings_suggest_outlined;

      default:
        return Icons.notifications_active_outlined;
    }
  }

  // ==========================================
  // WARNA KATEGORI
  // ==========================================

  Color _getColor(String category) {
    switch (category) {
      case 'Peringatan':
        return const Color(0xFFB82020);

      case 'Pesanan':
        return const Color(0xFF2879C7);

      case 'Produk':
        return const Color(0xFF27964B);

      case 'Pelanggan':
        return const Color(0xFF8856B8);

      case 'Informasi':
        return const Color(0xFFB87524);

      case 'Sistem':
        return const Color(0xFF637080);

      default:
        return orange;
    }
  }

  // ==========================================
  // DISPOSE REALTIME
  // ==========================================

  @override
  void dispose() {
    if (notificationChannel != null) {
      unawaited(supabase.removeChannel(notificationChannel!));
    }

    super.dispose();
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
            _buildTabs(),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader() {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      color: const Color(0xFFFAFAFA),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back, color: brown, size: 25),
          ),

          const SizedBox(width: 20),

          const Expanded(
            child: Text(
              'Notifikasi',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
          ),

          if (unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: orange,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$unreadCount belum dibaca',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB KATEGORI
  // ==========================================

  Widget _buildTabs() {
    return Container(
      height: 55,
      color: const Color(0xFFFAFAFA),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: List.generate(tabs.length, (index) {
            final selected = selectedTab == index;

            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedTab = index;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 23),
                padding: const EdgeInsets.only(bottom: 12, top: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? orange : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    fontSize: 13,
                    color: selected ? brown : Colors.black54,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ==========================================
  // KONTEN NOTIFIKASI
  // ==========================================

  Widget _buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: orange));
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 55, color: Colors.grey),

              const SizedBox(height: 12),

              Text(errorMessage!, textAlign: TextAlign.center),

              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: () {
                  _fetchNotifications(showLoading: true);
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final items = filteredNotifications;

    if (items.isEmpty) {
      return RefreshIndicator(
        color: orange,
        onRefresh: () => _fetchNotifications(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 160),

            Icon(
              Icons.notifications_none_rounded,
              size: 75,
              color: Colors.black26,
            ),

            SizedBox(height: 15),

            Center(
              child: Text(
                'Belum ada notifikasi',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            ),

            SizedBox(height: 7),

            Center(
              child: Text(
                'Notifikasi terbaru akan muncul di sini.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: orange,
      onRefresh: () => _fetchNotifications(),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 17, 18, 25),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          return _buildNotificationCard(items[index]);
        },
      ),
    );
  }

  // ==========================================
  // KARTU NOTIFIKASI
  // ==========================================

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final isRead = notification['is_read'] == true;

    final metadata = _getMetadata(notification);
    final category = _getCategory(notification);

    final actionLabel = metadata['action_label']?.toString();

    final color = _getColor(category);

    return InkWell(
      onTap: () => _markAsRead(notification),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8E8E8), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_getIcon(category), color: color, size: 21),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification['title']?.toString() ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF292929),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        notification['message']?.toString() ?? '',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: Color(0xFF858585),
                        ),
                      ),

                      const SizedBox(height: 9),

                      Text(
                        _formatDate(notification['created_at']),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFFAAA39E),
                        ),
                      ),
                    ],
                  ),
                ),

                if (!isRead)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: const BoxDecoration(
                      color: orange,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),

            // TOMBOL AKSI
            if (actionLabel != null && actionLabel.isNotEmpty) ...[
              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  onPressed: () {
                    _handleNotificationAction(notification);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    actionLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
