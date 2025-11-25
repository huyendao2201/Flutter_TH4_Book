class User {
  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String role;
  final DateTime registeredAt;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.registeredAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isLibrarian => role == 'librarian';
  bool get isUser => role == 'user';

  // Convert User to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'role': role,
      'registered_at': registeredAt.toIso8601String(),
    };
  }

  // Create User from Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      email: map['email'] as String,
      fullName: map['full_name'] as String,
      phone: map['phone'] as String,
      role: map['role'] as String,
      registeredAt: DateTime.parse(map['registered_at'] as String),
    );
  }

  // Create a copy with modifications
  User copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    String? role,
    DateTime? registeredAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }
}
