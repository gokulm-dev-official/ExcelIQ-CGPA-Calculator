/// Parses raw OCR text from Excel Engineering College result sheets
/// into structured semester and subject data.
class ResultParser {
  ResultParser._();

  /// Main parse entry point
  static ParsedResult parse(String rawText) {
    // Normalize text
    final text = _normalize(rawText);
    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();

    final semesters = <int, List<ParsedSubject>>{};
    int currentSem = 1;
    int semCounter = 0;

    for (final line in lines) {
      // 1. Detect semester headers
      final semHeader = _detectSemesterHeader(line);
      if (semHeader != null) {
        semCounter++;
        currentSem = semCounter;
        semesters.putIfAbsent(currentSem, () => []);
        continue;
      }

      // 2. Try to parse as a subject row
      final subject = _parseSubjectLine(line, currentSem);
      if (subject != null) {
        semesters.putIfAbsent(currentSem, () => []).add(subject);
      }
    }

    // If no semester headers found but subjects were found, put all in sem 1
    if (semCounter == 0 && semesters.containsKey(1)) {
      // Already in sem 1 by default
    }

    return ParsedResult(semesters: semesters);
  }

  /// Normalize OCR text for better parsing
  static String _normalize(String text) {
    // Fix common OCR errors
    var normalized = text
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ') // collapse spaces
        .replaceAll('|', ' ') // table borders
        .replaceAll(RegExp(r'[—–]'), '-'); // dashes

    // Fix common grade OCR errors
    normalized = normalized
        .replaceAll(RegExp(r'\bAt\b'), 'A+')
        .replaceAll(RegExp(r'\bBt\b'), 'B+')
        .replaceAll(RegExp(r'\b0\b(?=\s+\d+\.\d+\s+PASS)', caseSensitive: false), 'O'); // 0 → O grade

    return normalized;
  }

  /// Detect semester header lines
  static int? _detectSemesterHeader(String line) {
    final upperLine = line.toUpperCase();

    // Pattern: "RESULT PUBLICATION" + year + ODD/EVEN + SEMESTER
    if (upperLine.contains('SEMESTER') &&
        (upperLine.contains('RESULT') || upperLine.contains('PUBLICATION'))) {
      return 1; // marker that this IS a header
    }

    // Pattern: "SEM 1", "SEMESTER 2", "SEM-3"
    final semMatch = RegExp(r'SEM(?:ESTER)?\s*[-:]?\s*(\d)', caseSensitive: false).firstMatch(line);
    if (semMatch != null) {
      return int.tryParse(semMatch.group(1)!);
    }

    return null;
  }

