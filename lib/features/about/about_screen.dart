import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/glass_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('About', style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          // ExcelIQ Brand Section
          _buildBrandSection(isDark),
          const SizedBox(height: 24),

          // Developer Card
          _buildDeveloperCard(isDark),
          const SizedBox(height: 24),

          // Institution Card
          _buildInstitutionCard(isDark),
          const SizedBox(height: 24),

          // App Info
          _buildAppInfoSection(context, isDark),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildBrandSection(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          // Logo
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [AppColors.secondary, AppColors.accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Text(
                'IQ',
                style: GoogleFonts.sora(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppConstants.appName,
            style: GoogleFonts.sora(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.secondary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppConstants.tagline,
            style: GoogleFonts.dmSans(
              fontSize: 14,
              color: AppColors.textMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppConstants.subTagline,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: AppColors.textMuted.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.secondary.withOpacity(0.1),
            ),
            child: Text(
              'v1.0.0',
              style: GoogleFonts.spaceMono(
                fontSize: 12,
                color: AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Made with ❤️ at ${AppConstants.collegeName}',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: AppColors.textMuted.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeveloperCard(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderColor: AppColors.secondary.withOpacity(0.3),
      child: Column(
        children: [
          // MG Logo
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: AppColors.secondary.withOpacity(0.15),
              border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withOpacity(0.2),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Center(
              child: Text(
                'MG',
                style: GoogleFonts.sora(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppConstants.developer,
            style: GoogleFonts.sora(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppConstants.collegeName,
            style: GoogleFonts.dmSans(
              fontSize: 14,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            'Computer Science & Engineering',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: AppColors.textMuted.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),

          // Social links
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSocialButton(Icons.code, 'GitHub', AppConstants.githubUrl),
              const SizedBox(width: 12),
              _buildSocialButton(Icons.work_outline, 'LinkedIn', AppConstants.linkedinUrl),
              const SizedBox(width: 12),
              _buildSocialButton(Icons.camera_alt_outlined, 'Instagram', AppConstants.instagramUrl),
            ],
          ),
          const SizedBox(height: 16),

          // Flutter badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: const Color(0xFF02569B).withOpacity(0.1),
              border: Border.all(color: const Color(0xFF02569B).withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.flutter_dash, size: 16, color: Color(0xFF02569B)),
                const SizedBox(width: 6),
                Text(
                  'Built with Flutter 💙',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: const Color(0xFF02569B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton(IconData icon, String label, String url) {
    return GestureDetector(
      onTap: () => _launchUrl(url),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppColors.surface.withOpacity(0.5),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstitutionCard(bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withOpacity(0.1),
            ),
            child: Center(
              child: Text(
                'SRET',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppConstants.collegeFullName,
            style: GoogleFonts.sora(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Affiliated to Anna University',
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            'Komarapalayam, Tamil Nadu',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: AppColors.textMuted.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfoSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'App Info',
          style: GoogleFonts.sora(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _buildInfoTile('Open Source Licenses', Icons.description_outlined, isDark, onTap: () {
          showLicensePage(
            context: context,
            applicationName: AppConstants.appName,
            applicationVersion: '1.0.0',
          );
        }),
        const SizedBox(height: 8),
        _buildInfoTile('Privacy Policy', Icons.privacy_tip_outlined, isDark),
        const SizedBox(height: 8),
        _buildInfoTile('Terms of Use', Icons.gavel_outlined, isDark),
        const SizedBox(height: 8),
        _buildInfoTile('Rate on Play Store', Icons.star_outline, isDark),
        const SizedBox(height: 8),
        _buildInfoTile('Share App', Icons.share, isDark),
      ],
    );
  }

  Widget _buildInfoTile(String title, IconData icon, bool isDark, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isDark ? AppColors.surface : Colors.grey.shade50,
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.textMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.textPrimary),
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  void _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
