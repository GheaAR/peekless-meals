import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../onboarding/landing_screen.dart';
import 'admin_notification_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  const AdminDashboardScreen({
    super.key,
    this.onNavigateToTab,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // Palet warna sesuai Peekless Meals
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
  String _selectedGrowthRange = '7 Hari';

  int _pendingMerchantCount = 0;
  int _activeMerchantCount = 0;
  int _totalCustomerCount = 0;
  int _totalOrdersCount = 0;
  double _totalRevenue = 0;

  List _topMerchants = [];

  final List<double> _customerGrowth7Days = [12, 18, 25, 34, 42, 55, 68];
  final List<double> _merchantGrowth7Days = [2, 3, 4, 5, 6, 8, 10];

  final List<double> _customerGrowth30Days = [20, 45, 78, 110, 145, 190, 240];
  final List<double> _merchantGrowth30Days = [3, 5, 8, 11, 14, 18, 22];

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    if (mounted) setState(() => _isLoading = true);

    try {
      final appsResponse = await _supabase
          .from('merchant_applications')
          .select('*')
          .order('created_at', ascending: false);

      final List appsList = List.from(appsResponse);

      int pending = 0;
      int active = 0;
      final List activeMerchants = [];

      for (final rawItem in appsList) {
        if (rawItem is! Map) continue;
        final item = Map<String, dynamic>.from(rawItem);
        final status = (item['status']?.toString() ?? '').toLowerCase();
        if (status == 'pending') {
          pending++;
        } else if (status == 'approved' || status == 'active') {
          active++;
          activeMerchants.add({
            'name': item['restaurant_name']?.toString() ??
                item['store_name']?.toString() ??
                'Merchant Mitra',
            'category': item['category']?.toString() ?? 'Kuliner Surplus',
            'boxesSaved': 0,
            'revenue': 'Aktif',
            'rating': 5.0,
          });
        }
      }

      int customerCount = 0;
      try {
        final profilesRes = await _supabase.from('profiles').select('id');
        customerCount = (profilesRes as List).length;
      } catch (_) {
        try {
          final usersRes = await _supabase.from('users').select('id');
          customerCount = (usersRes as List).length;
        } catch (_) {
          customerCount = 0;
        }
      }

      int ordersCount = 0;
      double revenueSum = 0;
      try {
        final ordersRes =
            await _supabase.from('orders').select('total_price, status');
        final ordersList = List.from(ordersRes);
        ordersCount = ordersList.length;
        for (final rawOrder in ordersList) {
          if (rawOrder is! Map) continue;
          final price = (rawOrder['total_price'] as num?)?.toDouble() ?? 0;
          revenueSum += price;
        }
      } catch (_) {
        ordersCount = 0;
        revenueSum = 0;
      }

      if (!mounted) return;
      setState(() {
        _pendingMerchantCount = pending;
        _activeMerchantCount = active;
        _totalCustomerCount = customerCount;
        _totalOrdersCount = ordersCount;
        _totalRevenue = revenueSum;
        _topMerchants = activeMerchants.take(3).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmAndLogout() async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Keluar dari Akun Admin?',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          content: const Text(
            'Anda akan keluar dari sesi Admin Peekless Meals dan kembali ke halaman awal.',
            style: TextStyle(fontSize: 13.5, color: _textMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: _textMuted),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    try {
      await _supabase.auth.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LandingScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal keluar: $e')),
      );
    }
  }

  String _formatCompactRupiah(double amount) {
    if (amount >= 1000000) {
      return 'Rp ${(amount / 1000000).toStringAsFixed(1)} Jt';
    } else if (amount >= 1000) {
      return 'Rp ${(amount / 1000).toStringAsFixed(0)} Rb';
    }
    return 'Rp ${amount.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final customerSeries = _selectedGrowthRange == '7 Hari'
        ? _customerGrowth7Days
        : _customerGrowth30Days;
    final merchantSeries = _selectedGrowthRange == '7 Hari'
        ? _merchantGrowth7Days
        : _merchantGrowth30Days;

    return Scaffold(
      backgroundColor: _scaffoldBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: _primaryOrange,
          onRefresh: _fetchDashboardData,
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: _primaryOrange),
                )
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 18),
                      if (_pendingMerchantCount > 0) ...[
                        _buildPendingAlertBanner(),
                        const SizedBox(height: 18),
                      ],
                      _buildMetricGrid(),
                      const SizedBox(height: 20),
                      _buildUserGrowthCard(customerSeries, merchantSeries),
                      const SizedBox(height: 20),
                      _buildFoodWasteReductionCard(),
                      const SizedBox(height: 20),
                      _buildTopMerchantsSection(),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _primaryOrange,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.admin_panel_settings_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Admin Peekless Meals',
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 2),
              Text(
                'Ringkasan Operasional & Ekosistem',
                style: TextStyle(
                  fontSize: 12,
                  color: _textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // IKON NOTIFIKASI
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminNotificationScreen(),
                    ),
                  );
                  _fetchDashboardData();
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5DDD5)),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: _secondaryBrown,
                    size: 21,
                  ),
                ),
              ),
            ),
            if (_pendingMerchantCount > 0)
              Positioned(
                right: -3,
                top: -3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: _primaryOrange,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    '$_pendingMerchantCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
        // IKON LOGOUT DI SEBELAH NOTIFIKASI
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _confirmAndLogout,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5DDD5)),
              ),
              child: Icon(
                Icons.logout_rounded,
                color: Colors.red.shade700,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPendingAlertBanner() {
    return InkWell(
      onTap: () => widget.onNavigateToTab?.call(1),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _softOrangeBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _primaryOrange.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _primaryOrange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.verified_user_outlined,
                color: _primaryOrange,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_pendingMerchantCount Merchant Menunggu Verifikasi',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Periksa kelengkapan dokumen & data toko sekarang',
                    style: TextStyle(
                      fontSize: 12,
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: _secondaryBrown,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricGrid() {
    final double savedKg = _totalOrdersCount * 0.5;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.38,
      children: [
        _MetricCard(
          title: 'Total Transaksi',
          value: _formatCompactRupiah(_totalRevenue),
          badgeText: '$_totalOrdersCount Order',
          badgeBgColor: _softOrangeBg,
          badgeTextColor: _secondaryBrown,
          icon: Icons.payments_outlined,
          iconBgColor: _softOrangeBg,
          iconColor: _primaryOrange,
          onTap: () => widget.onNavigateToTab?.call(2),
        ),
        _MetricCard(
          title: 'Merchant Aktif',
          value: '$_activeMerchantCount Mitra',
          badgeText: '$_pendingMerchantCount Pending',
          badgeBgColor: _softOrangeBg,
          badgeTextColor: _primaryOrange,
          icon: Icons.store_mall_directory_outlined,
          iconBgColor: const Color(0xFFF5ECE3),
          iconColor: _secondaryBrown,
          onTap: () => widget.onNavigateToTab?.call(1),
        ),
        _MetricCard(
          title: 'Customer Terdaftar',
          value: '$_totalCustomerCount',
          badgeText: 'Aktif',
          badgeBgColor: _softGreenBg,
          badgeTextColor: _accentGreen,
          icon: Icons.people_alt_outlined,
          iconBgColor: _softOrangeBg,
          iconColor: _primaryOrange,
        ),
        _MetricCard(
          title: 'Food Waste Diselamatkan',
          value: '${savedKg.toStringAsFixed(1)} Kg',
          badgeText: '$_totalOrdersCount Box',
          badgeBgColor: _softGreenBg,
          badgeTextColor: _accentGreen,
          icon: Icons.recycling_rounded,
          iconBgColor: _softGreenBg,
          iconColor: _accentGreen,
        ),
      ],
    );
  }

  Widget _buildUserGrowthCard(
    List<double> customerSeries,
    List<double> merchantSeries,
  ) {
    return Container(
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User Growth Analytics',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pertumbuhan Customer & Merchant',
                      style: TextStyle(
                        fontSize: 12,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: _scaffoldBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: ['7 Hari', '30 Hari'].map((range) {
                    final selected = _selectedGrowthRange == range;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedGrowthRange = range),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? _primaryOrange : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          range,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : _textMuted,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _LegendDot(
                color: _primaryOrange,
                label: 'Customer ($_totalCustomerCount)',
              ),
              const SizedBox(width: 16),
              _LegendDot(
                color: _secondaryBrown,
                label: 'Merchant ($_activeMerchantCount)',
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 135,
            width: double.infinity,
            child: CustomPaint(
              painter: _GrowthChartPainter(
                primarySeries: customerSeries,
                secondarySeries: merchantSeries,
                primaryColor: _primaryOrange,
                secondaryColor: _secondaryBrown,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sen', style: TextStyle(fontSize: 11, color: _textMuted)),
              Text('Sel', style: TextStyle(fontSize: 11, color: _textMuted)),
              Text('Rab', style: TextStyle(fontSize: 11, color: _textMuted)),
              Text('Kam', style: TextStyle(fontSize: 11, color: _textMuted)),
              Text('Jum', style: TextStyle(fontSize: 11, color: _textMuted)),
              Text('Sab', style: TextStyle(fontSize: 11, color: _textMuted)),
              Text('Min', style: TextStyle(fontSize: 11, color: _textMuted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFoodWasteReductionCard() {
    final double savedKg = _totalOrdersCount * 0.5;
    final double co2Prevented = _totalOrdersCount * 1.25;
    final double progress = (_totalOrdersCount / 100).clamp(0.05, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primaryOrange, _secondaryBrown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.compost_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Statistik Food Waste Reduction',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${savedKg.toStringAsFixed(1)} Kg',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.24),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ImpactStatItem(
                  label: 'Porsi Terselamatkan',
                  value: '$_totalOrdersCount Box',
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: Colors.white.withValues(alpha: 0.26),
              ),
              Expanded(
                child: _ImpactStatItem(
                  label: 'Emisi CO2 Dicegah',
                  value: '${co2Prevented.toStringAsFixed(1)} Kg',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopMerchantsSection() {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Merchant Aktif Teratas',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              TextButton(
                onPressed: () => widget.onNavigateToTab?.call(1),
                style: TextButton.styleFrom(
                  foregroundColor: _primaryOrange,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(50, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_topMerchants.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'Belum ada merchant berstatus aktif di database.',
                  style: TextStyle(fontSize: 12.5, color: _textMuted),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _topMerchants.length,
              separatorBuilder: (_, _) => const Divider(
                height: 20,
                color: Color(0xFFF3ECE6),
              ),
              itemBuilder: (context, index) {
                final merchant = _topMerchants[index];
                return Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _softOrangeBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '#${index + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: index == 0 ? _primaryOrange : _secondaryBrown,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            merchant['name'].toString(),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            merchant['category'].toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _softGreenBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        merchant['revenue'].toString(),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _accentGreen,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String badgeText;
  final Color badgeBgColor;
  final Color badgeTextColor;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.badgeText,
    required this.badgeBgColor,
    required this.badgeTextColor,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEDE6DF)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: iconColor, size: 18),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: badgeTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF77716C),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF77716C),
          ),
        ),
      ],
    );
  }
}

class _ImpactStatItem extends StatelessWidget {
  final String label;
  final String value;

  const _ImpactStatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

class _GrowthChartPainter extends CustomPainter {
  final List<double> primarySeries;
  final List<double> secondarySeries;
  final Color primaryColor;
  final Color secondaryColor;

  _GrowthChartPainter({
    required this.primarySeries,
    required this.secondarySeries,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFF3ECE6)
      ..strokeWidth = 1;

    for (int i = 0; i <= 3; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    _drawSeries(canvas, size, primarySeries, primaryColor, fillArea: true);
    _drawSeries(
      canvas,
      size,
      secondarySeries,
      secondaryColor,
      fillArea: false,
      scaleFactor: 6.5,
    );
  }

  void _drawSeries(
    Canvas canvas,
    Size size,
    List<double> data,
    Color color, {
    required bool fillArea,
    double scaleFactor = 1.0,
  }) {
    if (data.length < 2) return;

    const double maxVal = 260.0;
    final double stepX = size.width / (data.length - 1);

    final path = Path();
    final points = <Offset>[];

    for (int i = 0; i < data.length; i++) {
      final normalized = ((data[i] * scaleFactor) / maxVal).clamp(0.0, 1.0);
      final x = i * stepX;
      final y = size.height - (normalized * (size.height - 14)) - 7;
      points.add(Offset(x, y));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    if (fillArea) {
      final fillPath = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(fillPath, fillPaint);
    }

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final dotFill = Paint()..color = color;
    final dotBorder = Paint()..color = Colors.white;

    for (final pt in points) {
      canvas.drawCircle(pt, 4, dotBorder);
      canvas.drawCircle(pt, 2.7, dotFill);
    }
  }

  @override
  bool shouldRepaint(covariant _GrowthChartPainter oldDelegate) {
    return oldDelegate.primarySeries != primarySeries ||
        oldDelegate.secondarySeries != secondarySeries;
  }
}