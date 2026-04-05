class GradeSystem {
  GradeSystem._();

  /// Grade points for Regulation 2020(R), 2022, 2023
  static const Map<String, Map<String, double>> regulations = {
    '2020(R)': _regulation2020R,
    '2022': _regulation2022,
    '2023': _regulation2023,
    '2020': _regulation2020,
    '2017': _regulation2017,
  };

  static const Map<String, double> _regulation2020R = {
    'O': 10,
    'A+': 9,
    'A': 8,
    'B+': 7,
    'B': 6,
    'C': 5,
    'U': 0,
    'SA': 0,
    'AB': 0,
  };

  static const Map<String, double> _regulation2022 = {
    'O': 10,
    'A+': 9,
    'A': 8,
    'B+': 7,
    'B': 6,
    'C': 5,
    'U': 0,
    'SA': 0,
    'AB': 0,
  };

  static const Map<String, double> _regulation2023 = {
    'O': 10,
    'A+': 9,
    'A': 8,
    'B+': 7,
    'B': 6,
    'C': 5,
    'U': 0,
    'SA': 0,
    'AB': 0,
  };

  static const Map<String, double> _regulation2020 = {
    'O': 10,
    'A+': 9,
    'A': 8,
    'B+': 7,
    'B': 6,
    'C': 5,
    'U': 0,
    'SA': 0,
    'AB': 0,
  };

  static const Map<String, double> _regulation2017 = {
    'O': 10,
    'A+': 9,
    'A': 8,
    'B+': 7,
    'B': 6,
    'C': 5,
    'U': 0,
    'SA': 0,
    'AB': 0,
  };

  static const List<String> allGrades = ['O', 'A+', 'A', 'B+', 'B', 'C', 'U', 'SA', 'AB'];

  static const List<String> passingGrades = ['O', 'A+', 'A', 'B+', 'B', 'C'];

  static const List<String> failGrades = ['U', 'SA', 'AB'];

  static const Map<String, String> gradeRanges = {
    'O': '91–100',
    'A+': '81–90',
    'A': '71–80',
    'B+': '61–70',
    'B': '50–60',
    'C': '45–49',
    'U': '< 45',
    'SA': 'Shortage',
    'AB': 'Absent',
  };

  static double getGradePoint(String grade, String regulation) {
    final reg = regulations[regulation] ?? _regulation2020R;
    return reg[grade] ?? 0;
  }

  static bool isPassing(String grade) {
    return passingGrades.contains(grade);
  }

  static Map<String, double> getGradeTable(String regulation) {
    return regulations[regulation] ?? _regulation2020R;
  }

  static List<String> get availableRegulations => regulations.keys.toList();
}
