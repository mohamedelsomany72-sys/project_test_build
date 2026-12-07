import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_model.dart';

class AuthService {
  static const String loginUrl =
      'http://galis-api.atwebpages.com/medical_ai/login.php';

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse(loginUrl);

    final response = await http
        .post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    )
        .timeout(const Duration(seconds: 25));

    final bodyText = utf8.decode(response.bodyBytes).trim();

    if (bodyText.isEmpty) {
      throw Exception(
        'السيرفر رجّع رد فارغ (Status: ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(bodyText);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('صيغة استجابة غير متوقعة من الخادم');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return LoginResponse.fromJson(decoded);
    }

    final serverMessage =
        decoded['message']?.toString() ?? decoded['error']?.toString();
    throw Exception(
      serverMessage != null && serverMessage.isNotEmpty
          ? serverMessage
          : 'فشل الاتصال بالخادم (${response.statusCode})',
    );
  }
}