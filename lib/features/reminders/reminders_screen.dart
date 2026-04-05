import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../shared/widgets/glass_card.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final List<_Reminder> _reminders = [
    _Reminder('Data Structures Exam', DateTime.now().add(const Duration(days: 5)), AppColors.error),
    _Reminder('OS Assignment Due', DateTime.now().add(const Duration(days: 2)), AppColors.error),
    _Reminder('DBMS Lab Internal', DateTime.now().add(const Duration(days: 12)), AppColors.warning),
    _Reminder('Computer Networks Exam', DateTime.now().add(const Duration(days: 20)), AppColors.success),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Exam Reminders', style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addReminder,
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.add, color: AppColors.primary),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          ..._reminders.map((reminder) => _buildReminderCard(reminder)),
          if (_reminders.isEmpty)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 100),
                  Icon(Icons.event_note, size: 64, color: AppColors.textMuted.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text(
                    'No reminders set',
                    style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(_Reminder reminder) {
    final daysLeft = reminder.date.difference(DateTime.now()).inDays;
    final hoursLeft = reminder.date.difference(DateTime.now()).inHours;
    final urgencyColor = daysLeft <= 2
        ? AppColors.error
        : daysLeft <= 7
            ? AppColors.warning
            : AppColors.success;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        borderRadius: 18,
        borderColor: urgencyColor.withOpacity(0.3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    reminder.subject,
                    style: GoogleFonts.sora(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: urgencyColor.withOpacity(0.15),
                  ),
                  child: Text(
                    daysLeft > 0 ? '$daysLeft days' : '${hoursLeft}h left',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: urgencyColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  '${reminder.date.day}/${reminder.date.month}/${reminder.date.year}',
                  style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(width: 16),
                Icon(Icons.book_outlined, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  '$daysLeft study days remaining',
                  style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (1 - daysLeft / 30).clamp(0, 1).toDouble(),
                backgroundColor: AppColors.surface,
                color: urgencyColor,
                minHeight: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addReminder() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    ).then((date) {
      if (date != null) {
        setState(() {
          _reminders.add(_Reminder('New Exam', date, AppColors.warning));
        });
      }
    });
  }
}

class _Reminder {
  final String subject;
  final DateTime date;
  final Color color;

  _Reminder(this.subject, this.date, this.color);
}
