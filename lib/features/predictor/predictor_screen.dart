import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/constants/grade_system.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../core/utils/gpa_calculator.dart';

class PredictorScreen extends ConsumerStatefulWidget {
  const PredictorScreen({super.key});

  @override
  ConsumerState<PredictorScreen> createState() => _PredictorScreenState();
}

class _PredictorScreenState extends ConsumerState<PredictorScreen> {
  final Map<int, double> _predictions = {}; // semNumber -> predicted GPA
  double _targetCGPA = 8.0;

  @override
  Widget build(BuildContext context) {
    final semesters = ref.watch(semestersProvider);
    final analytics = ref.watch(analyticsProvider);
    final user = ref.watch(userProfileProvider);
    final totalSems = user?.totalSemesters ?? 8;
    final completedSems = semesters.length;
    final remainingSems = totalSems - completedSems;

    // Calculate predicted CGPA
    double predictedCGPA = analytics.cgpa;
    if (_predictions.isNotEmpty) {
      double totalPoints = 0;
      double totalCredits = 0;

      for (final sem in semesters) {
        for (final sub in sem.subjects) {
          if (sub.isPassing) {
            totalPoints += sub.credits * sub.gradePoint;
            totalCredits += sub.credits;
          }
        }
      }

      for (final entry in _predictions.entries) {
        totalPoints += entry.value * 24;
        totalCredits += 24;
      }

      if (totalCredits > 0) {
        predictedCGPA =
            double.parse((totalPoints / totalCredits).toStringAsFixed(2));
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('CGPA Predictor',
            style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          // Before / After comparison
          _buildComparisonCard(analytics.cgpa, predictedCGPA),
          const SizedBox(height: 24),

          // Remaining semester sliders
          Text(
            'Predict Future Semesters',
            style: GoogleFonts.sora(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          ...List.generate(remainingSems, (index) {
            final semNum = completedSems + index + 1;
            return _buildSemesterSlider(semNum);
          }),

          const SizedBox(height: 24),

          // Scenarios
          _buildScenariosCard(semesters, remainingSems, analytics.cgpa),

          const SizedBox(height: 24),

          // Target CGPA
          _buildTargetCard(semesters, remainingSems),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildComparisonCard(double currentCGPA, double predictedCGPA) {
    final diff = predictedCGPA - currentCGPA;
    final isImprovement = diff > 0;

    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Current',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentCGPA.toStringAsFixed(2),
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cgpaColor(currentCGPA),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Icon(
                    Icons.arrow_forward,
                    color: AppColors.secondary,
                  ),
                  if (diff != 0)
                    Text(
                      '${isImprovement ? "+" : ""}${diff.toStringAsFixed(2)}',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 12,
                        color: isImprovement ? AppColors.success : AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Predicted',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      predictedCGPA.toStringAsFixed(2),
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cgpaColor(predictedCGPA),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSemesterSlider(int semNum) {
    final gpa = _predictions[semNum] ?? 8.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Semester $semNum',
                  style: GoogleFonts.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  gpa.toStringAsFixed(1),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cgpaColor(gpa),
                  ),
                ),
              ],
            ),
            Slider(
              value: gpa,
              min: 0,
              max: 10,
              divisions: 20,
              activeColor: AppColors.cgpaColor(gpa),
              inactiveColor: AppColors.surface,
              onChanged: (value) {
                setState(() {
                  _predictions[semNum] = double.parse(value.toStringAsFixed(1));
                });
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0', style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.textMuted)),
                Text('10', style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.textMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScenariosCard(List semesters, int remaining, double currentCGPA) {
    double calculateScenario(double avgGPA) {
      double totalPoints = 0;
      double totalCredits = 0;
      for (final sem in semesters) {
        for (final sub in sem.subjects) {
          if (sub.isPassing) {
            totalPoints += sub.credits * sub.gradePoint;
            totalCredits += sub.credits;
          }
        }
      }
      totalPoints += avgGPA * 24 * remaining;
      totalCredits += 24 * remaining;
      if (totalCredits == 0) return 0;
      return double.parse((totalPoints / totalCredits).toStringAsFixed(2));
    }

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What-If Scenarios',
            style: GoogleFonts.sora(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildScenarioRow('🌟 Best Case (All O)', calculateScenario(10.0)),
          _buildScenarioRow('✅ All A+', calculateScenario(9.0)),
          _buildScenarioRow('📊 Current Pace', calculateScenario(currentCGPA)),
          _buildScenarioRow('⚠️ All B+', calculateScenario(7.0)),
          _buildScenarioRow('🔴 Worst Case (All C)', calculateScenario(5.0)),
        ],
      ),
    );
  }

  Widget _buildScenarioRow(String label, double cgpa) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            cgpa.toStringAsFixed(2),
            style: GoogleFonts.jetBrainsMono(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.cgpaColor(cgpa),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetCard(List semesters, int remaining) {
    final minGPA = GpaCalculator.minimumGPAForTarget(
      targetCGPA: _targetCGPA,
      currentSemesters: semesters.cast(),
      remainingSemesters: remaining,
      avgCreditsPerSem: 24,
    );

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Target CGPA Calculator',
            style: GoogleFonts.sora(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Target:',
                style: GoogleFonts.dmSans(color: AppColors.textMuted),
              ),
              const SizedBox(width: 12),
              ...['7.0', '7.5', '8.0', '8.5', '9.0'].map((t) {
                final val = double.parse(t);
                final isSelected = val == _targetCGPA;
                return GestureDetector(
                  onTap: () => setState(() => _targetCGPA = val),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: isSelected
                          ? AppColors.secondary.withOpacity(0.15)
                          : AppColors.surface,
                      border: Border.all(
                        color: isSelected ? AppColors.secondary : AppColors.glassBorder,
                      ),
                    ),
                    child: Text(
                      t,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? AppColors.secondary : AppColors.textMuted,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: (minGPA <= 10 && minGPA > 0)
                  ? AppColors.secondary.withOpacity(0.1)
                  : AppColors.error.withOpacity(0.1),
            ),
            child: Row(
              children: [
                Icon(
                  (minGPA <= 10 && minGPA > 0) ? Icons.track_changes : Icons.error_outline,
                  color: (minGPA <= 10 && minGPA > 0) ? AppColors.secondary : AppColors.error,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    (minGPA <= 10 && minGPA > 0)
                        ? 'You need avg GPA of ${minGPA.toStringAsFixed(1)} in remaining $remaining semesters'
                        : 'Target $_targetCGPA may not be achievable',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
