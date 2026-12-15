
import 'package:material_ui/material_ui.dart';

import '../../shared/models/user_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color orange = Color(0xFFF58220);
  static const Color brown = Color(0xFF96500E);

  @override
  Widget build(BuildContext context) {
    // Data dummy sementara
    final user = UserModel.dummy();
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
                        border: Border.all(
                          color: Colors.black,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        backgroundColor: const Color(0xFFF5F5F5),
                        backgroundImage: user.avatarUrl != null
                            ? NetworkImage(user.avatarUrl!)
                            : null,
                        child: user.avatarUrl == null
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
                      user.fullName,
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
                      padding: const EdgeInsets.fromLTRB(
                        24, 22, 24, 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.black,
                          width: 2,
                        ),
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
                            'Rp ${refundBalance.toStringAsFixed(0).replaceAllMapped(
                              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                              (match) => '${match[1]}.',
                            )}',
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
                      onTap: () => _openPlaceholder(
                        context,
                        'Favorite',
                      ),
                    ),

                    // MENU EDIT PROFIL
                    _buildMenuItem(
                      context,
                      icon: Icons.manage_accounts_outlined,
                      title: 'Edit Profil',
                      onTap: () => _openPlaceholder(
                        context,
                        'Edit Profil',
                      ),
                    ),

                    // MENU PUSAT BANTUAN
                    _buildMenuItem(
                      context,
                      icon: Icons.help_outline,
                      title: 'Pusat Bantuan',
                      onTap: () => _openPlaceholder(
                        context,
                        'Pusat Bantuan',
                      ),
                    ),

                    // MENU PENGATURAN
                    _buildMenuItem(
                      context,
                      icon: Icons.tune,
                      title: 'Pengaturan',
                      onTap: () => _openPlaceholder(
                        context,
                        'Pengaturan',
                      ),
                    ),

                    // MENU DAFTAR MERCHANT
                    _buildMenuItem(
                      context,
                      icon: Icons.receipt_long,
                      title: 'Daftar Merchant',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Tampilan Daftar Merchant menunggu mockup.',
                            ),
                          ),
                        );
                      },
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

  // WIDGET MENU PROFIL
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
        border: Border.all(
          color: Colors.black,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(13),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.black,
                size: 23,
              ),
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
              const Icon(
                Icons.chevron_right,
                color: Colors.black,
                size: 25,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // NAVIGASI HALAMAN SEMENTARA
  void _openPlaceholder(BuildContext context, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePlaceholderScreen(title: title),
      ),
    );
  }
}

// HALAMAN SEMENTARA UNTUK MENU PROFIL
class ProfilePlaceholderScreen extends StatelessWidget {
  final String title;

  const ProfilePlaceholderScreen({
    super.key,
    required this.title,
  });

  static const Color brown = Color(0xFF96500E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: brown,
        elevation: 0,
        title: Text(title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.construction_outlined,
              size: 65,
              color: Color(0xFFF58220),
            ),
            const SizedBox(height: 16),
            Text(
              'Halaman $title',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Fitur ini sedang dalam tahap pengembangan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}