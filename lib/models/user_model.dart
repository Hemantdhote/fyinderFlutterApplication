class UserModel {
  const UserModel({
    required this.id,
    this.email,
    this.phone,
    required this.userStatus,
    required this.signupStep,
    required this.isEmailVerified,
    required this.isNumberVerified,
    required this.langKey,
    required this.role,
    required this.signupBy,
  });

  final int id;
  final String? email;
  final String? phone;
  final String userStatus;
  final int signupStep;
  final bool isEmailVerified;
  final bool isNumberVerified;
  final String langKey;
  final String role;
  final String signupBy;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      email: json['email'] as String?,
      phone: (json['phone'] ?? json['phone_number']) as String?,
      userStatus: json['user_status'] as String? ?? '',
      signupStep: (json['signup_step'] as num?)?.toInt() ?? 0,
      isEmailVerified: json['is_email_verified'] as bool? ?? false,
      isNumberVerified: json['is_number_verified'] as bool? ?? false,
      langKey: json['lang_key'] as String? ?? 'EN',
      role: json['role'] as String? ?? '',
      signupBy: json['signup_by'] as String? ?? '',
    );
  }
}
