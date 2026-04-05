class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String? photoURL;
  final String? regNo;
  final String? department;
  final String college;
  final int? admissionYear;
  final int currentSem;
  final String regulation;
  final String degreeType;
  final int totalSemesters;
  final DateTime createdAt;
  final DateTime lastLogin;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.photoURL,
    this.regNo,
    this.department,
    this.college = 'Excel Engineering College',
    this.admissionYear,
    this.currentSem = 1,
    this.regulation = '2020(R)',
    this.degreeType = 'B.E',
    this.totalSemesters = 8,
    DateTime? createdAt,
    DateTime? lastLogin,
  })  : createdAt = createdAt ?? DateTime.now(),
        lastLogin = lastLogin ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'photoURL': photoURL,
      'regNo': regNo,
      'department': department,
      'college': college,
      'admissionYear': admissionYear,
      'currentSem': currentSem,
      'regulation': regulation,
      'degreeType': degreeType,
      'totalSemesters': totalSemesters,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      photoURL: map['photoURL'],
      regNo: map['regNo'],
      department: map['department'],
      college: map['college'] ?? 'Excel Engineering College',
      admissionYear: map['admissionYear'],
      currentSem: map['currentSem'] ?? 1,
      regulation: map['regulation'] ?? '2020(R)',
      degreeType: map['degreeType'] ?? 'B.E',
      totalSemesters: map['totalSemesters'] ?? 8,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      lastLogin: map['lastLogin'] != null
          ? DateTime.parse(map['lastLogin'])
          : DateTime.now(),
    );
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? photoURL,
    String? regNo,
    String? department,
    String? college,
    int? admissionYear,
    int? currentSem,
    String? regulation,
    String? degreeType,
    int? totalSemesters,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoURL: photoURL ?? this.photoURL,
      regNo: regNo ?? this.regNo,
      department: department ?? this.department,
      college: college ?? this.college,
      admissionYear: admissionYear ?? this.admissionYear,
      currentSem: currentSem ?? this.currentSem,
      regulation: regulation ?? this.regulation,
      degreeType: degreeType ?? this.degreeType,
      totalSemesters: totalSemesters ?? this.totalSemesters,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  /// Guest user for demo mode
  factory UserModel.guest() {
    return UserModel(
      uid: 'guest',
      name: 'Guest User',
      email: 'guest@exceliq.app',
      college: 'Excel Engineering College',
      regulation: '2020(R)',
      currentSem: 4,
      department: 'Computer Science & Engineering (CSE)',
      admissionYear: 2022,
    );
  }
}
