import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/semester_model.dart';
import '../models/user_model.dart';

/// Service that syncs data between local Hive storage and MongoDB backend.
/// When MongoDB is unavailable, falls back to local-only mode.
class MongoService {
  static const String _baseUrl = 'http://localhost:5000/api';
  static bool _isAvailable = false;

  /// Check if MongoDB backend is reachable
  static Future<bool> checkConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 3));
      _isAvailable = response.statusCode == 200;
      return _isAvailable;
    } catch (_) {
      _isAvailable = false;
      return false;
    }
  }

  static bool get isAvailable => _isAvailable;

  // ─── Auth ───

  /// Login or register user in MongoDB. Returns user data from server.
  static Future<Map<String, dynamic>?> loginOrRegister({
    required String email,
    String? name,
    String? regulation,
    String? department,
  }) async {
    if (!_isAvailable) return null;
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'name': name ?? email.split('@').first,
          'regulation': regulation ?? '2020(R)',
          'department': department ?? 'CSE',
        }),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (_) {}
    return null;
  }

  /// Get user profile from MongoDB
  static Future<Map<String, dynamic>?> getProfile(String email) async {
    if (!_isAvailable) return null;
    try {
      final response = await http.get(Uri.parse('$_baseUrl/auth/profile/$email'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (_) {}
    return null;
  }

  // ─── Semesters CRUD ───

  /// Save semester to MongoDB
  static Future<bool> saveSemester(String userEmail, SemesterModel semester) async {
    if (!_isAvailable) return false;
    try {
      final data = semester.toMap();
      data['userEmail'] = userEmail;

      final response = await http.post(
        Uri.parse('$_baseUrl/semesters'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Get all semesters for a user from MongoDB
  static Future<List<SemesterModel>> getAllSemesters(String userEmail) async {
    if (!_isAvailable) return [];
    try {
      final response = await http.get(Uri.parse('$_baseUrl/semesters/$userEmail'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final semesters = (data['semesters'] as List<dynamic>)
            .map((s) => SemesterModel.fromMap(s as Map<String, dynamic>))
            .toList();
        return semesters;
      }
    } catch (_) {}
    return [];
  }

  /// Delete a semester from MongoDB
  static Future<bool> deleteSemester(String userEmail, int semNumber) async {
    if (!_isAvailable) return false;
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/semesters/$userEmail/$semNumber'),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Sync all local semesters to MongoDB (push)
  static Future<void> pushAllSemesters(String userEmail, List<SemesterModel> semesters) async {
    if (!_isAvailable) return;
    for (final sem in semesters) {
      await saveSemester(userEmail, sem);
    }
  }

  /// Pull all semesters from MongoDB (pull)
  static Future<List<SemesterModel>> pullAllSemesters(String userEmail) async {
    return getAllSemesters(userEmail);
  }

  /// Get analytics from MongoDB
  static Future<Map<String, dynamic>?> getAnalytics(String userEmail) async {
    if (!_isAvailable) return null;
    try {
      final response = await http.get(Uri.parse('$_baseUrl/analytics/$userEmail'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (_) {}
    return null;
  }
}
