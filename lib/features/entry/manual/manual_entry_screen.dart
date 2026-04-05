import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/constants/grade_system.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../models/semester_model.dart';
import '../../../models/subject_model.dart';
import '../../../services/hive_service.dart';

class ManualEntryScreen extends ConsumerStatefulWidget {
  final List<SubjectModel>? initialSubjects;
  const ManualEntryScreen({super.key, this.initialSubjects});

  @override
  ConsumerState<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends ConsumerState<ManualEntryScreen> {
  int _selectedSem = 1;
  final List<_SubjectEntry> _subjects = [];
  bool _isSaving = false;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    if (widget.initialSubjects != null && widget.initialSubjects!.isNotEmpty) {
      for (final sub in widget.initialSubjects!) {
        _subjects.add(_SubjectEntry(
          id: sub.id,
          nameController: TextEditingController(text: sub.name),
          codeController: TextEditingController(text: sub.code),
          credits: sub.credits,
          grade: sub.grade,
          isArrear: sub.isArrear,
          category: sub.category,
        ));
      }
    } else {
      _addEmptySubject();
    }
  }

  void _addEmptySubject() {
    setState(() {
      _subjects.add(_SubjectEntry(
        id: _uuid.v4(),
        nameController: TextEditingController(),
        codeController: TextEditingController(),
      ));
    });
  }

  @override
  void dispose() {
    for (var entry in _subjects) {
      entry.nameController.dispose();
      entry.codeController.dispose();
    }
    super.dispose();
  }

  void _removeSubject(int index) {
    HapticFeedback.heavyImpact();
    setState(() {
      _subjects[index].nameController.dispose();
      _subjects[index].codeController.dispose();
      _subjects.removeAt(index);
    });
  }

  double _calculateLiveGPA() {
    double totalPoints = 0;
    int totalCredits = 0;

    for (final subject in _subjects) {
      if (subject.nameController.text.isNotEmpty &&
          GradeSystem.isPassing(subject.grade)) {
        final gp = GradeSystem.getGradePoint(
          subject.grade,
          ref.read(userProfileProvider)?.regulation ?? '2020(R)',
        );
        totalPoints += subject.credits * gp;
        totalCredits += subject.credits;
      }
    }

    if (totalCredits == 0) return 0.0;
    return totalPoints / totalCredits;
  }

  int _totalCredits() {
    return _subjects.fold(0, (sum, s) => sum + s.credits);
  }

  List<String> _getWarnings() {
    final warnings = <String>[];
    final names = <String>[];

    for (final subject in _subjects) {
      final name = subject.nameController.text.trim();
      if (name.isNotEmpty) {
        if (names.contains(name.toLowerCase())) {
          warnings.add('⚠️ Duplicate subject name: $name');
        }
        names.add(name.toLowerCase());
      }
      if (subject.credits == 0) {
        warnings.add('⚠️ Subject "${name.isEmpty ? "Unnamed" : name}" has 0 credits');
      }
    }

    return warnings;
  }

  void _saveSemester() async {
    final validSubjects = _subjects
        .where((s) => s.nameController.text.trim().isNotEmpty)
        .toList();

    if (validSubjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one subject')),
      );
      return;
    }

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    final regulation = ref.read(userProfileProvider)?.regulation ?? '2020(R)';

    final subjects = validSubjects.map((s) {
      final gradePoint = GradeSystem.getGradePoint(s.grade, regulation);
      return SubjectModel(
        id: s.id,
        name: s.nameController.text.trim(),
        code: s.codeController.text.trim().isNotEmpty
            ? s.codeController.text.trim()
            : null,
        credits: s.credits,
        grade: s.grade,
        gradePoint: gradePoint,
        isArrear: s.isArrear,
        category: s.category,
        semNumber: _selectedSem,
      );
    }).toList();

    final semester = SemesterModel(
      id: 'sem_$_selectedSem',
      semNumber: _selectedSem,
      subjects: subjects,
      isCompleted: true,
      updatedAt: DateTime.now(),
    );

    await ref.read(semestersProvider.notifier).saveSemester(semester);

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Semester $_selectedSem saved! GPA: ${_calculateLiveGPA().toStringAsFixed(2)}'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }


