import 'dart:convert';
import 'package:http/http.dart' as http;
import '../state/app_state.dart';

class ApiService {
  static const String baseUrl = "http://localhost:5000";

  static String? _token;

  static bool get isLoggedIn => _token != null;

  static Map<String, String> _headers({bool auth = false}) {
    final headers = {"Content-Type": "application/json"};
    if (auth) {
      if (_token == null) throw Exception("No auth token available");
      headers["Authorization"] = "Bearer $_token";
    }
    return headers;
  }

  
  static Future<String?> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/auth/login"),
            headers: _headers(),
            body: jsonEncode({"email": email, "password": password}),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        _token = data["access_token"];

        AppState.instance.setUserSession(
          id: data["user_id"],
          email: data["email"],
          premium: data["is_premium"] ?? false,
        );

        return null;
      }

      return data["error"] ?? data["msg"] ?? "Login failed";
    } catch (e) {
      return "Connection error: $e";
    }
  }

  
  static Future<String?> register(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/auth/register"),
            headers: _headers(),
            body: jsonEncode({"email": email, "password": password}),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) return null;
      return data["error"] ?? data["msg"] ?? "Registration failed";
    } catch (e) {
      return "Connection error: $e";
    }
  }

  
  static Future<Map<String, dynamic>?> getUserProfile() async {
    if (_token == null) return null;

    final response = await http.get(
      Uri.parse("$baseUrl/auth/user/profile"),
      headers: _headers(auth: true),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  
  static Future<String?> upgradeToPremium() async {
    if (_token == null) return "Not logged in";

    final response = await http.post(
      Uri.parse("$baseUrl/auth/user/upgrade-premium"),
      headers: _headers(auth: true),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      AppState.instance.isPremium = true;
      return null;
    }

    return data["error"] ?? "Failed to upgrade";
  }

  
  static Future<String?> saveReadiness(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/readiness"),
      headers: _headers(auth: true),
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) return null;

    final body = jsonDecode(response.body);
    return body["error"] ?? body["msg"] ?? "Failed to save readiness";
  }

  
  static Future<Map<String, dynamic>?> getLatestReadiness() async {
    if (_token == null) return null;

    final response = await http.get(
      Uri.parse("$baseUrl/readiness/latest"),
      headers: _headers(auth: true),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  
  static Future<List<dynamic>?> getReadinessHistory({int limit = 7}) async {
    if (_token == null) return null;

    final response = await http.get(
      Uri.parse("$baseUrl/readiness/history?limit=$limit"),
      headers: _headers(auth: true),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  
  static Future<Map<String, dynamic>?> getBaselines() async {
    if (_token == null) return null;

    final response = await http.get(
      Uri.parse("$baseUrl/readiness/baselines"),
      headers: _headers(auth: true),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  
  static Future<Map<String, dynamic>?> saveTraining(
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/training"),
      headers: _headers(auth: true),
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    final body = jsonDecode(response.body);
    throw Exception(body["error"] ?? "Failed to save training");
  }

  
  static Future<List<dynamic>?> getTrainingHistory({int days = 7}) async {
    if (_token == null) return null;

    final response = await http.get(
      Uri.parse("$baseUrl/training/history?days=$days"),
      headers: _headers(auth: true),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  
  static Future<Map<String, dynamic>?> getACWR() async {
    if (_token == null) return null;

    final response = await http.get(
      Uri.parse("$baseUrl/training/acwr"),
      headers: _headers(auth: true),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  static Future<String?> changePassword(String currentPassword, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/user/change-password"),
        headers: _headers(auth: true),
        body: jsonEncode({
          "current_password": currentPassword,
          "new_password": newPassword,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) return null;
      return data["error"] ?? "Failed to change password";
    } catch (e) {
      return "Connection error: $e";
    }
  }

  static Future<void> updateNotifications(bool enabled) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/user/update-notifications"),
        headers: _headers(auth: true),
        body: jsonEncode({"notifications_enabled": enabled}),
      );

      if (response.statusCode == 200) {
        AppState.instance.notificationsEnabled = enabled;
      }
    } catch (_) {}
  }

  static Future<bool> deleteSelfAccount() async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/auth/user/delete-account"),
        headers: _headers(auth: true),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> initiateMpesaStk(String phoneNumber) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/mpesa/stkpush"),
        headers: _headers(auth: true),
        body: jsonEncode({"phone_number": phoneNumber, "amount": 1}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"error": "Connection error: $e"};
    }
  }

  static void logout() {
    _token = null;
    AppState.instance.clearSession();
  }
}

class AdminApiService {
  static Future<Map<String, dynamic>?> fetchStats() async {
    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/admin/stats"),
      headers: ApiService._headers(auth: true),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return null;
  }

  static Future<List<dynamic>?> fetchUsers() async {
    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/admin/users"),
      headers: ApiService._headers(auth: true),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return null;
  }

  static Future<bool> removeUser(int userId) async {
    final response = await http.delete(
      Uri.parse("${ApiService.baseUrl}/admin/user/$userId"),
      headers: ApiService._headers(auth: true),
    );
    return response.statusCode == 200;
  }

  static Future<Map<String, dynamic>?> fetchUserLogs(int userId) async {
    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/admin/user/$userId/logs"),
      headers: ApiService._headers(auth: true),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return null;
  }
}
