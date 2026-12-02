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
      accessToken = responseData['session']['access_token'];
      currentUser = Map<String, dynamic>.from(responseData['user']);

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

  // Retrieve dishes belonging to the logged-in chef.
  static Future<List<Map<String, dynamic>>> getMyDishes() async {
    if (accessToken == null) {
      throw Exception('You are not logged in. Please log in again.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/dishes/my-dishes'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> dishes = responseData['dishes'];

      return dishes.map((dish) => Map<String, dynamic>.from(dish)).toList();
    }

    throw Exception(responseData['detail'] ?? 'Failed to load your dishes');
  }

  // Create a new dish for the logged-in chef.
  static Future<Map<String, dynamic>> createDish({
    required String dishname,
    required int duration,
    required double budget,
    int? recipeId,
  }) async {
    if (accessToken == null) {
      throw Exception('You are not logged in. Please log in again.');
    }

    final body = <String, dynamic>{
      'dishname': dishname,
      'duration': duration,
      'budget': budget,
      'recipe_id': recipeId,
    };

    final response = await http.post(
      Uri.parse('$baseUrl/dishes/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(body),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(responseData['dish']);
    }

    throw Exception(responseData['detail'] ?? 'Failed to create dish');
  }

  // Retrieve recipes created by the logged-in user.
  static Future<List<Map<String, dynamic>>> getMyRecipes() async {
    if (accessToken == null) {
      throw Exception('You are not logged in. Please log in again.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/recipes/profile_rp'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> recipes;

      if (responseData is List) {
        recipes = responseData;
      } else if (responseData is Map && responseData['recipes'] is List) {
        recipes = responseData['recipes'];
      } else {
        throw Exception('Unexpected response when loading your recipes');
      }

      return recipes
          .map((recipe) => Map<String, dynamic>.from(recipe))
          .toList();
    }

    throw Exception(responseData['detail'] ?? 'Failed to load your recipes');
  }

  // Retrieve the logged-in chef's profile.
  static Future<Map<String, dynamic>> getMyProfile() async {
    if (accessToken == null) {
      throw Exception('You are not logged in. Please log in again.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/me'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(responseData['profile']);
    }

    throw Exception(responseData['detail'] ?? 'Failed to load profile');
  }

  // Retrieve orders received by the logged-in chef.
  static Future<List<Map<String, dynamic>>> getChefOrders() async {
    if (accessToken == null) {
      throw Exception('You are not logged in. Please log in again.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/orders/chef-orders'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> orders = responseData['orders'];

      return orders.map((order) => Map<String, dynamic>.from(order)).toList();
    }

    throw Exception(responseData['detail'] ?? 'Failed to load chef orders');
  }

  // Accept or reject a customer order.
  static Future<Map<String, dynamic>> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    if (accessToken == null) {
      throw Exception('You are not logged in. Please log in again.');
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/orders/$orderId/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'status': status}),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(responseData['order']);
    }

    throw Exception(responseData['detail'] ?? 'Failed to update order status');
  }

  static Future<List<dynamic>> searchDishes({
    required String dishname,
    required double maxBudget,
    required int maxDuration,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/dishes/search'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'dishname': dishname,
        'max_budget': maxBudget,
        'max_duration': maxDuration,
      }),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return responseData['dishes'] ?? [];
    }

    throw Exception('Failed to search dishes: ${response.body}');
  }

  static Future<Map<String, dynamic>> createOrder({required int dishId}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'dish_id': dishId}),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return Map<String, dynamic>.from(responseData['order']);
    }

    throw Exception('Failed to place order: ${response.body}');
  }
}
