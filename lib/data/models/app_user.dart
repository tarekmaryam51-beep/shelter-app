class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.isAdmin = false,
  });

  /// Reads one row of the `users` table.
  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
        id: map['id'] as int,
        name: map['name'] as String,
        email: map['email'] as String,
        phone: map['phone'] as String,
        isAdmin: map['role'] == 'admin',
      );

  final int id;
  final String name;
  final String email;
  final String phone;
  final bool isAdmin;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
  }

  AppUser copyWith({String? name, String? email, String? phone}) => AppUser(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        isAdmin: isAdmin,
      );
}
