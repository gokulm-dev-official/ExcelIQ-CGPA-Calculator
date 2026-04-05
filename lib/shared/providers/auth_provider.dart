import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user_model.dart';
import '../../models/semester_model.dart';
import '../../models/analytics_model.dart';
import '../../services/hive_service.dart';
import '../../services/mongo_service.dart';
import '../../core/utils/gpa_calculator.dart';

// Auth state
enum AuthState { unknown, authenticated, unauthenticated, guest }

final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>(
  (ref) => AuthStateNotifier(),
);

class AuthStateNotifier extends StateNotifier<AuthState> {
  AuthStateNotifier() : super(AuthState.unknown) {
    _checkAuth();
  }

  void _checkAuth() {
    final user = HiveService.getUserProfile();
    if (user != null) {
      if (HiveService.isGuestMode()) {
        state = AuthState.guest;
      } else {
        state = AuthState.authenticated;
      }
    } else {
      state = AuthState.unauthenticated;
    }
  }

  void setAuthenticated() {
    state = AuthState.authenticated;
  }

  void setGuest() {
    state = AuthState.guest;
  }

  void setUnauthenticated() {
    state = AuthState.unauthenticated;
  }
}

// User profile provider
final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserModel?>(
  (ref) => UserProfileNotifier(),
);

class UserProfileNotifier extends StateNotifier<UserModel?> {
  UserProfileNotifier() : super(HiveService.getUserProfile());

  Future<void> updateProfile(UserModel user) async {
    await HiveService.saveUserProfile(user);
    state = user;
  }

  Future<void> clearProfile() async {
    state = null;
  }
}

// Semesters provider
final semestersProvider =
    StateNotifierProvider<SemestersNotifier, List<SemesterModel>>(
  (ref) => SemestersNotifier(),
);

class SemestersNotifier extends StateNotifier<List<SemesterModel>> {
  SemestersNotifier() : super(HiveService.getAllSemesters());

  void refresh() {
    state = HiveService.getAllSemesters();
  }

  Future<void> saveSemester(SemesterModel semester) async {
    // Recalculate GPA
    final gpa = GpaCalculator.calculateGPA(semester.subjects);
    final totalCredits = semester.subjects.fold<int>(0, (sum, s) => sum + s.credits);
    final updatedSemester = semester.copyWith(
      gpa: gpa,
      totalCredits: totalCredits,
      isArrear: semester.subjects.any((s) => !s.isPassing),
      updatedAt: DateTime.now(),
    );

    // Save to local Hive
    await HiveService.saveSemester(updatedSemester);

    // Also sync to MongoDB if available
    final user = HiveService.getUserProfile();
    if (user != null && user.email.isNotEmpty) {
      MongoService.saveSemester(user.email, updatedSemester);
    }

    refresh();
  }

  Future<void> deleteSemester(int semNumber) async {
    // Delete from local Hive
    await HiveService.deleteSemester(semNumber);

    // Also delete from MongoDB
    final user = HiveService.getUserProfile();
    if (user != null && user.email.isNotEmpty) {
      MongoService.deleteSemester(user.email, semNumber);
    }

    refresh();
  }

  /// Sync from MongoDB to local Hive (pull remote data)
  Future<void> syncFromMongo(String userEmail) async {
    final remoteSemesters = await MongoService.getAllSemesters(userEmail);
    if (remoteSemesters.isNotEmpty) {
      // Save all remote semesters to local Hive
      for (final sem in remoteSemesters) {
        await HiveService.saveSemester(sem);
      }
      refresh();
    }
  }

  /// Push all local data to MongoDB
  Future<void> syncToMongo(String userEmail) async {
    final localSemesters = HiveService.getAllSemesters();
    await MongoService.pushAllSemesters(userEmail, localSemesters);
  }
}


// Analytics provider (derived)
final analyticsProvider = Provider<AnalyticsModel>((ref) {
  final semesters = ref.watch(semestersProvider);

  if (semesters.isEmpty) {
    return AnalyticsModel();
  }

  final cgpa = GpaCalculator.calculateCGPA(semesters);
  final totalCredits = GpaCalculator.totalCreditsEarned(semesters);
  final trend = GpaCalculator.gpaTrend(semesters);
  final best = GpaCalculator.bestSemester(semesters);
  final distribution = GpaCalculator.gradeDistribution(semesters);
  final weak = GpaCalculator.weakSubjects(semesters)
      .map((s) => s.name)
      .toList();

  return AnalyticsModel(
    cgpa: cgpa,
    totalCreditsEarned: totalCredits,
    gpaTrend: trend,
    bestSemester: best?.semNumber ?? 0,
    bestSemesterGpa: best?.gpa ?? 0,
    weakSubjects: weak,
    gradeDistribution: distribution,
  );
});

// CGPA provider
final cgpaProvider = Provider<double>((ref) {
  return ref.watch(analyticsProvider).cgpa;
});

// Insights provider
final insightsProvider = Provider<List<String>>((ref) {
  final semesters = ref.watch(semestersProvider);
  final cgpa = ref.watch(cgpaProvider);
  return GpaCalculator.generateInsights(semesters, cgpa);
});

// Arrears provider
final arrearsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final semesters = ref.watch(semestersProvider);
  final arrears = <Map<String, dynamic>>[];

  for (final sem in semesters) {
    for (final sub in sem.subjects) {
      if (!sub.isPassing) {
        arrears.add({
          'subject': sub,
          'semester': sem.semNumber,
        });
      }
    }
  }

  return arrears;
});
