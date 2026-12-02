
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  // Store the logged-in user's information temporarily.
  static String? accessToken;
  static Map<String, dynamic>? currentUser;
  //log out request.
  static void logout() {
  accessToken = null;
  currentUser = null;
  }
  // Login request.
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final url = Uri.parse('$baseUrl/users/login');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return responseData;
    } else {
      throw Exception(
        responseData['detail'] ?? 'Login failed',
      );
    }
  }
}
