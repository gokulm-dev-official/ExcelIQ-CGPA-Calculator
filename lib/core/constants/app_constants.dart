class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'ExcelIQ';
  static const String tagline = 'From Excel to Excellence';
  static const String subTagline = 'Track. Analyze. Improve. Excel.';
  static const String collegeName = 'Excel Engineering College';
  static const String collegeFullName = 'Excel Engineering College (Autonomous)';
  static const String collegeShort = 'SRET';
  static const String developer = 'M. Gokul';

  // Academic
  static const List<String> departments = [
    'Computer Science & Engineering (CSE)',
    'Electronics & Communication (ECE)',
    'Electrical & Electronics (EEE)',
    'Mechanical Engineering (MECH)',
    'Civil Engineering (CIVIL)',
    'Information Technology (IT)',
    'AI & Data Science (AIDS)',
    'AI & Machine Learning (AIML)',
    'Biomedical Engineering (BME)',
    'Computer Science & Business Systems (CSBS)',
  ];

  static const List<String> departmentCodes = [
    'CSE', 'ECE', 'EEE', 'MECH', 'CIVIL', 'IT', 'AIDS', 'AIML', 'BME', 'CSBS',
  ];

  static const List<String> degreeTypes = ['B.E', 'B.Tech', 'M.E', 'M.Tech', 'MBA', 'MCA'];

  static const List<int> semesterOptions = [6, 8, 10];

  static const int maxSemesters = 8;

  static const List<String> subjectCategories = [
    'Core',
    'Elective',
    'Lab',
    'Project',
    'Online Course',
  ];

  // Motivational Quotes
  static const List<String> quotes = [
    '"Education is the passport to the future." — Malcolm X',
    '"The expert in anything was once a beginner." — Helen Hayes',
    '"Your GPA doesn\'t define you, but your effort does." — Unknown',
    '"Strive for progress, not perfection." — Unknown',
    '"The only way to do great work is to love what you do." — Steve Jobs',
    '"Success is not final, failure is not fatal: it is the courage to continue." — Churchill',
    '"Dream big. Start small. Act now." — Robin Sharma',
    '"It always seems impossible until it\'s done." — Mandela',
    '"Push yourself, because no one else is going to do it for you."',
    '"Academic excellence is not about being the best, it\'s about being better than yesterday."',
  ];

  // Social Links
  static const String githubUrl = 'https://github.com/mgokul';
  static const String linkedinUrl = 'https://linkedin.com/in/mgokul';
  static const String instagramUrl = 'https://instagram.com/mgokul';

  // Hive Box Names
  static const String userPrefsBox = 'user_prefs_box';
  static const String semestersBox = 'semesters_box';
  static const String subjectsBox = 'subjects_box';
  static const String cacheBox = 'cache_box';
  static const String draftBox = 'draft_box';

  // Performance Badges
  static String performanceBadge(double gpa) {
    if (gpa >= 9.0) return 'Excellent';
    if (gpa >= 8.0) return 'Very Good';
    if (gpa >= 7.0) return 'Good';
    if (gpa >= 6.0) return 'Average';
    return 'Needs Improvement';
  }

  // Time-based Greeting
  static String greeting(String name) {
    final hour = DateTime.now().hour;
    String period;
    if (hour < 12) {
      period = 'Good Morning';
    } else if (hour < 17) {
      period = 'Good Afternoon';
    } else if (hour < 21) {
      period = 'Good Evening';
    } else {
      period = 'Good Night';
    }
    return '$period, $name 👋';
  }
}
