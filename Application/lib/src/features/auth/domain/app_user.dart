enum UserRole { user, admin }

extension UserRoleExtension on UserRole {
  String get displayName {
    return switch (this) {
      UserRole.user => 'User',
      UserRole.admin => 'Admin',
    };
  }

  String get value {
    return name;
  }

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => UserRole.user,
    );
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.role = UserRole.user,
    this.photoUrl,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? photoUrl;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.value,
      'photoUrl': photoUrl,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      role: UserRoleExtension.fromString(json['role'] as String? ?? 'user'),
      photoUrl: json['photoUrl'] as String?,
    );
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? photoUrl,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  @override
  String toString() =>
      'AppUser(id: $id, name: $name, email: $email, phone: $phone, role: $role)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUser &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          role == other.role;

  @override
  int get hashCode => id.hashCode ^ role.hashCode;
}
