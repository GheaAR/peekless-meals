class UserModel {
  final String? id;
  final String fullName;
  final String? email;
  final String? phone;
  final String? role;
  final String? avatarUrl;
  final DateTime? createdAt;

  const UserModel({
    this.id,
    required this.fullName,
    this.email,
    this.phone,
    this.role,
    this.avatarUrl,
    this.createdAt,
  });

  // Mengubah data dari Supabase menjadi UserModel
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString(),
      fullName: json['full_name'] ?? '',
      email: json['email'],
      phone: json['phone'],
      role: json['role'],
      avatarUrl: json['avatar_url'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  // Mengubah UserModel menjadi format Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'avatar_url': avatarUrl,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  // Data dummy untuk pengembangan UI
  factory UserModel.dummy() {
    return UserModel(
      id: 'dummy-user-001',
      fullName: 'Budi Lamborghini',
      email: 'budi@example.com',
      phone: '081234567890',
      role: 'customer',
      avatarUrl: null,
      createdAt: DateTime.now(),
    );
  }
}