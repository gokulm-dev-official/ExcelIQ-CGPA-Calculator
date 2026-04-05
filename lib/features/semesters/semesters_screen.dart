import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gpa_ring.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../models/semester_model.dart';
import '../../../models/subject_model.dart';

class SemestersScreen extends ConsumerWidget {
  const SemestersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semesters = ref.watch(semestersProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Semesters', style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            onPressed: () => context.push('/manual-entry'),
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Semester',
          ),
          IconButton(
            onPressed: () => context.push('/ocr-upload'),
            icon: const Icon(Icons.document_scanner_outlined),
            tooltip: 'Upload Result',
          ),
        ],
      ),
      body: semesters.isEmpty
          ? _buildEmptyState(context)
          : PageView.builder(
              itemCount: semesters.length,
              controller: PageController(viewportFraction: 0.88),
              itemBuilder: (context, index) {
                final sem = semesters[index];
                return _buildSemesterCard(context, ref, sem);
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school_outlined, size: 64, color: AppColors.textMuted.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'No semesters added yet',
            style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          Text(
            'Add results manually or upload a photo',
            style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.textMuted.withOpacity(0.7)),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => context.push('/manual-entry'),
                icon: const Icon(Icons.edit_note, size: 18),
                label: const Text('Manual Entry'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () => context.push('/ocr-upload'),
                icon: const Icon(Icons.document_scanner, size: 18),
                label: const Text('Upload'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  side: BorderSide(color: AppColors.secondary.withOpacity(0.3)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSemesterCard(BuildContext context, WidgetRef ref, SemesterModel sem) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Semester ${sem.semNumber}',
                      style: GoogleFonts.sora(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (sem.academicYear != null)
                      Text(
                        sem.academicYear!,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: _badgeColor(sem.performanceBadge).withOpacity(0.15),
                  ),
                  child: Text(
                    sem.performanceBadge,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _badgeColor(sem.performanceBadge),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            GpaRing(
              gpa: sem.gpa,
              size: 140,
              strokeWidth: 12,
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    sem.gpa.toStringAsFixed(2),
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cgpaColor(sem.gpa),
                    ),
                  ),
                  Text(
                    'GPA',
                    style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStatItem('Subjects', '${sem.subjectCount}', Icons.book_outlined),
                const SizedBox(width: 24),
                _buildStatItem('Credits', '${sem.totalCredits}', Icons.school_outlined),
                if (sem.arrearCount > 0) ...[
                  const SizedBox(width: 24),
                  _buildStatItem('Arrears', '${sem.arrearCount}', Icons.warning_amber, color: AppColors.error),
                ],
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: sem.subjects.length,
                itemBuilder: (context, index) {
                  final sub = sem.subjects[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.surface.withOpacity(0.5),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sub.name,
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (sub.code != null)
                                Text(
                                  sub.code!,
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '${sub.credits}cr',
                          style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: AppColors.gradeColor(sub.grade).withOpacity(0.15),
                          ),
                          child: Text(
                            sub.grade,
                            style: GoogleFonts.spaceMono(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.gradeColor(sub.grade),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Edit: navigate to manual entry pre-filled with this semester's subjects
                      context.push('/manual-entry', extra: sem.subjects);
                    },
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      side: BorderSide(color: AppColors.secondary.withOpacity(0.3)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmDelete(context, ref, sem.semNumber),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Delete'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, int semNumber) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Semester $semNumber?',
            style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        content: Text(
          'This action cannot be undone. All subjects and grades for this semester will be permanently deleted.',
          style: GoogleFonts.dmSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(semestersProvider.notifier).deleteSemester(semNumber);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Semester $semNumber deleted'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, {Color? color}) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color ?? AppColors.secondary),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color ?? AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Color _badgeColor(String badge) {
    switch (badge) {
      case 'Excellent':
        return AppColors.gold;
      case 'Very Good':
        return AppColors.success;
      case 'Good':
        return AppColors.secondary;
      case 'Average':
        return AppColors.warning;
      default:
        return AppColors.error;
    }
  }
}
