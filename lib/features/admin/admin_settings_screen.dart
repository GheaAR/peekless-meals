import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_settings_subpages.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _softOrangeBg = Color(0xFFFFF4E8);
  static const Color _accentGreen = Color(0xFF267B24);
  static const Color _softGreenBg = Color(0xFFEAF6EA);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  final SupabaseClient _supabase = Supabase.instance.client;

  final TextEditingController _commissionController =
      TextEditingController(text: '15');

  bool _maintenanceMode = false;
  String _globalStartHours = '08:00 AM';
  String _globalEndHours = '10:00 PM';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSystemSettings();
  }

  @override
  void dispose() {
    _commissionController.dispose();
    super.dispose();
  }

  Future<void> _loadSystemSettings() async {
    try {
      final res = await _supabase
          .from('app_settings')
          .select('*')
          .limit(1)
          .maybeSingle();

      if (res != null && mounted) {
        setState(() {
          _maintenanceMode = res['maintenance_mode'] == true;
          _commissionController.text =
              (res['platform_commission_percent'] ?? 15).toString();
          _globalStartHours =
              res['global_start_hours']?.toString() ?? '08:00 AM';
          _globalEndHours = res['global_end_hours']?.toString() ?? '10:00 PM';
        });
      }
    } catch (_) {}
  }

  Future<void> _saveSystemSettings() async {
    setState(() => _isSaving = true);

    try {
      await _supabase.from('app_settings').upsert({
        'id': 1,
        'maintenance_mode': _maintenanceMode,
        'platform_commission_percent':
            double.tryParse(_commissionController.text.trim()) ?? 15,
        'global_start_hours': _globalStartHours,
        'global_end_hours': _globalEndHours,
      });
    } catch (_) {}

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: _accentGreen,
        content: Text('Konfigurasi sistem berhasil disimpan!'),
      ),
    );
  }

  Future<void> _pickOperationalTime({required bool isStart}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart
          ? const TimeOfDay(hour: 8, minute: 0)
          : const TimeOfDay(hour: 22, minute: 0),
    );
    if (picked == null || !mounted) return;

    final formatted = picked.format(context);
    setState(() {
      if (isStart) {
        _globalStartHours = formatted;
      } else {
        _globalEndHours = formatted;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 18),
              _buildMaintenanceCard(),
              const SizedBox(height: 16),
              _buildQuoteBannerCard(),
              const SizedBox(height: 16),
              _buildPushBroadcastCard(),
              const SizedBox(height: 16),
              _buildBannerPromoCard(),
              const SizedBox(height: 16),
              _buildKategoriMakananCard(),
              const SizedBox(height: 16),
              _buildMainConfigAndLegalCard(),
            ],
          ),
        ),
      ),
    );
  }

  // Header sesuai Mockup 4.38: Logo + Pengaturan Sistem + Avatar 'A'
  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _softOrangeBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _primaryOrange.withValues(alpha: 0.3)),
          ),
          child: const Icon(
            Icons.eco_rounded,
            color: _primaryOrange,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Pengaturan Sistem',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
        ),
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: _primaryOrange,
            shape: BoxShape.circle,
          ),
          child: const Text(
            'A',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }

  // 1. Card Maintenance Mode
  Widget _buildMaintenanceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE6DF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.handyman_rounded,
                  color: _secondaryBrown,
                  size: 22,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Maintenance Mode',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Nonaktifkan akses publik sementara untuk pemeliharaan rutin.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: _textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            activeThumbColor: _primaryOrange,
            value: _maintenanceMode,
            onChanged: (val) {
              setState(() => _maintenanceMode = val);
              _saveSystemSettings();
            },
          ),
        ],
      ),
    );
  }

  // 2. Quote Banner Card (Peter Drucker)
  Widget _buildQuoteBannerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF3E220D), Color(0xFF7A4114)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '"Efficiency is doing things right; effectiveness is doing the right things."',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontStyle: FontStyle.italic,
              height: 1.45,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '— Peter Drucker',
            style: TextStyle(
              color: Color(0xFFE7D3C1),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // 3. Card Push Notification Broadcast
  Widget _buildPushBroadcastCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE6DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: _softOrangeBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              color: _primaryOrange,
              size: 21,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Push Notification Broadcast',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kirim pesan massal ke seluruh pengguna atau merchant aktif.',
            style: TextStyle(
              fontSize: 12.5,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PushNotificationBroadcastScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add_comment_outlined, size: 18),
              label: const Text(
                'Buat Pesan Baru',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _secondaryBrown,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 4. Card Banner/Promo Management
  Widget _buildBannerPromoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE6DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: _softGreenBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.view_carousel_outlined,
              color: _accentGreen,
              size: 21,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Banner/Promo Management',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Atur visual promo di halaman utama aplikasi pengguna.',
            style: TextStyle(
              fontSize: 12.5,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BannerPromoManagementScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _textDark,
                side: const BorderSide(color: Color(0xFFDCD3CA)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text(
                'Kelola Banner',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 5. Card Kategori Makanan
  Widget _buildKategoriMakananCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE6DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: _softOrangeBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              color: _primaryOrange,
              size: 21,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Kategori Makanan',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tambah, hapus, atau ubah tag kategori mystery meals.',
            style: TextStyle(
              fontSize: 12.5,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FoodCategoryManagementScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _textDark,
                side: const BorderSide(color: Color(0xFFDCD3CA)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text(
                'Lihat Daftar',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 6. Card Konfigurasi Utama + Legal & Information
  Widget _buildMainConfigAndLegalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE6DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tune_rounded, color: _secondaryBrown, size: 20),
              SizedBox(width: 8),
              Text(
                'Konfigurasi Utama',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Platform Commission (%)',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _commissionController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            decoration: InputDecoration(
              suffixText: '%',
              suffixStyle: const TextStyle(
                color: _textMuted,
                fontWeight: FontWeight.w700,
              ),
              filled: true,
              fillColor: _scaffoldBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: Color(0xFFE5DDD5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: _primaryOrange, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Biaya layanan yang dikenakan pada setiap transaksi merchant.',
            style: TextStyle(fontSize: 11.5, color: _textMuted),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Global Start Hours',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _pickOperationalTime(isStart: true),
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _scaffoldBg,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: const Color(0xFFE5DDD5)),
                        ),
                        child: Text(
                          _globalStartHours,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: _textDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Global End Hours',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _pickOperationalTime(isStart: false),
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _scaffoldBg,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: const Color(0xFFE5DDD5)),
                        ),
                        child: Text(
                          _globalEndHours,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: _textDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveSystemSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Text(
                _isSaving ? 'Menyimpan...' : 'Simpan Konfigurasi',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Color(0xFFF0E8E0)),
          ),
          const Text(
            'Legal & Information',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 10),
          _LegalNavTile(
            icon: Icons.gavel_rounded,
            title: 'Terms & Conditions Management',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TermsConditionsManagementScreen(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _LegalNavTile(
            icon: Icons.quiz_outlined,
            title: 'FAQ & Help Center Management',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FaqManagementScreen(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _LegalNavTile(
            icon: Icons.verified_user_outlined,
            title: 'Privacy Policy Updates',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const PrivacyPolicyManagementScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalNavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _LegalNavTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFAF8F6),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEDE6DF)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: const Color(0xFF96500E)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF222222),
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Color(0xFF77716C),
              ),
            ],
          ),
        ),
      ),
    );
  }
}