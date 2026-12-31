import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../onboarding/landing_screen.dart';

const Color settingsOrange = Color(0xFFF47B20);
const Color settingsBrown = Color(0xFFB8753F);
const Color settingsRed = Color(0xFFD32F2F);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'Indonesia';
  bool _notifEnabled = true;
  bool _locationSharingEnabled = true;

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _openChangePasswordDialog() {
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Colors.black, width: 2),
        ),
        title: const Text(
          'Ganti Kata Sandi',
          style: TextStyle(fontWeight: FontWeight.bold, color: settingsBrown),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Kata Sandi Baru (Min. 6 karakter)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Konfirmasi Kata Sandi',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newPass = passCtrl.text.trim();
              if (newPass.length < 6) {
                _showSnack('Kata sandi minimal 6 karakter.');
                return;
              }
              if (newPass != confirmCtrl.text.trim()) {
                _showSnack('Konfirmasi kata sandi tidak cocok.');
                return;
              }
              try {
                await Supabase.instance.client.auth.updateUser(
                  UserAttributes(password: newPass),
                );
                if (!mounted) return;
                Navigator.pop(context);
                _showSnack('Kata sandi berhasil diperbarui!');
              } catch (e) {
                if (!mounted) return;
                _showSnack('Gagal memperbarui kata sandi: $e');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: settingsOrange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _chooseLanguage() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Colors.black, width: 2),
        ),
        title: const Text(
          'Pilih Bahasa',
          style: TextStyle(fontWeight: FontWeight.bold, color: settingsBrown),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Indonesia'),
              trailing: _selectedLanguage == 'Indonesia'
                  ? const Icon(Icons.check, color: settingsOrange)
                  : null,
              onTap: () {
                setState(() => _selectedLanguage = 'Indonesia');
                Navigator.pop(context);
                _showSnack('Bahasa diubah ke Indonesia');
              },
            ),
            ListTile(
              title: const Text('English'),
              trailing: _selectedLanguage == 'English'
                  ? const Icon(Icons.check, color: settingsOrange)
                  : null,
              onTap: () {
                setState(() => _selectedLanguage = 'English');
                Navigator.pop(context);
                _showSnack('Language changed to English');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Colors.black, width: 2),
        ),
        title: const Text(
          'Tentang Peekless Meals',
          style: TextStyle(fontWeight: FontWeight.bold, color: settingsBrown),
        ),
        content: const Text(
          'Peekless Meals v1.4.2\n\nPlatform penyelamatan makanan surplus berbasis Mystery Box Dining untuk menghubungkan konsumen dengan restoran dan bakery berkualitas di sekitar Anda.',
          style: TextStyle(height: 1.45),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: settingsOrange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Colors.black, width: 2),
        ),
        title: const Text(
          'Keluar Akun',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun Peekless Meals?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF666666)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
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
                _showSnack('Gagal keluar: $e');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: settingsRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.black, width: 2.5),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: settingsBrown),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Pengaturan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: settingsBrown,
                    ),
                  ),
                ],
              ),
            ),

            // DAFTAR MENU PENGATURAN
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('AKUN & KEAMANAN'),
                    _buildSettingTile(
                      icon: Icons.lock_outline,
                      title: 'Keamanan Akun',
                      subtitle: 'Ubah kata sandi akun',
                      onTap: _openChangePasswordDialog,
                    ),
                    _buildSettingTile(
                      icon: Icons.language,
                      title: 'Bahasa',
                      subtitle: _selectedLanguage,
                      onTap: _chooseLanguage,
                    ),
                    const SizedBox(height: 12),

                    _buildSectionTitle('PREFERENSI'),
                    _buildSettingTile(
                      icon: Icons.notifications_none,
                      title: 'Notifikasi',
                      subtitle: _notifEnabled ? 'Aktif' : 'Nonaktif',
                      trailing: Switch(
                        activeThumbColor: settingsOrange,
                        value: _notifEnabled,
                        onChanged: (v) {
                          setState(() => _notifEnabled = v);
                          _showSnack(
                            v
                                ? 'Notifikasi promo & pesanan diaktifkan.'
                                : 'Notifikasi dimatikan.',
                          );
                        },
                      ),
                      onTap: () {
                        setState(() => _notifEnabled = !_notifEnabled);
                      },
                    ),
                    _buildSettingTile(
                      icon: Icons.visibility_outlined,
                      title: 'Privasi Lokasi',
                      subtitle: _locationSharingEnabled
                          ? 'Izinkan pencarian restoran terdekat'
                          : 'Lokasi dinonaktifkan',
                      trailing: Switch(
                        activeThumbColor: settingsOrange,
                        value: _locationSharingEnabled,
                        onChanged: (v) {
                          setState(() => _locationSharingEnabled = v);
                          _showSnack(
                            v
                                ? 'Akses lokasi sekitar diaktifkan.'
                                : 'Akses lokasi sekitar dimatikan.',
                          );
                        },
                      ),
                      onTap: () {
                        setState(
                          () => _locationSharingEnabled =
                              !_locationSharingEnabled,
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    _buildSectionTitle('INFORMASI'),
                    _buildSettingTile(
                      icon: Icons.info_outline,
                      title: 'Tentang Aplikasi',
                      subtitle: 'Versi 1.4.2',
                      onTap: _showAboutDialog,
                    ),
                    const SizedBox(height: 22),

                    // TOMBOL KELUAR AKUN
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton(
                        onPressed: _confirmLogout,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: settingsRed,
                          side: const BorderSide(
                            color: settingsRed,
                            width: 1.8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout, color: settingsRed, size: 22),
                            SizedBox(width: 10),
                            Text(
                              'Keluar Akun',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: settingsRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Center(
                      child: Text(
                        '© 2026 Peekless Meals',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF777777),
                        ),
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: Color(0xFF666666),
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: settingsOrange, size: 24),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF666666),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                trailing ??
                    const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF444444),
                      size: 24,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}