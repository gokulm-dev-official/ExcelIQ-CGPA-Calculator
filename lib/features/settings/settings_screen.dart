import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/constants/grade_system.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/providers/theme_provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../services/hive_service.dart';
import '../../../services/mongo_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final accentIndex = ref.watch(accentColorProvider);
    final user = ref.watch(userProfileProvider);
    final isDark = ref.watch(isDarkModeProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          // Profile section
          if (user != null) _buildProfileSection(context, user),
          const SizedBox(height: 24),

          // Appearance
          _buildSectionHeader('Appearance'),
          const SizedBox(height: 12),
          _buildThemeSelector(ref, themeMode, isDark),
          const SizedBox(height: 12),
          _buildAccentSelector(ref, accentIndex, isDark),
          const SizedBox(height: 24),

          // Academic
          _buildSectionHeader('Academic'),
          const SizedBox(height: 12),
          _buildRegulationSetting(context, ref, user?.regulation ?? '2020(R)', isDark),
          const SizedBox(height: 24),

          // Cloud & Data
          _buildSectionHeader('Cloud & Data'),
          const SizedBox(height: 12),
          _buildSyncTile(context, ref, user?.email, isDark),
          const SizedBox(height: 12),
          _buildDataSettings(context, ref, isDark),
          const SizedBox(height: 24),

          // About
          _buildSettingTile(
            'About ExcelIQ',
            Icons.info_outline,
            isDark,
            onTap: () => context.push('/about'),
          ),

          const SizedBox(height: 24),

          // Sign out
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                _handleSignOut(context, ref);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                'Sign Out',
                style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, dynamic user) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondary.withOpacity(0.15),
              border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
            ),
            child: Center(
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                style: GoogleFonts.sora(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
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
                  user.name,
                  style: GoogleFonts.sora(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  user.email,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                if (user.department != null)
                  Text(
                    user.department!,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.textMuted.withOpacity(0.7),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.sora(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildThemeSelector(WidgetRef ref, ThemeMode mode, bool isDark) {
    final options = [
      ('Dark', ThemeMode.dark, Icons.dark_mode_outlined),
      ('Light', ThemeMode.light, Icons.light_mode_outlined),
      ('System', ThemeMode.system, Icons.settings_outlined),
    ];

    return Row(
      children: options.map((option) {
        final isSelected = mode == option.$2;
        return Expanded(
          child: GestureDetector(
            onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(option.$2),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isSelected
                    ? AppColors.secondary.withOpacity(0.15)
                    : isDark
                        ? AppColors.surface
                        : Colors.grey.shade100,
                border: Border.all(
                  color: isSelected ? AppColors.secondary : AppColors.glassBorder,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    option.$3,
                    color: isSelected ? AppColors.secondary : AppColors.textMuted,
                    size: 22,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    option.$1,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? AppColors.secondary : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAccentSelector(WidgetRef ref, int currentIndex, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark ? AppColors.surface : Colors.grey.shade50,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Accent Color',
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(AppColors.accentPresets.length, (index) {
              final isSelected = index == currentIndex;
              return GestureDetector(
                onTap: () => ref.read(accentColorProvider.notifier).setAccentColor(index),
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accentPresets[index],
                        border: isSelected
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.accentPresets[index].withOpacity(0.4),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppColors.accentNames[index],
                      style: GoogleFonts.dmSans(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRegulationSetting(BuildContext context, WidgetRef ref, String current, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark ? AppColors.surface : Colors.grey.shade50,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Grade Regulation',
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: GradeSystem.availableRegulations.map((reg) {
              final isSelected = reg == current;
              return GestureDetector(
                onTap: () async {
                  final user = ref.read(userProfileProvider);
                  if (user != null) {
                    final updated = user.copyWith(regulation: reg);
                    await ref.read(userProfileProvider.notifier).updateProfile(updated);
                    await HiveService.saveRegulation(reg);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: isSelected
                        ? AppColors.secondary.withOpacity(0.15)
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? AppColors.secondary : AppColors.glassBorder,
                    ),
                  ),
                  child: Text(
                    reg,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? AppColors.secondary : AppColors.textMuted,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncTile(BuildContext context, WidgetRef ref, String? email, bool isDark) {
    return _buildSettingTile(
      'Cloud Synchronization',
      Icons.cloud_sync_outlined,
      isDark,
      onTap: () async {
        if (email == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Login to use cloud sync')),
          );
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Syncing with MongoDB...')),
        );

        final connected = await MongoService.checkConnection();
        if (!connected) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not connect to MongoDB server.'), backgroundColor: AppColors.error),
            );
          }
          return;
        }

        // Push local to remote
        await ref.read(semestersProvider.notifier).syncToMongo(email);
        // Pull remote to local
        await ref.read(semestersProvider.notifier).syncFromMongo(email);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sync completed successfully ✅'), backgroundColor: AppColors.success),
          );
        }
      },
    );
  }

  Widget _buildDataSettings(BuildContext context, WidgetRef ref, bool isDark) {
    return Column(
      children: [
        _buildSettingTile('Export Data (JSON)', Icons.download_outlined, isDark, onTap: () async {
          final data = await HiveService.exportAllData();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Data exported to clipboard')),
            );
          }
        }),
        const SizedBox(height: 8),
        _buildSettingTile('Clear All Data', Icons.delete_outline, isDark,
            color: AppColors.error, onTap: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text('Clear All Data?',
                  style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
              content: Text(
                'This will delete all your semesters, subjects, and settings. This action cannot be undone.',
                style: GoogleFonts.dmSans(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await HiveService.clearAllData();
                    ref.read(semestersProvider.notifier).refresh();
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('All data cleared'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                  ),
                  child: const Text('Delete All'),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSettingTile(String title, IconData icon, bool isDark,
      {VoidCallback? onTap, Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isDark ? AppColors.surface : Colors.grey.shade50,
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color ?? AppColors.textMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: color ?? AppColors.textPrimary,
                ),
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  void _handleSignOut(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Sign Out?', style: GoogleFonts.sora(fontWeight: FontWeight.w600)),
        content: Text(
          'You will be signed out from ExcelIQ.',
          style: GoogleFonts.dmSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              ref.read(authStateProvider.notifier).setUnauthenticated();
              ref.read(userProfileProvider.notifier).clearProfile();
              if (context.mounted) {
                context.go('/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
