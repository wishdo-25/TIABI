import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  // Store the logged-in user's information temporarily.
  static String? accessToken;
  static Map<String, dynamic>? currentUser;

  // Log out request.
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
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return responseData;
    } else {
      throw Exception(responseData['detail'] ?? 'Login failed');
    }
  }

  // Retrieve recipes for the Explore screen.
  static Future<List<Map<String, dynamic>>> getExploreRecipes({
    String? search,
    String? category,
  }) async {
    final queryParameters = <String, String>{};

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (category != null && category.toLowerCase() != 'all') {
      queryParameters['category'] = category.toLowerCase();
    }

    final url = Uri.parse('$baseUrl/recipes/').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> responseData = jsonDecode(response.body);

      return responseData
          .map((recipe) => Map<String, dynamic>.from(recipe))
          .toList();
    } else {
      final responseData = jsonDecode(response.body);

      throw Exception(responseData['detail'] ?? 'Failed to load recipes');
    }
  }

  // Create a recipe with an optional photo.
  static Future<Map<String, dynamic>> createRecipe({
    required String recipename,
    required String category,
    required int duration,
    required double budget,
    required String steps,
    required String ingredients,
    File? photo,
  }) async {
    if (accessToken == null) {
      throw Exception('You are not logged in. Please log in again.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/recipes/'),
    );

    request.headers['Authorization'] = 'Bearer $accessToken';

    request.fields['recipename'] = recipename;
    request.fields['category'] = category.toLowerCase();
    request.fields['duration'] = duration.toString();
    request.fields['budget'] = budget.toString();
    request.fields['steps'] = steps;
    request.fields['ingredients'] = ingredients;

    if (photo != null) {
      request.files.add(await http.MultipartFile.fromPath('photo', photo.path));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(responseData);
    }

    throw Exception(responseData['detail'] ?? 'Failed to create recipe');
  }
}
