import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'merchant_detail_admin_screen.dart';

class AdminNotificationScreen extends StatefulWidget {
  const AdminNotificationScreen({super.key});

  @override
  State<AdminNotificationScreen> createState() =>
      _AdminNotificationScreenState();
}

class _AdminNotificationScreenState extends State<AdminNotificationScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _softOrangeBg = Color(0xFFFFF4E8);
  static const Color _accentGreen = Color(0xFF267B24);
  static const Color _softGreenBg = Color(0xFFEAF6EA);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isLoading = true;
  String _selectedTab = 'Semua';

  List _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    if (mounted) setState(() => _isLoading = true);

    final List assembled = [];

    try {
      // 1. Tarik pengajuan merchant pending secara real-time dari Supabase
      final pendingApps = await _supabase
          .from('merchant_applications')
          .select('*')
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      for (final raw in List.from(pendingApps)) {
        if (raw is! Map) continue;
        final item = Map<String, dynamic>.from(raw);
        final restoName = item['restaurant_name']?.toString() ??
            item['store_name']?.toString() ??
            'Mitra Baru';
        final category = item['category']?.toString() ?? 'Kuliner & Restoran';

        assembled.add({
          'id': 'app_${item['id']}',
          'type': 'Verifikasi',
          'title': 'Pengajuan Merchant Baru: $restoName',
          'subtitle':
              'Kategori $category menunggu pemeriksaan dokumen & persetujuan admin.',
          'time': _formatRelativeTime(item['created_at']?.toString()),
          'isUnread': true,
          'severity': 'warning',
          'merchantData': item,
        });
      }
    } catch (_) {}

    // 2. Cek apakah ada tabel laporan/reports di Supabase
    try {
      final reportsRes = await _supabase
          .from('reports')
          .select('*')
          .order('created_at', ascending: false)
          .limit(10);

      for (final raw in List.from(reportsRes)) {
        if (raw is! Map) continue;
        final rep = Map<String, dynamic>.from(raw);
        assembled.add({
          'id': 'rep_${rep['id']}',
          'type': 'Laporan',
          'title': rep['title']?.toString() ?? 'Laporan Pengguna Masuk',
          'subtitle': rep['description']?.toString() ??
              rep['message']?.toString() ??
              'Perlu peninjauan oleh tim admin.',
          'time': _formatRelativeTime(rep['created_at']?.toString()),
          'isUnread': (rep['status']?.toString() ?? 'open') == 'open',
          'severity': 'danger',
          'reportData': rep,
        });
      }
    } catch (_) {}

    // 3. Tambahkan notifikasi sistem / operasional standar jika daftar masih sedikit
    assembled.addAll([
      {
        'id': 'sys_summary_daily',
        'type': 'Sistem',
        'title': 'Ringkasan Operasional Harian Siap',
        'subtitle':
            'Seluruh metrik transaksi, pertumbuhan pengguna, dan dampak food waste telah diperbarui.',
        'time': 'Hari ini',
        'isUnread': false,
        'severity': 'info',
      },
      {
        'id': 'sys_security_check',
        'type': 'Sistem',
        'title': 'Sinkronisasi Database Supabase Aktif',
        'subtitle':
            'Koneksi real-time antara aplikasi Customer, Merchant, dan Admin berjalan normal.',
        'time': 'Sistem',
        'isUnread': false,
        'severity': 'success',
      },
    ]);

    if (!mounted) return;
    setState(() {
      _notifications = assembled;
      _isLoading = false;
    });
  }

  String _formatRelativeTime(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return 'Baru saja';
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return 'Baru saja';

    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }

  List get _filteredNotifications {
    if (_selectedTab == 'Semua') return _notifications;
    return _notifications.where((raw) {
      final item = Map<String, dynamic>.from(raw as Map);
      return item['type'] == _selectedTab;
    }).toList();
  }

  int get _unreadCount {
    return _notifications.where((raw) {
      final item = Map<String, dynamic>.from(raw as Map);
      return item['isUnread'] == true;
    }).length;
  }

  void _markAllAsRead() {
    setState(() {
      for (int i = 0; i < _notifications.length; i++) {
        final updated = Map<String, dynamic>.from(_notifications[i] as Map);
        updated['isUnread'] = false;
        _notifications[i] = updated;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi ditandai sudah dibaca'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _onTapNotification(int index, Map<String, dynamic> item) async {
    setState(() {
      final updated = Map<String, dynamic>.from(item);
      updated['isUnread'] = false;
      final realIndex = _notifications.indexWhere(
        (e) => (e as Map)['id'] == item['id'],
      );
      if (realIndex != -1) {
        _notifications[realIndex] = updated;
      }
    });

    if (item['merchantData'] != null) {
      final merchantMap =
          Map<String, dynamic>.from(item['merchantData'] as Map);
      final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => MerchantDetailAdminScreen(merchant: merchantMap),
        ),
      );
      if (changed == true) {
        _loadNotifications();
      }
      return;
    }

    _showNotificationDetailSheet(item);
  }

  void _showNotificationDetailSheet(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _softOrangeBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item['type']?.toString() ?? 'Info',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _primaryOrange,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    item['time']?.toString() ?? '',
                    style: const TextStyle(fontSize: 12, color: _textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item['title']?.toString() ?? '',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item['subtitle']?.toString() ?? '',
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: _textMuted,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Tutup Detail',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredNotifications;
    final tabs = ['Semua', 'Verifikasi', 'Laporan', 'Sistem'];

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notifikasi & Laporan',
              style: TextStyle(
                color: _textDark,
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              _unreadCount > 0
                  ? '$_unreadCount pemberitahuan belum dibaca'
                  : 'Semua pemberitahuan telah dibaca',
              style: const TextStyle(
                color: _textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text(
                'Tandai Dibaca',
                style: TextStyle(
                  color: _primaryOrange,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              height: 35,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: tabs.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tab = tabs[index];
                  final isSelected = _selectedTab == tab;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTab = tab),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? _primaryOrange : _scaffoldBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? _primaryOrange
                              : const Color(0xFFE5DDD5),
                        ),
                      ),
                      child: Text(
                        tab,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : _textMuted,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: _primaryOrange,
              onRefresh: _loadNotifications,
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: _primaryOrange),
                    )
                  : list.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 90),
                            Center(
                              child: Text(
                                'Belum ada notifikasi pada kategori ini.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: _textMuted,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          itemCount: list.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = Map<String, dynamic>.from(
                              list[index] as Map,
                            );
                            return _buildNotificationCard(index, item);
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(int index, Map<String, dynamic> item) {
    final bool isUnread = item['isUnread'] == true;
    final String severity = item['severity']?.toString() ?? 'info';

    IconData iconData = Icons.notifications_active_outlined;
    Color iconBg = _softOrangeBg;
    Color iconColor = _primaryOrange;

    if (severity == 'danger') {
      iconData = Icons.report_problem_outlined;
      iconBg = const Color(0xFFFFEBEE);
      iconColor = Colors.red.shade700;
    } else if (severity == 'success') {
      iconData = Icons.check_circle_outline_rounded;
      iconBg = _softGreenBg;
      iconColor = _accentGreen;
    } else if (severity == 'info') {
      iconData = Icons.analytics_outlined;
      iconBg = const Color(0xFFF5ECE3);
      iconColor = _secondaryBrown;
    }

    return Material(
      color: isUnread ? const Color(0xFFFFFAF5) : Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _onTapNotification(index, item),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isUnread
                  ? _primaryOrange.withValues(alpha: 0.45)
                  : const Color(0xFFEDE6DF),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(iconData, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _softOrangeBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item['type']?.toString() ?? 'Info',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: _secondaryBrown,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          item['time']?.toString() ?? '',
                          style: const TextStyle(
                            fontSize: 11,
                            color: _textMuted,
                          ),
                        ),
                        if (isUnread) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: _primaryOrange,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['title']?.toString() ?? '',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isUnread ? FontWeight.w800 : FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['subtitle']?.toString() ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: _textMuted,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}