  @override
  Widget build(BuildContext context) {
    final semesters = ref.watch(semestersProvider);
    final gpa = _calculateLiveGPA();
    final warnings = _getWarnings();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Manual Entry', style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: Column(
        children: [
          // Semester tabs
          _buildSemesterTabs(semesters),

          // Subject list
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...List.generate(_subjects.length, (index) {
                  return _buildSubjectRow(index);
                }),
                const SizedBox(height: 12),
                // Add subject button
                OutlinedButton.icon(
                  onPressed: _addEmptySubject,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Subject'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: BorderSide(color: AppColors.secondary.withOpacity(0.3)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                // Warnings
                if (warnings.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ...warnings.map((w) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          w,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: AppColors.warning,
                          ),
                        ),
                      )),
                ],
                const SizedBox(height: 80),
              ],
            ),
          ),

          // Bottom bar: live GPA
          _buildBottomBar(gpa),
        ],
      ),
    );
  }

  Widget _buildSemesterTabs(List<SemesterModel> semesters) {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AppConstants.maxSemesters,
        itemBuilder: (context, index) {
          final semNum = index + 1;
          final isActive = semNum == _selectedSem;
          final existingSem = semesters.cast<SemesterModel?>().firstWhere(
                (s) => s?.semNumber == semNum,
                orElse: () => null,
              );

          return GestureDetector(
            onTap: () => setState(() => _selectedSem = semNum),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isActive
                    ? AppColors.secondary
                    : AppColors.surface.withOpacity(0.5),
                border: Border.all(
                  color: isActive ? AppColors.secondary : AppColors.glassBorder,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'S$semNum',
                      style: GoogleFonts.sora(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isActive ? AppColors.primary : AppColors.textMuted,
                      ),
                    ),
                    if (existingSem != null)
                      Text(
                        existingSem.gpa.toStringAsFixed(1),
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 9,
                          color: isActive
                              ? AppColors.primary.withOpacity(0.7)
                              : AppColors.textMuted.withOpacity(0.6),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubjectRow(int index) {
    final subject = _subjects[index];

    return Dismissible(
      key: Key(subject.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _removeSubject(index),
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.2),
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: AppColors.error),
      ),
      child: GlassCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        borderRadius: 18,
        child: Column(
          children: [
            Row(
              children: [
                // Subject number
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.secondary.withOpacity(0.1),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 12,
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: subject.nameController,
                    style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Subject Name',
                      hintStyle: GoogleFonts.dmSans(color: AppColors.textMuted.withOpacity(0.5)),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 70,
                  child: TextField(
                    controller: subject.codeController,
                    style: GoogleFonts.spaceMono(
                        color: AppColors.textMuted, fontSize: 11),
                    decoration: InputDecoration(
                      hintText: 'Code',
                      hintStyle: GoogleFonts.spaceMono(
                          color: AppColors.textMuted.withOpacity(0.3), fontSize: 11),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Category chip
                Expanded(
                  child: _buildCategoryChip(subject),
                ),
                const SizedBox(width: 8),
                // Credits stepper
                _buildCreditsStepper(subject),
                const SizedBox(width: 12),
                // Grade dropdown
                _buildGradeDropdown(subject),
              ],
            ),
            if (subject.isArrear)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.replay, size: 14, color: AppColors.warning),
                    const SizedBox(width: 4),
                    Text(
                      'Re-attempt',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(_SubjectEntry subject) {
    return GestureDetector(
      onTap: () {
        final cats = AppConstants.subjectCategories;
        final currentIndex = cats.indexOf(subject.category);
        setState(() {
          subject.category = cats[(currentIndex + 1) % cats.length];
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppColors.accent.withOpacity(0.1),
          border: Border.all(color: AppColors.accent.withOpacity(0.2)),
        ),
        child: Text(
          subject.category,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            color: AppColors.accent,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildCreditsStepper(_SubjectEntry subject) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.surface,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              if (subject.credits > 1) {
                setState(() => subject.credits--);
              }
            },
            child: const Icon(Icons.remove, size: 14, color: AppColors.textMuted),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '${subject.credits}',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              if (subject.credits < 5) {
                setState(() => subject.credits++);
              }
            },
            child: const Icon(Icons.add, size: 14, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildGradeDropdown(_SubjectEntry subject) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.gradeColor(subject.grade).withOpacity(0.1),
        border: Border.all(
          color: AppColors.gradeColor(subject.grade).withOpacity(0.3),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: subject.grade,
          dropdownColor: AppColors.surface,
          isDense: true,
          items: GradeSystem.allGrades.map((g) {
            return DropdownMenuItem(
              value: g,
              child: Text(
                g,
                style: GoogleFonts.spaceMono(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gradeColor(g),
                ),
              ),
            );
          }).toList(),
          onChanged: (v) {
            setState(() {
              subject.grade = v!;
              subject.isArrear = !GradeSystem.isPassing(v);
            });
          },
        ),
      ),
    );
  }

  Widget _buildBottomBar(double gpa) {
    final hasValidSubjects =
        _subjects.any((s) => s.nameController.text.trim().isNotEmpty);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: AppColors.glassBorder, width: 1),
        ),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'GPA',
                style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted),
              ),
              Text(
                gpa.toStringAsFixed(2),
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cgpaColor(gpa),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Credits',
                style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted),
              ),
              Text(
                '${_totalCredits()}',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: hasValidSubjects && !_isSaving ? _saveSemester : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  )
                : Text(
                    'Save',
                    style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SubjectEntry {
  final String id;
  final TextEditingController nameController;
  final TextEditingController codeController;
  int credits;
  String grade;
  bool isArrear;
  String category;

  _SubjectEntry({
    required this.id,
    required this.nameController,
    required this.codeController,
    this.credits = 3,
    this.grade = 'A',
    this.isArrear = false,
    this.category = 'Core',
  });
}
