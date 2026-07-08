/// Model data untuk menampung profil informasi pengguna aplikasi (Customer atau Admin).
class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String avatarUrl;
  final String roleName; // Menyimpan nama role seperti 'customer' atau 'admin'
  final String createdAt;
  final String updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.avatarUrl,
    required this.roleName,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Membuat instance [UserModel] dari data JSON.
  /// Menangani ekstraksi nama role baik dari object Map maupun tipe String langsung.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    String rName = 'customer';
    final roleData = json['role'];
    if (roleData is Map<String, dynamic>) {
      rName = roleData['name'] ?? 'customer';
    } else if (roleData is String) {
      rName = roleData;
    }

    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      phone: json['phone'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      roleName: rName,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  /// Mengonversi instance [UserModel] menjadi format Map JSON untuk payload API atau local storage.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'avatar_url': avatarUrl,
      'role': roleName,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
