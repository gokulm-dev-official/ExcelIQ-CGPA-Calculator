class AnalyticsModel {
  final double cgpa;
  final int totalCreditsEarned;
  final List<double> gpaTrend;
  final int bestSemester;
  final double bestSemesterGpa;
  final List<String> weakSubjects;
  final Map<String, int> gradeDistribution;
  final DateTime lastUpdated;

  AnalyticsModel({
    this.cgpa = 0.0,
    this.totalCreditsEarned = 0,
    this.gpaTrend = const [],
    this.bestSemester = 0,
    this.bestSemesterGpa = 0.0,
    this.weakSubjects = const [],
    this.gradeDistribution = const {},
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'cgpa': cgpa,
      'totalCreditsEarned': totalCreditsEarned,
      'gpaTrend': gpaTrend,
      'bestSemester': bestSemester,
      'bestSemesterGpa': bestSemesterGpa,
      'weakSubjects': weakSubjects,
      'gradeDistribution': gradeDistribution,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory AnalyticsModel.fromMap(Map<String, dynamic> map) {
    return AnalyticsModel(
      cgpa: (map['cgpa'] ?? 0).toDouble(),
      totalCreditsEarned: map['totalCreditsEarned'] ?? 0,
      gpaTrend: List<double>.from(
        (map['gpaTrend'] ?? []).map((e) => (e as num).toDouble()),
      ),
      bestSemester: map['bestSemester'] ?? 0,
      bestSemesterGpa: (map['bestSemesterGpa'] ?? 0).toDouble(),
      weakSubjects: List<String>.from(map['weakSubjects'] ?? []),
      gradeDistribution: Map<String, int>.from(map['gradeDistribution'] ?? {}),
      lastUpdated: map['lastUpdated'] != null
          ? DateTime.parse(map['lastUpdated'])
          : DateTime.now(),
    );
  }

  AnalyticsModel copyWith({
    double? cgpa,
    int? totalCreditsEarned,
    List<double>? gpaTrend,
    int? bestSemester,
    double? bestSemesterGpa,
    List<String>? weakSubjects,
    Map<String, int>? gradeDistribution,
    DateTime? lastUpdated,
  }) {
    return AnalyticsModel(
      cgpa: cgpa ?? this.cgpa,
      totalCreditsEarned: totalCreditsEarned ?? this.totalCreditsEarned,
      gpaTrend: gpaTrend ?? this.gpaTrend,
      bestSemester: bestSemester ?? this.bestSemester,
      bestSemesterGpa: bestSemesterGpa ?? this.bestSemesterGpa,
      weakSubjects: weakSubjects ?? this.weakSubjects,
      gradeDistribution: gradeDistribution ?? this.gradeDistribution,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String icon;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    this.icon = '🏆',
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
    };
  }

  factory AchievementModel.fromMap(Map<String, dynamic> map) {
    return AchievementModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      icon: map['icon'] ?? '🏆',
      isUnlocked: map['isUnlocked'] ?? false,
      unlockedAt: map['unlockedAt'] != null
          ? DateTime.parse(map['unlockedAt'])
          : null,
    );
  }

  // Predefined achievements
  static List<AchievementModel> get allAchievements => [
        AchievementModel(
          id: 'bronze_scholar',
          title: 'Bronze Scholar',
          description: 'CGPA ≥ 7.0',
          icon: '🥉',
        ),
        AchievementModel(
          id: 'silver_scholar',
          title: 'Silver Scholar',
          description: 'CGPA ≥ 8.0',
          icon: '🥈',
        ),
        AchievementModel(
          id: 'gold_scholar',
          title: 'Gold Scholar',
          description: 'CGPA ≥ 9.0',
          icon: '🥇',
        ),
        AchievementModel(
          id: 'diamond_scholar',
          title: 'Diamond Scholar',
          description: 'CGPA ≥ 9.5',
          icon: '💎',
        ),
        AchievementModel(
          id: 'perfect_score',
          title: 'Perfect Score',
          description: 'Any semester GPA = 10.0',
          icon: '🌟',
        ),
        AchievementModel(
          id: 'first_entry',
          title: 'First Entry',
          description: 'Added first semester',
          icon: '📝',
        ),
        AchievementModel(
          id: 'on_a_roll',
          title: 'On a Roll',
          description: '3 semesters logged',
          icon: '🔥',
        ),
        AchievementModel(
          id: 'data_nerd',
          title: 'Data Nerd',
          description: 'Used analytics 10 times',
          icon: '📊',
        ),
        AchievementModel(
          id: 'goal_crusher',
          title: 'Goal Crusher',
          description: 'Achieved target CGPA',
          icon: '🎯',
        ),
        AchievementModel(
          id: 'report_master',
          title: 'Report Master',
          description: 'Generated first PDF report',
          icon: '📄',
        ),
        AchievementModel(
          id: 'clean_slate',
          title: 'Clean Slate',
          description: 'Cleared all arrears',
          icon: '🧹',
        ),
      ];
}
