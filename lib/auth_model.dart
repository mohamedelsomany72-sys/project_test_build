class AuthUser {
  final int? id;
  final String? fullName;
  final String? role;

  const AuthUser({
    this.id,
    this.fullName,
    this.role,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      fullName: json['full_name']?.toString(),
      role: json['role']?.toString(),
    );
  }
}

class LoginResponse {
  final bool success;
  final String message;
  final String? token;
  final AuthUser? user;

  const LoginResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'] ?? json['success'];
    final bool isSuccess = rawStatus == true ||
        rawStatus.toString().toLowerCase() == 'true' ||
        rawStatus.toString() == '1';

    final String? extractedToken = json['token']?.toString() ??
        (json['data'] is Map<String, dynamic>
            ? (json['data'] as Map<String, dynamic>)['token']?.toString()
            : null);

    final AuthUser? parsedUser = json['user'] is Map<String, dynamic>
        ? AuthUser.fromJson(json['user'] as Map<String, dynamic>)
        : null;

    return LoginResponse(
      success: isSuccess,
      message: json['message']?.toString() ?? '',
      token: (extractedToken != null && extractedToken.isNotEmpty)
          ? extractedToken
          : null,
      user: parsedUser,
    );
  }
}