  /// Parse a single line into a subject
  static ParsedSubject? _parseSubjectLine(String line, int defaultSem) {
    // Strategy 1: Full row regex
    // Pattern: [optional sno] [code] [name] [credits] [grade] [gp] [result]
    final fullMatch = RegExp(
      r'(?:\d+\s+)?'                           // optional S.No
      r'(\d{2}[A-Za-z]{2,4}\d{2,4})\s+'       // subject code (23MA202)
      r'(.+?)\s+'                               // subject name (non-greedy)
      r'(\d)\s+'                                // credits (single digit)
      r'(O|A\+|A|B\+|B|C|U|SA|AB)\s+'         // grade
      r'(\d{1,2}\.?\d{0,2})\s*'               // grade point
      r'(PASS|FAIL)?',                          // result (optional)
      caseSensitive: false,
    ).firstMatch(line);

    if (fullMatch != null) {
      final code = fullMatch.group(1)!.toUpperCase();
      var name = fullMatch.group(2)!.trim();
      final credits = int.tryParse(fullMatch.group(3)!) ?? 3;
      final grade = _normalizeGrade(fullMatch.group(4)!);
      final gp = double.tryParse(fullMatch.group(5)!) ?? _gradeToGP(grade);
      final result = fullMatch.group(6)?.toUpperCase() ?? (grade != 'U' && grade != 'SA' && grade != 'AB' ? 'PASS' : 'FAIL');

      // Clean subject name
      name = _cleanSubjectName(name);
      if (name.isEmpty) return null;

      return ParsedSubject(
        code: code,
        name: name,
        credits: credits,
        grade: grade,
        gradePoint: gp,
        result: result,
        semNumber: defaultSem,
        confidence: 0.9,
      );
    }

    // Strategy 2: Detect by subject code + grade separately
    final codeMatch = RegExp(r'\b(\d{2}[A-Za-z]{2,4}\d{2,4})\b').firstMatch(line);
    final gradeMatch = RegExp(r'\b(O|A\+|A|B\+|B|C|U|SA|AB)\b').firstMatch(line);
    final gpMatch = RegExp(r'\b(\d{1,2}\.\d{1,2})\b').firstMatch(line);
    final creditMatch = RegExp(r'\b([0-5])\b').firstMatch(line);

    if (codeMatch != null && gradeMatch != null) {
      final code = codeMatch.group(1)!.toUpperCase();
      final grade = _normalizeGrade(gradeMatch.group(1)!);
      final gp = gpMatch != null
          ? (double.tryParse(gpMatch.group(1)!) ?? _gradeToGP(grade))
          : _gradeToGP(grade);

      // Extract name: text between code and first numeric/grade token
      var name = '';
      final codeEnd = codeMatch.end;
      final gradeStart = gradeMatch.start;
      if (codeEnd < gradeStart) {
        name = line.substring(codeEnd, gradeStart).trim();
        // Remove trailing numbers (credits that got included)
        name = name.replaceAll(RegExp(r'\s+\d+\s*$'), '').trim();
      }

      if (name.isEmpty) name = 'Subject $code';

      // Credits: try to find a single digit near the grade
      int credits = 3; // default
      if (creditMatch != null) {
        final candidateCredit = int.tryParse(creditMatch.group(1)!) ?? 3;
        // Only use if it's between code and grade
        if (creditMatch.start > codeMatch.end && creditMatch.start < gradeMatch.start) {
          credits = candidateCredit;
        } else if (candidateCredit >= 0 && candidateCredit <= 5) {
          credits = candidateCredit;
        }
      }

      return ParsedSubject(
        code: code,
        name: _cleanSubjectName(name),
        credits: credits,
        grade: grade,
        gradePoint: gp,
        result: ['U', 'SA', 'AB'].contains(grade) ? 'FAIL' : 'PASS',
        semNumber: defaultSem,
        confidence: 0.6,
      );
    }

    return null;
  }

  static String _normalizeGrade(String grade) {
    final g = grade.toUpperCase().trim();
    // Fix common OCR misreads
    if (g == '0') return 'O';
    if (g == 'AT' || g == 'A +') return 'A+';
    if (g == 'BT' || g == 'B +') return 'B+';
    return g;
  }

  static double _gradeToGP(String grade) {
    const map = {
      'O': 10.0,
      'A+': 9.0,
      'A': 8.0,
      'B+': 7.0,
      'B': 6.0,
      'C': 5.0,
      'U': 0.0,
      'SA': 0.0,
      'AB': 0.0,
    };
    return map[grade] ?? 0.0;
  }

  static String _cleanSubjectName(String name) {
    // Remove leading/trailing junk
    name = name
        .replaceAll(RegExp(r'^[\d\s.,:;]+'), '') // leading numbers/punctuation
        .replaceAll(RegExp(r'[\d\s.,:;]+$'), '') // trailing numbers/punctuation
        .replaceAll(RegExp(r'\s+'), ' ')          // collapse spaces
        .trim();

    // Capitalize words
    if (name.length > 2) {
      name = name.split(' ').map((w) {
        if (w.isEmpty) return w;
        if (['and', 'for', 'in', 'of', 'the', 'to', 'a', 'an'].contains(w.toLowerCase())) {
          return w.toLowerCase();
        }
        return w[0].toUpperCase() + w.substring(1).toLowerCase();
      }).join(' ');
      // Capitalize first word always
      name = name[0].toUpperCase() + name.substring(1);
    }

    return name;
  }
}

/// Parsed result containing all detected semesters
class ParsedResult {
  final Map<int, List<ParsedSubject>> semesters;

  ParsedResult({required this.semesters});

  int get totalSubjects => semesters.values.fold(0, (s, list) => s + list.length);
  int get semesterCount => semesters.length;
  bool get isEmpty => semesters.isEmpty || totalSubjects == 0;

  List<int> get semesterNumbers {
    final keys = semesters.keys.toList()..sort();
    return keys;
  }
}

/// A single parsed subject
class ParsedSubject {
  final String code;
  final String name;
  final int credits;
  final String grade;
  final double gradePoint;
  final String result;
  final int semNumber;
  final double confidence; // 0.0 to 1.0

  ParsedSubject({
    required this.code,
    required this.name,
    required this.credits,
    required this.grade,
    required this.gradePoint,
    required this.result,
    required this.semNumber,
    this.confidence = 0.5,
  });

  bool get isPassing => !['U', 'SA', 'AB'].contains(grade);
}
