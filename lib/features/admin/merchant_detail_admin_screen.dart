import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MerchantDetailAdminScreen extends StatefulWidget {
  final Map<String, dynamic> merchant;

  const MerchantDetailAdminScreen({
    super.key,
    required this.merchant,
  });

  @override
  State<MerchantDetailAdminScreen> createState() =>
      _MerchantDetailAdminScreenState();
}

class _MerchantDetailAdminScreenState extends State<MerchantDetailAdminScreen> {
  static const Color _primaryOrange = Color(0xFFF58220);
  static const Color _secondaryBrown = Color(0xFF96500E);
  static const Color _softOrangeBg = Color(0xFFFFF4E8);
  static const Color _accentGreen = Color(0xFF267B24);
  static const Color _softGreenBg = Color(0xFFEAF6EA);
  static const Color _scaffoldBg = Color(0xFFFAF8F6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textMuted = Color(0xFF77716C);

  final SupabaseClient _supabase = Supabase.instance.client;
  final TextEditingController _rejectReasonController = TextEditingController();

  late Map<String, dynamic> _data;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _data = Map<String, dynamic>.from(widget.merchant);
  }

  @override
  void dispose() {
    _rejectReasonController.dispose();
    super.dispose();
  }

  String get _currentStatus =>
      (_data['status']?.toString() ?? 'pending').toLowerCase();

