import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/color_tokens.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/semesters/semesters_screen.dart';
import '../../features/analytics/analytics_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/auth/login/login_screen.dart';
import '../../features/auth/register/register_screen.dart';
import '../../features/entry/manual/manual_entry_screen.dart';
import '../../features/entry/ocr/ocr_upload_screen.dart';
import '../../features/predictor/predictor_screen.dart';
import '../../features/arrears/arrears_screen.dart';
import '../../features/attendance/attendance_screen.dart';
import '../../features/reminders/reminders_screen.dart';
import '../../features/pdf_report/pdf_report_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/about/about_screen.dart';
import '../../models/subject_model.dart';
import '../../shared/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: SplashScreen(
            onComplete: () {
              final authState = ref.read(authStateProvider);
              if (authState == AuthState.authenticated ||
                  authState == AuthState.guest) {
                context.go('/home');
              } else {
                context.go('/login');
              }
            },
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const RegisterScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic)),
              child: child,
            );
          },
        ),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return _MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const DashboardScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          ),
          GoRoute(
            path: '/semesters',
            pageBuilder: (context, state) => _buildSlideTransition(state, const SemestersScreen()),
          ),
          GoRoute(
            path: '/analytics',
            pageBuilder: (context, state) => _buildSlideTransition(state, const AnalyticsScreen()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => _buildSlideTransition(state, const SettingsScreen()),
          ),
        ],
      ),
      // Standalone routes
      GoRoute(
        path: '/manual-entry',
        pageBuilder: (context, state) {
          final initialSubjects = state.extra as List<SubjectModel>?;
          return _buildSlideTransition(state, ManualEntryScreen(initialSubjects: initialSubjects));
        },
      ),
      GoRoute(
        path: '/ocr-upload',
        pageBuilder: (context, state) => _buildSlideTransition(state, const OcrUploadScreen()),
      ),
      GoRoute(
        path: '/predictor',
        pageBuilder: (context, state) => _buildSlideTransition(state, const PredictorScreen()),
      ),
      GoRoute(
        path: '/arrears',
        pageBuilder: (context, state) => _buildSlideTransition(state, const ArrearsScreen()),
      ),
      GoRoute(
        path: '/attendance',
        pageBuilder: (context, state) => _buildSlideTransition(state, const AttendanceScreen()),
      ),
      GoRoute(
        path: '/reminders',
        pageBuilder: (context, state) => _buildSlideTransition(state, const RemindersScreen()),
      ),
      GoRoute(
        path: '/pdf-report',
        pageBuilder: (context, state) => _buildSlideTransition(state, const PdfReportScreen()),
      ),
      GoRoute(
        path: '/notifications',
        pageBuilder: (context, state) => _buildSlideTransition(state, const NotificationsScreen()),
      ),
      GoRoute(
        path: '/about',
        pageBuilder: (context, state) => _buildSlideTransition(state, const AboutScreen()),
      ),
    ],
  );
});

CustomTransitionPage _buildSlideTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic)),
        child: child,
      );
    },
  );
}

class _MainShell extends ConsumerWidget {
  final Widget child;

  const _MainShell({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = GoRouterState.of(context).uri.path;

    int currentIndex = 0;
    if (location.startsWith('/semesters')) currentIndex = 1;
    if (location.startsWith('/analytics')) currentIndex = 2;
    if (location.startsWith('/settings')) currentIndex = 3;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.surface.withOpacity(0.95)
              : Colors.white.withOpacity(0.95),
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.glassBorder : Colors.grey.shade200,
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(context, 0, currentIndex, Icons.home_outlined, Icons.home, 'Home', '/home'),
                _buildNavItem(context, 1, currentIndex, Icons.school_outlined, Icons.school, 'Semesters', '/semesters'),
                _buildNavItem(context, 2, currentIndex, Icons.analytics_outlined, Icons.analytics, 'Analytics', '/analytics'),
                _buildNavItem(context, 3, currentIndex, Icons.settings_outlined, Icons.settings, 'Settings', '/settings'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, int currentIndex,
      IconData icon, IconData activeIcon, String label, String route) {
    final isActive = index == currentIndex;

    return GestureDetector(
      onTap: () => context.go(route),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isActive ? AppColors.secondary.withOpacity(0.1) : Colors.transparent,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 22,
              color: isActive ? AppColors.secondary : AppColors.textMuted,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppColors.secondary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
