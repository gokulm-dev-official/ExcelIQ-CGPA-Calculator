import 'subject_model.dart';

class SemesterModel {
  final String id;
  final int semNumber;
  final double gpa;
  final int totalCredits;
  final bool isArrear;
  final List<SubjectModel> subjects;
  final String? academicYear;
  final bool isCompleted;
  final DateTime? updatedAt;

  SemesterModel({
    required this.id,
    required this.semNumber,
    this.gpa = 0.0,
    this.totalCredits = 0,
    this.isArrear = false,
    this.subjects = const [],
    this.academicYear,
    this.isCompleted = false,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'semNumber': semNumber,
      'gpa': gpa,
      'totalCredits': totalCredits,
      'isArrear': isArrear,
      'subjects': subjects.map((s) => s.toMap()).toList(),
      'academicYear': academicYear,
      'isCompleted': isCompleted,
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory SemesterModel.fromMap(Map<String, dynamic> map) {
    return SemesterModel(
      id: map['id'] ?? '',
      semNumber: map['semNumber'] ?? 1,
      gpa: (map['gpa'] ?? 0).toDouble(),
      totalCredits: map['totalCredits'] ?? 0,
      isArrear: map['isArrear'] ?? false,
      subjects: (map['subjects'] as List<dynamic>?)
              ?.map((s) => SubjectModel.fromMap(s as Map<String, dynamic>))
              .toList() ??
          [],
      academicYear: map['academicYear'],
      isCompleted: map['isCompleted'] ?? false,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : null,
    );
  }

  SemesterModel copyWith({
    String? id,
    int? semNumber,
    double? gpa,
    int? totalCredits,
    bool? isArrear,
    List<SubjectModel>? subjects,
    String? academicYear,
    bool? isCompleted,
    DateTime? updatedAt,
  }) {
    return SemesterModel(
      id: id ?? this.id,
      semNumber: semNumber ?? this.semNumber,
      gpa: gpa ?? this.gpa,
      totalCredits: totalCredits ?? this.totalCredits,
      isArrear: isArrear ?? this.isArrear,
      subjects: subjects ?? this.subjects,
      academicYear: academicYear ?? this.academicYear,
      isCompleted: isCompleted ?? this.isCompleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get passedCredits =>
      subjects.where((s) => s.isPassing).fold(0, (sum, s) => sum + s.credits);

  int get arrearCount => subjects.where((s) => !s.isPassing).length;

  String get performanceBadge {
    if (gpa >= 9.0) return 'Excellent';
    if (gpa >= 8.0) return 'Very Good';
    if (gpa >= 7.0) return 'Good';
    if (gpa >= 6.0) return 'Average';
    return 'Needs Improvement';
  }

  int get subjectCount => subjects.length;

  /// Create an empty semester
  factory SemesterModel.empty(int semNumber) {
    return SemesterModel(
      id: 'sem_$semNumber',
      semNumber: semNumber,
    );
  }
}
