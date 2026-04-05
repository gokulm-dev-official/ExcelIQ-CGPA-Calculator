import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gpa_ring.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/theme_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  bool _isFabExpanded = false;
  bool _isLoading = true;
  int _insightIndex = 0;

  late AnimationController _fabController;
  late AnimationController _countUpController;
  late Animation<double> _countUpAnimation;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _countUpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Simulate loading
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _isLoading = false);
        _countUpController.forward();
      }
    });

    // Rotate insights
    _startInsightRotation();
  }

  void _startInsightRotation() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 5));
      if (!mounted) return false;
      final insights = ref.read(insightsProvider);
      if (insights.isNotEmpty) {
        setState(() => _insightIndex = (_insightIndex + 1) % insights.length);
      }
      return mounted;
    });
  }

  @override
  void dispose() {
    _fabController.dispose();
    _countUpController.dispose();
    super.dispose();
  }

  void _toggleFab() {
    HapticFeedback.lightImpact();
    setState(() => _isFabExpanded = !_isFabExpanded);
    if (_isFabExpanded) {
      _fabController.forward();
    } else {
      _fabController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProfileProvider);
    final analytics = ref.watch(analyticsProvider);
    final semesters = ref.watch(semestersProvider);
    final insights = ref.watch(insightsProvider);

    _countUpAnimation = Tween<double>(begin: 0, end: analytics.cgpa).animate(
      CurvedAnimation(parent: _countUpController, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: _isLoading
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: ShimmerLoader.dashboardSkeleton(),
                  )
                : CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // Top bar
                      SliverToBoxAdapter(child: _buildTopBar(user?.name ?? 'Student')),

                      // Hero CGPA Card
                      SliverToBoxAdapter(
                        child: _buildHeroCGPACard(analytics.cgpa, semesters.length,
                            analytics.totalCreditsEarned),
                      ),

                      // Quick Stats
                      SliverToBoxAdapter(
                        child: _buildQuickStats(
                          analytics.totalCreditsEarned,
                          semesters.length,
                          analytics.bestSemesterGpa,
                          analytics.bestSemester,
                        ),
                      ),

                      // Smart Insight Banner
                      if (insights.isNotEmpty)
                        SliverToBoxAdapter(
                          child: _buildInsightBanner(insights),
                        ),

                      // Recent Activity
                      SliverToBoxAdapter(child: _buildRecentActivity(semesters)),

                      // Motivation Quote
                      SliverToBoxAdapter(child: _buildMotivationQuote()),

                      const SliverToBoxAdapter(child: SizedBox(height: 100)),
                    ],
                  ),
          ),

          // FAB
          _buildExpandableFab(),
        ],
      ),
    );
  }

  Widget _buildTopBar(String name) {
    final isDark = ref.watch(isDarkModeProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          // Logo
          Text(
            'ExcelIQ',
            style: GoogleFonts.sora(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.secondary,
            ),
          ),
          const Spacer(),
          // Theme toggle
          IconButton(
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: isDark ? AppColors.textMuted : AppColors.lightSecondaryText,
            ),
          ),
          // Notification
          Stack(
            children: [
              IconButton(
                onPressed: () => context.push('/notifications'),
                icon: Icon(
                  Icons.notifications_outlined,
                  color: isDark ? AppColors.textMuted : AppColors.lightSecondaryText,
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          // Profile
          GestureDetector(
            onTap: () => context.push('/settings'),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withOpacity(0.15),
                border: Border.all(
                  color: AppColors.secondary.withOpacity(0.3),
                ),
              ),
              child: const Icon(Icons.person, size: 18, color: AppColors.secondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCGPACard(double cgpa, int semCount, int credits) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: GlassCard(
        borderColor: AppColors.cgpaColor(cgpa).withOpacity(0.3),
        onTap: () => context.push('/analytics'),
        child: Column(
          children: [
            // Greeting
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppConstants.greeting(
                  ref.watch(userProfileProvider)?.name.split(' ').first ?? 'Student',
                ),
                style: GoogleFonts.dmSans(
                  fontSize: 16,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // GPA Ring with count-up
            AnimatedBuilder(
              animation: _countUpAnimation,
              builder: (context, child) {
                return GpaRing(
                  gpa: _countUpAnimation.value,
                  size: 180,
                  strokeWidth: 14,
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _countUpAnimation.value.toStringAsFixed(2),
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cgpaColor(cgpa),
                        ),
                      ),
                      Text(
                        'CGPA',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Based on $semCount semesters · $credits credits earned',
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'View full analytics',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward_ios, size: 10, color: AppColors.secondary),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(int credits, int semesters, double bestGpa, int bestSem) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('Credits', '$credits', Icons.school_outlined)),
          const SizedBox(width: 12),
          Expanded(child: _buildStatCard('Semesters', '$semesters', Icons.calendar_today_outlined)),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Best GPA',
              bestGpa > 0 ? bestGpa.toStringAsFixed(1) : '–',
              Icons.emoji_events_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      child: Column(
        children: [
          Icon(icon, color: AppColors.secondary, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightBanner(List<String> insights) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        borderColor: AppColors.secondary.withOpacity(0.2),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: Row(
            key: ValueKey(_insightIndex),
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.secondary.withOpacity(0.1),
                ),
                child: const Icon(Icons.lightbulb_outline, color: AppColors.secondary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  insights[_insightIndex % insights.length],
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivity(List semesters) {
    if (semesters.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.add_chart, size: 48, color: AppColors.textMuted.withOpacity(0.3)),
              const SizedBox(height: 12),
              Text(
                'No semesters yet',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add your first semester to get started',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  color: AppColors.textMuted.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => context.push('/manual-entry'),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Semester'),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Activity',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/semesters'),
                child: Text(
                  'View All',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...semesters.take(3).map((sem) => _buildActivityItem(sem)),
        ],
      ),
    );
  }

  Widget _buildActivityItem(dynamic sem) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        onTap: () {},
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.secondary.withOpacity(0.1),
              ),
              child: Center(
                child: Text(
                  'S${sem.semNumber}',
                  style: GoogleFonts.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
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
                    'Semester ${sem.semNumber}',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${sem.subjects.length} subjects · ${sem.totalCredits} credits',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              sem.gpa.toStringAsFixed(2),
              style: GoogleFonts.jetBrainsMono(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.cgpaColor(sem.gpa),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMotivationQuote() {
    final quoteIndex = DateTime.now().day % AppConstants.quotes.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              AppColors.accent.withOpacity(0.08),
              AppColors.secondary.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: AppColors.accent.withOpacity(0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.format_quote, color: AppColors.accent.withOpacity(0.5), size: 24),
            const SizedBox(height: 8),
            Text(
              AppConstants.quotes[quoteIndex],
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: AppColors.textPrimary.withOpacity(0.8),
                fontStyle: FontStyle.italic,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableFab() {
    return Positioned(
      bottom: 24,
      right: 20,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_isFabExpanded) ...[
            _buildFabMenuItem('Manual Entry', Icons.edit_note, () {
              _toggleFab();
              context.push('/manual-entry');
            }),
            const SizedBox(height: 8),
            _buildFabMenuItem('Upload Result', Icons.document_scanner_outlined, () {
              _toggleFab();
              context.push('/ocr-upload');
            }),
            const SizedBox(height: 8),
            _buildFabMenuItem('Analytics', Icons.analytics_outlined, () {
              _toggleFab();
              context.push('/analytics');
            }),
            const SizedBox(height: 8),
            _buildFabMenuItem('Predict CGPA', Icons.trending_up, () {
              _toggleFab();
              context.push('/predictor');
            }),
            const SizedBox(height: 8),
            _buildFabMenuItem('Arrear Tracker', Icons.warning_amber_outlined, () {
              _toggleFab();
              context.push('/arrears');
            }),
            const SizedBox(height: 12),
          ],
          FloatingActionButton(
            onPressed: _toggleFab,
            backgroundColor: AppColors.secondary,
            child: AnimatedRotation(
              turns: _isFabExpanded ? 0.125 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.add, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFabMenuItem(String label, IconData icon, VoidCallback onTap) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value, child: child),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.glassBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.secondary),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
