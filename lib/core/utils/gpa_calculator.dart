import '../constants/grade_system.dart';
import '../../models/subject_model.dart';
import '../../models/semester_model.dart';

class GpaCalculator {
  GpaCalculator._();

  /// Calculate GPA for a single semester
  static double calculateGPA(List<SubjectModel> subjects) {
    if (subjects.isEmpty) return 0.0;

    double totalWeightedPoints = 0;
    int totalCredits = 0;

    for (final subject in subjects) {
      if (subject.isPassing) {
        totalWeightedPoints += subject.credits * subject.gradePoint;
        totalCredits += subject.credits;
      }
    }

    if (totalCredits == 0) return 0.0;
    return double.parse((totalWeightedPoints / totalCredits).toStringAsFixed(2));
  }

  /// Calculate CGPA across all semesters
  static double calculateCGPA(List<SemesterModel> semesters) {
    if (semesters.isEmpty) return 0.0;

    double totalWeightedPoints = 0;
    int totalCredits = 0;

    for (final semester in semesters) {
      for (final subject in semester.subjects) {
        if (subject.isPassing) {
          totalWeightedPoints += subject.credits * subject.gradePoint;
          totalCredits += subject.credits;
        }
      }
    }

    if (totalCredits == 0) return 0.0;
    return double.parse((totalWeightedPoints / totalCredits).toStringAsFixed(2));
  }

  /// Get total credits earned (passing only)
  static int totalCreditsEarned(List<SemesterModel> semesters) {
    int total = 0;
    for (final semester in semesters) {
      for (final subject in semester.subjects) {
        if (subject.isPassing) {
          total += subject.credits;
        }
      }
    }
    return total;
  }

  /// Get GPA trend (GPA per semester)
  static List<double> gpaTrend(List<SemesterModel> semesters) {
    final sorted = List<SemesterModel>.from(semesters)
      ..sort((a, b) => a.semNumber.compareTo(b.semNumber));
    return sorted.map((s) => s.gpa).toList();
  }

  /// Find best semester
  static SemesterModel? bestSemester(List<SemesterModel> semesters) {
    if (semesters.isEmpty) return null;
    return semesters.reduce((a, b) => a.gpa > b.gpa ? a : b);
  }

  /// Find worst semester
  static SemesterModel? worstSemester(List<SemesterModel> semesters) {
    if (semesters.isEmpty) return null;
    final nonEmpty = semesters.where((s) => s.subjects.isNotEmpty).toList();
    if (nonEmpty.isEmpty) return null;
    return nonEmpty.reduce((a, b) => a.gpa < b.gpa ? a : b);
  }

  /// Get weak subjects (grade B or below)
  static List<SubjectModel> weakSubjects(List<SemesterModel> semesters) {
    final weak = <SubjectModel>[];
    for (final semester in semesters) {
      for (final subject in semester.subjects) {
        if (['B', 'C', 'U', 'SA', 'AB'].contains(subject.grade)) {
          weak.add(subject);
        }
      }
    }
    return weak;
  }

  /// Get arrear subjects
  static List<SubjectModel> arrearSubjects(List<SemesterModel> semesters) {
    final arrears = <SubjectModel>[];
    for (final semester in semesters) {
      for (final subject in semester.subjects) {
        if (!subject.isPassing) {
          arrears.add(subject);
        }
      }
    }
    return arrears;
  }

  /// Grade distribution across all semesters
  static Map<String, int> gradeDistribution(List<SemesterModel> semesters) {
    final distribution = <String, int>{};
    for (final semester in semesters) {
      for (final subject in semester.subjects) {
        distribution[subject.grade] = (distribution[subject.grade] ?? 0) + 1;
      }
    }
    return distribution;
  }

  /// Predict CGPA with expected grades
  static double predictCGPA({
    required List<SemesterModel> currentSemesters,
    required List<SubjectModel> predictedSubjects,
  }) {
    double totalWeightedPoints = 0;
    int totalCredits = 0;

    // Add current semester data
    for (final semester in currentSemesters) {
      for (final subject in semester.subjects) {
        if (subject.isPassing) {
          totalWeightedPoints += subject.credits * subject.gradePoint;
          totalCredits += subject.credits;
        }
      }
    }

    // Add predicted data
    for (final subject in predictedSubjects) {
      if (subject.isPassing) {
        totalWeightedPoints += subject.credits * subject.gradePoint;
        totalCredits += subject.credits;
      }
    }

    if (totalCredits == 0) return 0.0;
    return double.parse((totalWeightedPoints / totalCredits).toStringAsFixed(2));
  }