  Future<void> _updateMerchantStatus(
    String newStatus, {
    String? rejectionReason,
  }) async {
    final merchantId = _data['id'];
    if (merchantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID Merchant tidak ditemukan.')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final Map<String, dynamic> updatePayload = {
        'status': newStatus,
      };

      if (rejectionReason != null && rejectionReason.trim().isNotEmpty) {
        updatePayload['rejection_reason'] = rejectionReason.trim();
      }

      try {
        await _supabase
            .from('merchant_applications')
            .update(updatePayload)
            .eq('id', merchantId);
      } catch (_) {
        // Fallback jika kolom rejection_reason belum ada di tabel Supabase
        await _supabase
            .from('merchant_applications')
            .update({'status': newStatus})
            .eq('id', merchantId);
      }

      // Sinkronkan role user di tabel users/profiles jika disetujui
      final userId = _data['user_id']?.toString();
      if (newStatus == 'approved' && userId != null && userId.isNotEmpty) {
        try {
          await _supabase
              .from('users')
              .update({'role': 'merchant'})
              .eq('id', userId);
        } catch (_) {}
        try {
          await _supabase
              .from('profiles')
              .update({'role': 'merchant'})
              .eq('id', userId);
        } catch (_) {}
      }

      if (!mounted) return;
      setState(() {
        _data['status'] = newStatus;
        if (rejectionReason != null) {
          _data['rejection_reason'] = rejectionReason.trim();
        }
        _isProcessing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor:
              newStatus == 'approved' ? _accentGreen : _secondaryBrown,
          content: Text(
            newStatus == 'approved'
                ? 'Merchant berhasil disetujui & diaktifkan!'
                : newStatus == 'rejected'
                    ? 'Pengajuan merchant telah ditolak.'
                    : 'Status merchant berhasil diperbarui.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui status: $e')),
      );
    }
  }

  void _showRejectDialog() {
    _rejectReasonController.clear();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Tolak Pengajuan Merchant',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan alasan penolakan agar calon merchant dapat memperbaiki datanya:',
                style: TextStyle(fontSize: 13, color: _textMuted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _rejectReasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Contoh: Foto KTP/izin usaha kurang jelas...',
                  hintStyle: const TextStyle(fontSize: 12.5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _primaryOrange),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Batal',
                style: TextStyle(color: _textMuted),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _updateMerchantStatus(
                  'rejected',
                  rejectionReason: _rejectReasonController.text,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Tolak Pengajuan'),
            ),
          ],
        );
      },
    );
  }

  void _confirmApprove() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Setujui Verifikasi Merchant?',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          content: Text(
            'Merchant "${_data['restaurant_name'] ?? 'Mitra'}" akan diaktifkan dan dapat mulai menjual surprise box di aplikasi.',
            style: const TextStyle(fontSize: 13.5, color: _textMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: _textMuted)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _updateMerchantStatus('approved');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Ya, Setujui'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final restaurantName =
        _data['restaurant_name']?.toString() ?? 'Nama Restoran';
    final ownerName =
        _data['owner_name']?.toString() ?? _data['full_name']?.toString() ?? '-';
    final category = _data['category']?.toString() ?? 'Kuliner & Restoran';
    final phone = _data['phone']?.toString() ?? _data['whatsapp']?.toString() ?? '-';
    final email = _data['email']?.toString() ?? '-';
    final address = _data['address']?.toString() ?? '-';
    final operationalHours = _data['operational_hours']?.toString() ?? '08:00 - 21:00';
    final description =
        _data['description']?.toString() ?? 'Tidak ada deskripsi tambahan.';
    final documentUrl =
        _data['document_url']?.toString() ?? _data['ktp_url']?.toString();
    final logoUrl =
        _data['logo_url']?.toString() ?? _data['image_url']?.toString();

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
          'Detail & Verifikasi Merchant',
          style: TextStyle(
            color: _textDark,
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeaderCard(restaurantName, category, logoUrl),
            const SizedBox(height: 16),
            _buildSectionCard(
              title: 'Informasi Pemilik & Kontak',
              children: [
                _InfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Nama Pemilik / PIC',
                  value: ownerName,
                ),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Nomor Telepon / WA',
                  value: phone,
                ),
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email Terdaftar',
                  value: email,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              title: 'Detail Operasional Toko',
              children: [
                _InfoRow(
                  icon: Icons.category_outlined,
                  label: 'Kategori Usaha',
                  value: category,
                ),
                _InfoRow(
                  icon: Icons.access_time_rounded,
                  label: 'Jam Operasional',
                  value: operationalHours,
                ),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Alamat Lengkap',
                  value: address,
                ),
                _InfoRow(
                  icon: Icons.description_outlined,
                  label: 'Deskripsi Usaha',
                  value: description,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDocumentCard(documentUrl),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  Widget _buildProfileHeaderCard(
    String restaurantName,
    String category,
    String? logoUrl,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE6DF)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: _softOrangeBg,
              borderRadius: BorderRadius.circular(14),
              image: (logoUrl != null && logoUrl.isNotEmpty)
                  ? DecorationImage(
                      image: NetworkImage(logoUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: (logoUrl == null || logoUrl.isEmpty)
                ? const Icon(
                    Icons.storefront_rounded,
                    color: _primaryOrange,
                    size: 30,
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurantName,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: _textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                _buildStatusBadge(_currentStatus),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg = _softOrangeBg;
    Color fg = _primaryOrange;
    String label = 'Menunggu Verifikasi';

    if (status == 'approved' || status == 'active') {
      bg = _softGreenBg;
      fg = _accentGreen;
      label = 'Terverifikasi / Aktif';
    } else if (status == 'rejected') {
      bg = const Color(0xFFFFEBEE);
      fg = Colors.red.shade700;
      label = 'Ditolak';
    } else if (status == 'suspended') {
      bg = const Color(0xFFEEEEEE);
      fg = Colors.grey.shade800;
      label = 'Dinonaktifkan';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: _secondaryBrown,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDocumentCard(String? documentUrl) {
    final hasDoc = documentUrl != null && documentUrl.isNotEmpty;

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
          const Text(
            'Dokumen Legalitas / Verifikasi',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: _secondaryBrown,
            ),
          ),
          const SizedBox(height: 12),
          if (hasDoc)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                documentUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _buildEmptyDocPlaceholder(
                  'Lampiran dokumen tersedia (gagal memuat pratinjau gambar)',
                ),
              ),
            )
          else
            _buildEmptyDocPlaceholder(
              'Calon merchant belum mengunggah lampiran foto dokumen tambahan.',
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyDocPlaceholder(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _scaffoldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5DDD5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.folder_open_rounded, color: _secondaryBrown, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12.5, color: _textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar() {
    if (_isProcessing) {
      return Container(
        height: 76,
        color: Colors.white,
        child: const Center(
          child: CircularProgressIndicator(color: _primaryOrange),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDE6DF))),
      ),
      child: _currentStatus == 'pending'
          ? Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showRejectDialog,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text(
                      'Tolak',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade300),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _confirmApprove,
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                    label: const Text(
                      'Setujui Merchant',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : SizedBox(
              width: double.infinity,
              child: (_currentStatus == 'approved' || _currentStatus == 'active')
                  ? OutlinedButton.icon(
                      onPressed: () => _updateMerchantStatus('suspended'),
                      icon: const Icon(Icons.block_rounded, size: 18),
                      label: const Text(
                        'Nonaktifkan Sementara (Suspend)',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade300),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    )
                  : ElevatedButton.icon(
                      onPressed: () => _updateMerchantStatus('approved'),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text(
                        'Aktifkan Kembali Merchant',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E8),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: const Color(0xFFF58220)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF77716C),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF222222),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}