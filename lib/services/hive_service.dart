import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';
import '../models/semester_model.dart';
import '../models/subject_model.dart';

class HiveService {
  static late Box _prefsBox;
  static late Box _semestersBox;
  static late Box _subjectsBox;
  static late Box _cacheBox;
  static late Box _draftBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    _prefsBox = await Hive.openBox(AppConstants.userPrefsBox);
    _semestersBox = await Hive.openBox(AppConstants.semestersBox);
    _subjectsBox = await Hive.openBox(AppConstants.subjectsBox);
    _cacheBox = await Hive.openBox(AppConstants.cacheBox);
    _draftBox = await Hive.openBox(AppConstants.draftBox);
  }

  // ─── User Preferences ───
  static Future<void> saveThemeMode(String mode) async {
    await _prefsBox.put('themeMode', mode);
  }

  static String getThemeMode() {
    return _prefsBox.get('themeMode', defaultValue: 'dark');
  }

  static Future<void> saveAccentColor(int index) async {
    await _prefsBox.put('accentColor', index);
  }

  static int getAccentColor() {
    return _prefsBox.get('accentColor', defaultValue: 0);
  }

  static Future<void> saveRegulation(String regulation) async {
    await _prefsBox.put('regulation', regulation);
  }

  static String getRegulation() {
    return _prefsBox.get('regulation', defaultValue: '2020(R)');
  }

  static Future<void> saveOnboardingComplete(bool complete) async {
    await _prefsBox.put('onboardingComplete', complete);
  }

  static bool isOnboardingComplete() {
    return _prefsBox.get('onboardingComplete', defaultValue: false);
  }

  static Future<void> saveFontSize(String size) async {
    await _prefsBox.put('fontSize', size);
  }

  static String getFontSize() {
    return _prefsBox.get('fontSize', defaultValue: 'Normal');
  }

  // ─── User Profile ───
  static Future<void> saveUserProfile(UserModel user) async {
    await _prefsBox.put('userProfile', jsonEncode(user.toMap()));
  }

  static UserModel? getUserProfile() {
    final data = _prefsBox.get('userProfile');
    if (data == null) return null;
    return UserModel.fromMap(jsonDecode(data));
  }

  // ─── Semesters ───
  static Future<void> saveSemester(SemesterModel semester) async {
    await _semestersBox.put(
      'sem_${semester.semNumber}',
      jsonEncode(semester.toMap()),
    );
  }

  static Future<void> deleteSemester(int semNumber) async {
    await _semestersBox.delete('sem_$semNumber');
  }

  static SemesterModel? getSemester(int semNumber) {
    final data = _semestersBox.get('sem_$semNumber');
    if (data == null) return null;
    return SemesterModel.fromMap(jsonDecode(data));
  }

  static List<SemesterModel> getAllSemesters() {
    final semesters = <SemesterModel>[];
    for (final key in _semestersBox.keys) {
      final data = _semestersBox.get(key);
      if (data != null) {
        semesters.add(SemesterModel.fromMap(jsonDecode(data)));
      }
    }
    semesters.sort((a, b) => a.semNumber.compareTo(b.semNumber));
    return semesters;
  }

  // ─── Cache ───
  static Future<void> cacheAnalytics(Map<String, dynamic> analytics) async {
    await _cacheBox.put('analytics', jsonEncode(analytics));
  }

  static Map<String, dynamic>? getCachedAnalytics() {
    final data = _cacheBox.get('analytics');
    if (data == null) return null;
    return jsonDecode(data);
  }

  // ─── Drafts ───
  static Future<void> saveDraft(String key, Map<String, dynamic> draft) async {
    await _draftBox.put(key, jsonEncode(draft));
  }

  static Map<String, dynamic>? getDraft(String key) {
    final data = _draftBox.get(key);
    if (data == null) return null;
    return jsonDecode(data);
  }

  static Future<void> deleteDraft(String key) async {
    await _draftBox.delete(key);
  }

  // ─── Export / Import ───
  static Future<String> exportAllData() async {
    final data = <String, dynamic>{
      'profile': _prefsBox.get('userProfile'),
      'semesters': {},
      'preferences': {
        'themeMode': getThemeMode(),
        'accentColor': getAccentColor(),
        'regulation': getRegulation(),
        'fontSize': getFontSize(),
      },
    };

    for (final key in _semestersBox.keys) {
      (data['semesters'] as Map<String, dynamic>)[key.toString()] =
          _semestersBox.get(key);
    }

    return jsonEncode(data);
  }

  static Future<void> importData(String jsonString) async {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    if (data['profile'] != null) {
      await _prefsBox.put('userProfile', data['profile']);
    }

    if (data['semesters'] != null) {
      final semesters = data['semesters'] as Map<String, dynamic>;
      for (final entry in semesters.entries) {
        await _semestersBox.put(entry.key, entry.value);
      }
    }

    if (data['preferences'] != null) {
      final prefs = data['preferences'] as Map<String, dynamic>;
      if (prefs['themeMode'] != null) {
        await saveThemeMode(prefs['themeMode']);
      }
      if (prefs['accentColor'] != null) {
        await saveAccentColor(prefs['accentColor']);
      }
      if (prefs['regulation'] != null) {
        await saveRegulation(prefs['regulation']);
      }
    }
  }

  static Future<void> clearAllData() async {
    await _semestersBox.clear();
    await _subjectsBox.clear();
    await _cacheBox.clear();
    await _draftBox.clear();
  }

  // ─── Guest Mode ───
  static Future<void> setGuestMode(bool isGuest) async {
    await _prefsBox.put('isGuest', isGuest);
  }

  static bool isGuestMode() {
    return _prefsBox.get('isGuest', defaultValue: false);
  }

  /// Load sample data for guest/demo mode
  static Future<void> loadSampleData() async {
    final sampleSemesters = [
      SemesterModel(
        id: 'sem_1',
        semNumber: 1,
        gpa: 8.4,
        totalCredits: 24,
        isCompleted: true,
        subjects: [
          SubjectModel(id: 's1_1', name: 'Engineering Mathematics I', code: 'MA8151', credits: 4, grade: 'A+', gradePoint: 9, semNumber: 1),
          SubjectModel(id: 's1_2', name: 'Engineering Physics', code: 'PH8151', credits: 4, grade: 'A', gradePoint: 8, semNumber: 1),
          SubjectModel(id: 's1_3', name: 'Engineering Chemistry', code: 'CY8151', credits: 4, grade: 'A+', gradePoint: 9, semNumber: 1),
          SubjectModel(id: 's1_4', name: 'Programming in C', code: 'CS8151', credits: 3, grade: 'O', gradePoint: 10, semNumber: 1),
          SubjectModel(id: 's1_5', name: 'Engineering Graphics', code: 'GE8152', credits: 4, grade: 'B+', gradePoint: 7, semNumber: 1, category: 'Core'),
          SubjectModel(id: 's1_6', name: 'Physics Lab', code: 'PH8161', credits: 2, grade: 'A+', gradePoint: 9, semNumber: 1, category: 'Lab'),
          SubjectModel(id: 's1_7', name: 'Chemistry Lab', code: 'CY8161', credits: 2, grade: 'A', gradePoint: 8, semNumber: 1, category: 'Lab'),
          SubjectModel(id: 's1_8', name: 'C Programming Lab', code: 'CS8161', credits: 1, grade: 'O', gradePoint: 10, semNumber: 1, category: 'Lab'),
        ],
      ),
      SemesterModel(
        id: 'sem_2',
        semNumber: 2,
        gpa: 8.7,
        totalCredits: 23,
        isCompleted: true,
        subjects: [
          SubjectModel(id: 's2_1', name: 'Engineering Mathematics II', code: 'MA8251', credits: 4, grade: 'A+', gradePoint: 9, semNumber: 2),
          SubjectModel(id: 's2_2', name: 'Data Structures', code: 'CS8251', credits: 4, grade: 'A+', gradePoint: 9, semNumber: 2),
          SubjectModel(id: 's2_3', name: 'Digital Electronics', code: 'EC8252', credits: 4, grade: 'A', gradePoint: 8, semNumber: 2),
          SubjectModel(id: 's2_4', name: 'Object Oriented Programming', code: 'CS8252', credits: 3, grade: 'O', gradePoint: 10, semNumber: 2),
          SubjectModel(id: 's2_5', name: 'Environmental Science', code: 'GE8291', credits: 4, grade: 'A', gradePoint: 8, semNumber: 2),
          SubjectModel(id: 's2_6', name: 'DS Lab', code: 'CS8261', credits: 2, grade: 'O', gradePoint: 10, semNumber: 2, category: 'Lab'),
          SubjectModel(id: 's2_7', name: 'OOP Lab', code: 'CS8262', credits: 2, grade: 'A+', gradePoint: 9, semNumber: 2, category: 'Lab'),
        ],
      ),
      SemesterModel(
        id: 'sem_3',
        semNumber: 3,
        gpa: 8.9,
        totalCredits: 24,
        isCompleted: true,
        subjects: [
          SubjectModel(id: 's3_1', name: 'Discrete Mathematics', code: 'MA8351', credits: 4, grade: 'O', gradePoint: 10, semNumber: 3),
          SubjectModel(id: 's3_2', name: 'Operating Systems', code: 'CS8351', credits: 4, grade: 'A+', gradePoint: 9, semNumber: 3),
          SubjectModel(id: 's3_3', name: 'Database Management', code: 'CS8352', credits: 4, grade: 'A+', gradePoint: 9, semNumber: 3),
          SubjectModel(id: 's3_4', name: 'Computer Architecture', code: 'CS8353', credits: 4, grade: 'A', gradePoint: 8, semNumber: 3),
          SubjectModel(id: 's3_5', name: 'Computer Networks', code: 'CS8354', credits: 4, grade: 'A+', gradePoint: 9, semNumber: 3),
          SubjectModel(id: 's3_6', name: 'OS Lab', code: 'CS8361', credits: 2, grade: 'O', gradePoint: 10, semNumber: 3, category: 'Lab'),
          SubjectModel(id: 's3_7', name: 'DBMS Lab', code: 'CS8362', credits: 2, grade: 'A+', gradePoint: 9, semNumber: 3, category: 'Lab'),
        ],
      ),
      SemesterModel(
        id: 'sem_4',
        semNumber: 4,
        gpa: 8.2,
        totalCredits: 24,
        isCompleted: true,
        subjects: [
          SubjectModel(id: 's4_1', name: 'Probability & Statistics', code: 'MA8452', credits: 4, grade: 'A', gradePoint: 8, semNumber: 4),
          SubjectModel(id: 's4_2', name: 'Design & Analysis of Algorithms', code: 'CS8451', credits: 4, grade: 'A+', gradePoint: 9, semNumber: 4),
          SubjectModel(id: 's4_3', name: 'Software Engineering', code: 'CS8452', credits: 4, grade: 'A', gradePoint: 8, semNumber: 4),
          SubjectModel(id: 's4_4', name: 'Theory of Computation', code: 'CS8453', credits: 4, grade: 'B+', gradePoint: 7, semNumber: 4),
          SubjectModel(id: 's4_5', name: 'Web Programming', code: 'CS8454', credits: 3, grade: 'A+', gradePoint: 9, semNumber: 4),
          SubjectModel(id: 's4_6', name: 'Algorithm Lab', code: 'CS8461', credits: 2, grade: 'A+', gradePoint: 9, semNumber: 4, category: 'Lab'),
          SubjectModel(id: 's4_7', name: 'Web Lab', code: 'CS8462', credits: 2, grade: 'O', gradePoint: 10, semNumber: 4, category: 'Lab'),
          SubjectModel(id: 's4_8', name: 'Aptitude', code: 'GE8461', credits: 1, grade: 'A', gradePoint: 8, semNumber: 4, category: 'Core'),
        ],
      ),
    ];

    for (final semester in sampleSemesters) {
      await saveSemester(semester);
    }
  }
}
