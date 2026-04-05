class SubjectModel {
  final String id;
  final String name;
  final String? code;
  final int credits;
  final String grade;
  final double gradePoint;
  final bool isArrear;
  final String category;
  final int semNumber;

  SubjectModel({
    required this.id,
    required this.name,
    this.code,
    required this.credits,
    required this.grade,
    required this.gradePoint,
    this.isArrear = false,
    this.category = 'Core',
    required this.semNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'credits': credits,
      'grade': grade,
      'gradePoint': gradePoint,
      'isArrear': isArrear,
      'category': category,
      'semNumber': semNumber,
    };
  }

  factory SubjectModel.fromMap(Map<String, dynamic> map) {
    return SubjectModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      code: map['code'],
      credits: map['credits'] ?? 0,
      grade: map['grade'] ?? 'U',
      gradePoint: (map['gradePoint'] ?? 0).toDouble(),
      isArrear: map['isArrear'] ?? false,
      category: map['category'] ?? 'Core',
      semNumber: map['semNumber'] ?? 1,
    );
  }

  SubjectModel copyWith({
    String? id,
    String? name,
    String? code,
    int? credits,
    String? grade,
    double? gradePoint,
    bool? isArrear,
    String? category,
    int? semNumber,
  }) {
    return SubjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      credits: credits ?? this.credits,
      grade: grade ?? this.grade,
      gradePoint: gradePoint ?? this.gradePoint,
      isArrear: isArrear ?? this.isArrear,
      category: category ?? this.category,
      semNumber: semNumber ?? this.semNumber,
    );
  }

  bool get isPassing => !['U', 'SA', 'AB'].contains(grade);

  double get weightedPoint => isPassing ? credits * gradePoint : 0;
}
