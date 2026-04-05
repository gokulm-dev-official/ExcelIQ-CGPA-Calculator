import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/providers/auth_provider.dart';

class ArrearsScreen extends ConsumerWidget {
  const ArrearsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arrears = ref.watch(arrearsProvider);
    final cgpa = ref.watch(cgpaProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Arrear Tracker', style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: arrears.isEmpty
          ? _buildNoArrears()
          : ListView(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              children: [
                _buildSummaryCard(arrears.length, cgpa),
                const SizedBox(height: 16),
                ...arrears.map((arrear) => _buildArrearCard(arrear)),
                const SizedBox(height: 24),
                _buildMotivationalCard(arrears.length),
              ],
            ),
    );
  }

  Widget _buildNoArrears() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'No Arrears!',
            style: GoogleFonts.sora(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Amazing! You have a clean academic record',
            style: GoogleFonts.dmSans(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(int count, double cgpa) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderColor: AppColors.error.withOpacity(0.3),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppColors.error.withOpacity(0.15),
            ),
            child: Center(
              child: Text(
                '$count',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Arrears',
                  style: GoogleFonts.sora(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Current CGPA: ${cgpa.toStringAsFixed(2)}',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArrearCard(Map<String, dynamic> arrear) {
    final sub = arrear['subject'];
    final semester = arrear['semester'];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.error.withOpacity(0.1),
              ),
              child: Center(
                child: Text(
                  sub.grade,
                  style: GoogleFonts.spaceMono(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sub.name,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Semester $semester · ${sub.credits} credits',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: AppColors.warning.withOpacity(0.15),
              ),
              child: Text(
                'Pending',
                style: GoogleFonts.dmSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warning,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMotivationalCard(int count) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            AppColors.secondary.withOpacity(0.1),
            AppColors.accent.withOpacity(0.05),
          ],
        ),
        border: Border.all(color: AppColors.secondary.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Text('💪', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Clear $count arrear${count > 1 ? "s" : ""} to unlock a higher CGPA. You can do it!',
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: AppColors.textPrimary.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
