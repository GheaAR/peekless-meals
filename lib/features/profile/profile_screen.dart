import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../onboarding/landing_screen.dart';
import '../customer/edit_profile_screen.dart';
import '../customer/favorite_screen.dart';
import '../customer/help_center_screen.dart';
import '../customer/settings_screen.dart';
import '../customer/merchant_register_screen.dart';
import '../customer/merchant_verification_screen.dart';
import '../merchant/merchant_dashboard_screen.dart';
import '../../shared/services/supabase_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color orange = Color(0xFFF58220);
  static const Color brown = Color(0xFF96500E);

  final SupabaseService _supabaseService = SupabaseService();

  String _fullName = '';
  String _email = '';
  String? _avatarUrl;

  bool _isLoadingProfile = true;
  bool _isCheckingMerchant = false;
  bool _isLoggingOut = false;

  Map<String, dynamic>? _latestMerchantApp;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _refreshMerchantStatus(silent: true);
  }

  // MENGAMBIL PROFIL PENGGUNA YANG SEDANG LOGIN
  Future<void> _loadProfile() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Pengguna belum login.');
      }

      final profile = await supabase
          .from('profiles')
          .select('full_name, email, avatar_url')
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        _fullName =
            profile?['full_name'] ??
            user.userMetadata?['full_name'] ??
            user.userMetadata?['name'] ??
            'Pengguna';

        _email = profile?['email'] ?? user.email ?? '';

        _avatarUrl = profile?['avatar_url'];
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengambil profil: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoadingProfile = false);
      }
    }
  }

  // MEMERIKSA STATUS MERCHANT
  Future<void> _refreshMerchantStatus({bool silent = false}) async {
    try {
      final latest = await _supabaseService.fetchLatestMerchantApplication();

      if (!mounted) return;

      setState(() {
        _latestMerchantApp = latest is Map
            ? Map<String, dynamic>.from(latest)
            : null;
      });
    } catch (e) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memeriksa status merchant: $e')),
        );
      }
    }
  }

  // MEMBUKA DASHBOARD MERCHANT
  void _openDashboard(Map<String, dynamic> data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MerchantDashboardScreen(
          merchantCode: data['merchant_code']?.toString() ?? '-',
          restaurantName: data['restaurant_name']?.toString() ?? 'Restoran',
        ),
      ),
    );
  }

  // MENU MERCHANT
  Future<void> _handleMerchantMenuTap() async {
    if (_isCheckingMerchant) return;

    setState(() => _isCheckingMerchant = true);

    try {
      final latest = await _supabaseService.fetchLatestMerchantApplication();

      if (!mounted) return;

      if (latest is Map) {
        final data = Map<String, dynamic>.from(latest);

        setState(() => _latestMerchantApp = data);

        final status = (data['status']?.toString() ?? 'verifying')
            .toLowerCase();

        if (status == 'approved') {
          _openDashboard(data);
          return;
        }

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MerchantVerificationScreen(
              merchantCode: data['merchant_code']?.toString() ?? '-',
              restaurantName: data['restaurant_name']?.toString() ?? 'Restoran',
              status: status,
              onOpenDashboard: () {
                Navigator.pop(context);
                _openDashboard(data);
              },
            ),
          ),
        );
      } else {
        setState(() => _latestMerchantApp = null);

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const MerchantRegisterScreen(),
          ),
        );
      }

      await _refreshMerchantStatus(silent: true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak bisa memuat data merchant dari Supabase: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCheckingMerchant = false);
      }
    }
  }

  String get _merchantMenuTitle {
    if (_isCheckingMerchant) {
      return 'Memeriksa Status Merchant...';
    }

    final status = (_latestMerchantApp?['status']?.toString() ?? '')
        .toLowerCase();

    if (status == 'approved') return 'Dashboard Merchant';
    if (status == 'verifying') return 'Status Verifikasi Merchant';

    return 'Daftar Merchant';
  }

  // MEMBUKA EDIT PROFIL
  Future<void> _openEditProfile() async {
    final updatedData = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
    );

    if (!mounted || updatedData == null) return;

    setState(() {
      _fullName = updatedData['name'] ?? _fullName;
      _email = updatedData['email'] ?? _email;
    });

    // Memuat ulang data terbaru dari Supabase.
    await _loadProfile();
  }

  // LOGOUT
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun Peekless Meals?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E),
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoggingOut = true);

    try {
      await Supabase.instance.client.auth.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LandingScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal keluar: $e')));

      setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const double refundBalance = 50000;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              width: double.infinity,
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 43,
                    height: 43,
                    fit: BoxFit.contain,
                  ),
                  const Expanded(
                    child: Text(
                      'Profil',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),
                  ),
                  const SizedBox(width: 43),
                ],
              ),
            ),

            // PROFILE CONTENT
            Expanded(
              child: _isLoadingProfile
                  ? const Center(
                      child: CircularProgressIndicator(color: orange),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),

                          // FOTO PROFIL
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: CircleAvatar(
                              backgroundColor: const Color(0xFFF5F5F5),
                              backgroundImage:
                                  _avatarUrl != null && _avatarUrl!.isNotEmpty
                                  ? NetworkImage(_avatarUrl!)
                                  : null,
                              child: _avatarUrl == null || _avatarUrl!.isEmpty
                                  ? const Icon(
                                      Icons.person,
                                      size: 65,
                                      color: Color(0xFF777777),
                                    )
                                  : null,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // NAMA PENGGUNA
                          Text(
                            _fullName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF222222),
                            ),
                          ),

                          const SizedBox(height: 5),

                          // EMAIL PENGGUNA
                          Text(
                            _email,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF777777),
                            ),
                          ),

                          const SizedBox(height: 34),

                          // REFUND BALANCE CARD
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.black, width: 2),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                const Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'REFUND BALANCE',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF555555),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Rp ${refundBalance.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]}.')}',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF222222),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  height: 65,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Fitur tarik saldo akan segera dibuat.',
                                              ),
                                            ),
                                          );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: orange,
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      side: const BorderSide(
                                        color: Colors.black,
                                        width: 2,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(13),
                                      ),
                                    ),
                                    child: const Text(
                                      'TARIK SALDO',
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // MENU FAVORITE
                          _buildMenuItem(
                            context,
                            icon: Icons.favorite_border,
                            title: 'Favorite',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const FavoriteScreen(),
                                ),
                              );
                            },
                          ),

                          // MENU EDIT PROFIL
                          _buildMenuItem(
                            context,
                            icon: Icons.manage_accounts_outlined,
                            title: 'Edit Profil',
                            onTap: _openEditProfile,
                          ),

                          // MENU PUSAT BANTUAN
                          _buildMenuItem(
                            context,
                            icon: Icons.help_outline,
                            title: 'Pusat Bantuan',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const HelpCenterScreen(),
                                ),
                              );
                            },
                          ),

                          // MENU PENGATURAN
                          _buildMenuItem(
                            context,
                            icon: Icons.tune,
                            title: 'Pengaturan',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingsScreen(),
                                ),
                              );
                            },
                          ),

                          // MENU MERCHANT
                          _buildMenuItem(
                            context,
                            icon: Icons.receipt_long,
                            title: _merchantMenuTitle,
                            onTap: _handleMerchantMenuTap,
                          ),

                          const SizedBox(height: 24),

                          // TOMBOL KELUAR
                          GestureDetector(
                            onTap: _isLoggingOut ? null : _logout,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.logout,
                                  color: Color(0xFFB3261E),
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isLoggingOut ? 'SEDANG KELUAR...' : 'KELUAR',
                                  style: const TextStyle(
                                    color: Color(0xFFB3261E),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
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

  // MENU ITEM
  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      height: 62,
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2),
        borderRadius: BorderRadius.circular(13),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            children: [
              Icon(icon, color: Colors.black, size: 23),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF333333),
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black, size: 25),
            ],
          ),
        ),
      ),
    );
  }
}
