class UserProfile {
  UserProfile({
    required this.name,
    required this.email,
    required this.passwordHash,
    this.avatarPath,
  });

  String name;
  String email;
  String passwordHash;

  /// Absolute path of a user-picked avatar (null = bundled default avatar).
  String? avatarPath;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'avatarPath': avatarPath,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        passwordHash: j['passwordHash'] as String? ?? '',
        avatarPath: j['avatarPath'] as String?,
      );
}
