class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    this.phone = '',
    this.isAdmin = false,
  });

  final String name;
  final String email;
  final String phone;
  final bool isAdmin;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
  }

  AppUser copyWith({String? name, String? email, String? phone}) => AppUser(
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        isAdmin: isAdmin,
      );
}
