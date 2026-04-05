import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../shared/widgets/glass_card.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final List<_AttendanceEntry> _entries = [
    _AttendanceEntry('Engineering Mathematics', 42, 48),
    _AttendanceEntry('Data Structures', 44, 48),
    _AttendanceEntry('Operating Systems', 38, 48),
    _AttendanceEntry('Database Management', 40, 48),
    _AttendanceEntry('Computer Networks', 35, 48),
    _AttendanceEntry('OS Lab', 22, 24),
    _AttendanceEntry('DBMS Lab', 24, 24),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Attendance Tracker', style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          // Overall summary
          _buildOverallCard(),
          const SizedBox(height: 16),

          // Per subject
          ...List.generate(_entries.length, (index) {
            return _buildSubjectAttendance(_entries[index]);
          }),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildOverallCard() {
    final totalPresent = _entries.fold(0, (sum, e) => sum + e.present);
    final totalClasses = _entries.fold(0, (sum, e) => sum + e.total);
    final overallPct = totalClasses > 0 ? (totalPresent / totalClasses * 100) : 0.0;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: overallPct / 100,
                  strokeWidth: 8,
                  backgroundColor: AppColors.surface,
                  color: overallPct >= 75 ? AppColors.success : AppColors.error,
                ),
                Text(
                  '${overallPct.toStringAsFixed(0)}%',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: overallPct >= 75 ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overall Attendance',
                  style: GoogleFonts.sora(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '$totalPresent / $totalClasses classes attended',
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

  Widget _buildSubjectAttendance(_AttendanceEntry entry) {
    final pct = entry.total > 0 ? (entry.present / entry.total * 100) : 0.0;
    final isLow = pct < 75;
    final canMiss = ((entry.present - 0.75 * entry.total) / 0.75).floor();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        borderColor: isLow ? AppColors.error.withOpacity(0.3) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    entry.subject,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '${pct.toStringAsFixed(0)}%',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isLow ? AppColors.error : AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct / 100,
                backgroundColor: AppColors.surface,
                color: isLow ? AppColors.error : AppColors.success,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${entry.present} / ${entry.total} classes',
                  style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted),
                ),
                if (canMiss > 0)
                  Text(
                    'Can miss $canMiss more',
                    style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.success),
                  )
                else if (isLow)
                  Text(
                    '⚠️ Below 75%',
                    style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.error),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildActionButton('Present', AppColors.success, () {
                  setState(() {
                    entry.present++;
                    entry.total++;
                  });
                }),
                const SizedBox(width: 8),
                _buildActionButton('Absent', AppColors.error, () {
                  setState(() {
                    entry.total++;
                  });
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: color.withOpacity(0.15),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _AttendanceEntry {
  final String subject;
  int present;
  int total;

  _AttendanceEntry(this.subject, this.present, this.total);
}
