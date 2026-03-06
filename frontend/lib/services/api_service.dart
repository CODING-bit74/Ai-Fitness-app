import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Using 10.0.2.2 for Android emulator to access localhost
  // Change to your machine's IP if testing on a physical device
  static const String baseUrl = 'http://127.0.0.1:8000';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'username': email, // OAuth2 expects 'username'
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await saveToken(data['access_token']);
      return data;
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<void> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/auth/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> getHomeData() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/auth/home'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> saveOnboardingProfile(
    int age,
    double weight,
    String weightUnit,
    int height,
    String heightUnit,
    String primaryGoal,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    // Make an API call to save profile details.
    // Assuming backend endpoint /users/profile/onboarding
    final response = await http.post(
      Uri.parse('$baseUrl/auth/users/profile/onboarding'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'age': age,
        'weight': weight,
        'weight_unit': weightUnit,
        'height': height,
        'height_unit': heightUnit,
        'primary_goal': primaryGoal,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static String _extractErrorMessage(String responseBody) {
    try {
      final data = jsonDecode(responseBody);
      return data['detail'] ?? 'An unknown error occurred';
    } catch (e) {
      return 'Server error';
    }
  }

  static Future<Map<String, dynamic>> getWorkoutScreenData() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/workouts/screen'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> generateWorkoutSession(
    String userId,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/workouts/generate'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> completeWorkoutSession(
    Map<String, dynamic> data,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/workouts/complete'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<void> changePassword(
    String oldPassword,
    String newPassword,
  ) async {
    final token = await getToken();
    if (token == null)
      throw Exception('No token found'); // Added null check for token
    final response = await http.post(
      Uri.parse('$baseUrl/auth/change-password'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'old_password': oldPassword,
        'new_password': newPassword,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  // Notification Methods
  static Future<List<dynamic>> getNotifications() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/notifications/'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<void> markNotificationRead(String id, bool isRead) async {
    final token = await getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/notifications/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'is_unread': !isRead}),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<void> deleteNotification(String id) async {
    final token = await getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/notifications/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<void> markAllNotificationsRead() async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/notifications/mark-all-read'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> agentChat(String message) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/agent/chat'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'message': message}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<List<dynamic>> getChatHistory() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/agent/history'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['messages'];
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> generateWorkoutPlan(
    String goals,
    String status,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/agent/workout-plan'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'goals': goals, 'current_status': status}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> generateDietPlan(
    String goals,
    String status,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/agent/diet-plan'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'goals': goals, 'current_status': status}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> generateDynamicDiet({
    String? goal,
  }) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    String url = '$baseUrl/diet/generate';
    if (goal != null) {
      url += '?goal=${Uri.encodeComponent(goal)}';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> saveDietPlan(
    Map<String, dynamic> plan,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/diet/save'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(plan),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<List<dynamic>> getDietHistory() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/diet/history'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  // Voice Interaction Methods
  static Future<String> speechToText(String filePath) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/voice/speech-to-text'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('audio', filePath));

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final data = jsonDecode(responseBody);
      return data['text'];
    } else {
      throw Exception(_extractErrorMessage(responseBody));
    }
  }

  static Future<List<int>> textToSpeech(String text) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/voice/text-to-speech'),
      headers: {'Authorization': 'Bearer $token'},
      body: {'text': text},
    );

    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  // BodyScan Methods
  static Future<List<dynamic>> getBodyScanHistory() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/body-scan/history'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> getLatestBodyScan() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/body-scan/latest'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> triggerNewBodyScan() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/body-scan/analyze'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> uploadBodyScanImage(
    String filePath,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/body-scan/upload'),
    );
    request.headers['Authorization'] = 'Bearer $token';

    try {
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(responseData);
      } else {
        throw Exception(_extractErrorMessage(responseData));
      }
    } catch (e) {
      throw Exception('Image upload failed: $e');
    }
  }

  // Food Scan Methods
  static Future<Map<String, dynamic>> analyzeFoodImage(String filePath) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/food-scan/analyze'),
    );

    request.headers.addAll({'Authorization': 'Bearer $token'});

    try {
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(responseData);
      } else {
        throw Exception(_extractErrorMessage(responseData));
      }
    } catch (e) {
      throw Exception('Food scan image upload failed: $e');
    }
  }

  static Future<Map<String, dynamic>> searchFood(String query) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/food-scan/search'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'query': query}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> logActivity(
    int steps,
    int calories,
    int heartRate,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/activity/log'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'steps': steps,
        'calories_burned': calories,
        'heart_rate': heartRate,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> logManualFood(
    Map<String, dynamic> foodData,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/food-scan/manual'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(foodData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> getDailyHistory() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/history/daily'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> generateCustomPlan(String message) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/agent/custom-plan'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'message': message}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<List<dynamic>> getExercisesByCategory(String category) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/workouts/exercises/$category'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> getProgressData({int? days}) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    String url = '$baseUrl/progress/screen';
    if (days != null) {
      url += '?days=$days';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.put(
      Uri.parse('$baseUrl/auth/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> generateAvatar() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/auth/avatar/generate'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  // Subscription && Billing Methods
  static Future<Map<String, dynamic>> purchaseCredits(String planId) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/subscription/purchase'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'plan_id': planId}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<Map<String, dynamic>> getCredits() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/subscription/credits'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  // Support Methods
  static Future<Map<String, dynamic>> supportChat(String message) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('$baseUrl/support/chat'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'message': message}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }

  static Future<List<dynamic>> getSupportHistory() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrl/support/history'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['messages'];
    } else {
      throw Exception(_extractErrorMessage(response.body));
    }
  }
}