  /// Calculate minimum GPA needed in remaining semesters to achieve target CGPA
  static double minimumGPAForTarget({
    required double targetCGPA,
    required List<SemesterModel> currentSemesters,
    required int remainingSemesters,
    required int avgCreditsPerSem,
  }) {
    double currentTotalPoints = 0;
    int currentTotalCredits = 0;

    for (final semester in currentSemesters) {
      for (final subject in semester.subjects) {
        if (subject.isPassing) {
          currentTotalPoints += subject.credits * subject.gradePoint;
          currentTotalCredits += subject.credits;
        }
      }
    }

    final remainingCredits = remainingSemesters * avgCreditsPerSem;
    final totalCreditsNeeded = currentTotalCredits + remainingCredits;
    final totalPointsNeeded = targetCGPA * totalCreditsNeeded;
    final remainingPointsNeeded = totalPointsNeeded - currentTotalPoints;

    if (remainingCredits == 0) return 0.0;
    final neededGPA = remainingPointsNeeded / remainingCredits;
    return double.parse(neededGPA.toStringAsFixed(2));
  }

  /// CGPA impact of improving a subject grade
  static double cgpaImpactOfImprovement({
    required List<SemesterModel> semesters,
    required SubjectModel subject,
    required String newGrade,
    required String regulation,
  }) {
    final currentCGPA = calculateCGPA(semesters);
    final newGradePoint = GradeSystem.getGradePoint(newGrade, regulation);
    final improvedSubject = subject.copyWith(
      grade: newGrade,
      gradePoint: newGradePoint,
    );

    // Recalculate with improved subject
    double totalWeightedPoints = 0;
    int totalCredits = 0;

    for (final semester in semesters) {
      for (final sub in semester.subjects) {
        final actualSub = sub.id == subject.id ? improvedSubject : sub;
        if (actualSub.isPassing) {
          totalWeightedPoints += actualSub.credits * actualSub.gradePoint;
          totalCredits += actualSub.credits;
        }
      }
    }

    if (totalCredits == 0) return 0.0;
    final newCGPA = double.parse(
      (totalWeightedPoints / totalCredits).toStringAsFixed(2),
    );
    return double.parse((newCGPA - currentCGPA).toStringAsFixed(2));
  }

  /// Generate smart insights
  static List<String> generateInsights(
    List<SemesterModel> semesters,
    double cgpa,
  ) {
    final insights = <String>[];

    if (semesters.isEmpty) return ['Add your first semester to get insights!'];

    final best = bestSemester(semesters);
    final worst = worstSemester(semesters);
    final arrears = arrearSubjects(semesters);
    final trend = gpaTrend(semesters);

    // Target insight
    final targets = [7.0, 7.5, 8.0, 8.5, 9.0];
    for (final target in targets) {
      if (cgpa < target && cgpa >= target - 0.5) {
        insights.add(
          "You're ${(target - cgpa).toStringAsFixed(1)} points away from $target CGPA 🎯",
        );
        break;
      }
    }

    // Best semester
    if (best != null) {
      insights.add(
        "Your best semester was S${best.semNumber} with ${best.gpa} GPA 🏆",
      );
    }

    // Arrear insight
    if (arrears.isNotEmpty) {
      insights.add(
        "Clearing ${arrears.length} arrear(s) will boost your CGPA 📈",
      );
    }

    // Trend analysis
    if (trend.length >= 3) {
      final lastThree = trend.sublist(trend.length - 3);
      if (lastThree[2] > lastThree[1] && lastThree[1] > lastThree[0]) {
        insights.add(
          "3 consecutive improvement semesters! You're on fire 🔥",
        );
      } else if (lastThree[2] < lastThree[1] && lastThree[1] < lastThree[0]) {
        insights.add(
          "Your GPA has dropped for 2 semesters. Let's turn it around 📈",
        );
      }
    }

    // Weak subject improvement
    final weakSubs = weakSubjects(semesters);
    if (weakSubs.isNotEmpty) {
      final highCredit = weakSubs
          .where((s) => s.credits >= 4)
          .toList()
        ..sort((a, b) => b.credits.compareTo(a.credits));
      if (highCredit.isNotEmpty) {
        insights.add(
          "Improve ${highCredit.first.name} to boost your CGPA significantly",
        );
      }
    }

    return insights;
  }
}
