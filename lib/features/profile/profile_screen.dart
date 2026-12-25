import 'package:flutter/material.dart';

import '../customer/edit_profile_screen.dart';
import '../customer/favorite_screen.dart';
import '../customer/help_center_screen.dart';
import '../customer/settings_screen.dart';
import '../customer/merchant_register_screen.dart';
import '../customer/merchant_verification_screen.dart';
import '../merchant/merchant_dashboard_screen.dart';
import '../../shared/models/user_model.dart';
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

  late final UserModel _user;
  late String _fullName;
  String _email = 'budi.lambo@email.com';
  String _phone = '081234567890';
  bool _isCheckingMerchant = false;
  Map<String, dynamic>? _latestMerchantApp;

  @override
  void initState() {
    super.initState();
    _user = UserModel.dummy();
    _fullName = _user.fullName;
    _refreshMerchantStatus(silent: true);
  }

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
    if (_isCheckingMerchant) return 'Memeriksa Status Merchant...';
    final status = (_latestMerchantApp?['status']?.toString() ?? '')
        .toLowerCase();
    if (status == 'approved') return 'Dashboard Merchant';
    if (status == 'verifying') return 'Status Verifikasi Merchant';
    return 'Daftar Merchant';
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
              child: SingleChildScrollView(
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
                        backgroundImage: _user.avatarUrl != null
                            ? NetworkImage(_user.avatarUrl!)
                            : null,
                        child: _user.avatarUrl == null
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
                          BoxShadow(color: Colors.black, offset: Offset(0, 5)),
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
                                ScaffoldMessenger.of(context).showSnackBar(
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
                      onTap: () async {
                        final updatedData = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProfileScreen(
                              initialName: _fullName,
                              initialEmail: _email,
                              initialPhone: _phone,
                            ),
                          ),
                        );

                        if (updatedData is Map<String, String> && mounted) {
                          setState(() {
                            if (updatedData['name']?.isNotEmpty ?? false) {
                              _fullName = updatedData['name']!;
                            }
                            if (updatedData['email']?.isNotEmpty ?? false) {
                              _email = updatedData['email']!;
                            }
                            if (updatedData['phone']?.isNotEmpty ?? false) {
                              _phone = updatedData['phone']!;
                            }
                          });
                        }
                      },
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
                            builder: (context) => const HelpCenterScreen(),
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

                    // MENU DAFTAR / STATUS / DASHBOARD MERCHANT
                    _buildMenuItem(
                      context,
                      icon: Icons.receipt_long,
                      title: _merchantMenuTitle,
                      onTap: _handleMerchantMenuTap,
                    ),

                    const SizedBox(height: 24),

                    // TOMBOL KELUAR
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Fitur keluar akan diintegrasikan setelah Supabase Auth aktif.',
                            ),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.logout,
                            color: Color(0xFFB3261E),
                            size: 22,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'KELUAR',
                            style: TextStyle(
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
