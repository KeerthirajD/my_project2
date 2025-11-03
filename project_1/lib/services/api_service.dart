import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "http://127.0.0.1:5000/api/v1";
  static const Duration timeout = Duration(seconds: 15);

  static Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken') ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _parse(http.Response response) {
    final raw = response.body;
    dynamic decoded;
    try {
      decoded = raw.isNotEmpty ? jsonDecode(raw) : {};
    } catch (_) {
      throw HttpException('Invalid server response');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final msg = (decoded is Map && (decoded['error'] ?? decoded['message']) != null)
        ? (decoded['error'] ?? decoded['message']).toString()
        : 'Request failed with status ${response.statusCode}';
    throw HttpException(msg);
  }

  // ===== Auth =====
  static Future<Map<String, dynamic>> login(String username, String password) async {
    final url = Uri.parse("$baseUrl/users/login");

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final prefs = await SharedPreferences.getInstance();
      if (data['token'] != null) {
        await prefs.setString('authToken', data['token']);
      }
      if (data['userId'] != null) {
        await prefs.setString('userId', data['userId'].toString());
      }

      return data;
    } else {
      throw Exception("Login failed: ${response.body}");
    }
  }

  static Future<Map<String, dynamic>> register(String username, String password) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/users/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(timeout);

    return Map<String, dynamic>.from(_parse(res));
  }

  // ===== Items =====
  static Future<List<dynamic>> getItems() async {
    final res = await http
        .get(Uri.parse('$baseUrl/items'), headers: await _authHeaders())
        .timeout(timeout);

    final data = _parse(res);
    return List<dynamic>.from(data['items'] ?? []);
  }

  static Future<dynamic> createItem({
    required String name,
    required String category,
    required int quantity,
    required double price,
  }) async {
    final body = {
      "name": name,
      "category": category,
      "quantity": quantity,
      "price": price,
    };

    final res = await http
        .post(
          Uri.parse('$baseUrl/items'),
          headers: await _authHeaders(),
          body: jsonEncode(body),
        )
        .timeout(timeout);

    return _parse(res);
  }

  static Future<dynamic> updateItem(String id, Map<String, dynamic> newItem) async {
    final res = await http
        .put(
          Uri.parse('$baseUrl/items/$id'),
          headers: await _authHeaders(),
          body: jsonEncode(newItem),
        )
        .timeout(timeout);

    return _parse(res);
  }

  static Future<bool> deleteItem(String id) async {
    final res = await http
        .delete(Uri.parse('$baseUrl/items/$id'), headers: await _authHeaders())
        .timeout(timeout);
    _parse(res);
    return true;
  }

  // ===== History =====
  static Future<List<dynamic>> getHistory() async {
    final res = await http
        .get(Uri.parse('$baseUrl/history'), headers: await _authHeaders())
        .timeout(timeout);

    final data = _parse(res);
    return List<dynamic>.from(data['history'] ?? []);
  }

  // ===== Logout =====
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
    await prefs.remove('userId');
  }
}
