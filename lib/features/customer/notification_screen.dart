import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color orange = Color(0xFFF47B20);
const Color brown = Color(0xFF96500E);

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  int selectedTab = 0;

  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> notifications = [];

  RealtimeChannel? notificationChannel;

  final List<String> tabs = ['Semua', 'Pesanan', 'Promo', 'Aktivitas'];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  // INISIALISASI NOTIFIKASI
  Future<void> _initializeNotifications() async {
    final user = supabase.auth.currentUser;

    debugPrint('========== NOTIFICATION INIT ==========');
    debugPrint('USER ID: ${user?.id}');
    debugPrint('USER EMAIL: ${user?.email}');

    if (user == null) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Silakan login terlebih dahulu.';
      });
      return;
    }

    // REALTIME NOTIFICATION
    notificationChannel = supabase
        .channel('customer-notifications-${user.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: user.id,
          ),
          callback: (payload) {
            debugPrint('NOTIFIKASI REALTIME DITERIMA');
            debugPrint('DATA: ${payload.newRecord}');

            _fetchNotifications();
          },
        )
        .subscribe((status, error) {
          debugPrint('REALTIME STATUS: $status');

          if (error != null) {
            debugPrint('REALTIME ERROR: $error');
          }
        });

    await _fetchNotifications(showLoading: true);
  }

  // MENGAMBIL DATA NOTIFIKASI
  Future<void> _fetchNotifications({bool showLoading = false}) async {
    final user = supabase.auth.currentUser;

    debugPrint('========== FETCH NOTIFICATION ==========');
    debugPrint('USER LOGIN ID: ${user?.id}');
    debugPrint('USER LOGIN EMAIL: ${user?.email}');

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
      final result = await supabase
          .from('notifications')
          .select()
          .eq('user_id', user.id)
          .eq('actor_role', 'customer')
          .order('created_at', ascending: false);

      debugPrint('JUMLAH NOTIFIKASI: ${result.length}');
      debugPrint('DATA NOTIFIKASI: $result');

      if (!mounted) return;

      setState(() {
        notifications = List<Map<String, dynamic>>.from(result);
        isLoading = false;
        errorMessage = null;
      });
    } catch (e, stackTrace) {
      debugPrint('NOTIFICATION ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Gagal mengambil notifikasi. Silakan coba lagi.';
      });
    }
  }

  // FILTER NOTIFIKASI
  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedTab == 0) {
      return notifications;
    }

    final selectedType = tabs[selectedTab];

    return notifications.where((item) {
      return item['type'] == selectedType;
    }).toList();
  }

  // JUMLAH NOTIFIKASI BELUM DIBACA
  int get unreadCount {
    return notifications.where((item) {
      return item['is_read'] == false;
    }).length;
  }

  // MENANDAI NOTIFIKASI SUDAH DIBACA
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
      debugPrint('MARK AS READ ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memperbarui notifikasi.')),
      );
    }
  }

  // FORMAT TANGGAL
  String _formatDate(dynamic value) {
    if (value == null) return '';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return '';

    final localDate = date.toLocal();

    String twoDigits(int number) => number.toString().padLeft(2, '0');

    return '${twoDigits(localDate.day)}/'
        '${twoDigits(localDate.month)}/'
        '${localDate.year} '
        '${twoDigits(localDate.hour)}:'
        '${twoDigits(localDate.minute)}';
  }

  @override
  void dispose() {
    if (notificationChannel != null) {
      unawaited(supabase.removeChannel(notificationChannel!));
    }

    super.dispose();
  }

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
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // HEADER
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

  // TAB KATEGORI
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

  // KONTEN NOTIFIKASI
  Widget _buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: orange));
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 45, color: Colors.grey),
              const SizedBox(height: 12),
              Text(errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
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
            SizedBox(height: 140),
            Icon(Icons.notifications_none, size: 65, color: Colors.grey),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Belum ada notifikasi',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
            ),
            SizedBox(height: 5),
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
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return _buildNotificationCard(items[index]);
        },
      ),
    );
  }

  // KARTU NOTIFIKASI
  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final isRead = notification['is_read'] == true;
    final type = notification['type']?.toString() ?? '';

    IconData icon;

    switch (type) {
      case 'Pesanan':
        icon = Icons.shopping_bag_outlined;
        break;
      case 'Promo':
        icon = Icons.local_offer_outlined;
        break;
      default:
        icon = Icons.notifications_active_outlined;
    }

    return InkWell(
      onTap: () => _markAsRead(notification),
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : const Color(0xFFFFF5EB),
          border: Border.all(
            color: isRead ? Colors.black12 : orange,
            width: isRead ? 1 : 1.3,
          ),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE5CE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: orange, size: 23),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification['title']?.toString() ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isRead
                                ? FontWeight.w500
                                : FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notification['message']?.toString() ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatDate(notification['created_at']),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FOOTER
  Widget _buildFooter() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 30, top: 12),
      child: Text(
        '© Peekless Meals 2026',
        style: TextStyle(fontSize: 13, color: Colors.grey),
      ),
    );
  }
}
