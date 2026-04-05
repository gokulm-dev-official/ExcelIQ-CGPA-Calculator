import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/grade_system.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../models/user_model.dart';
import '../../../services/hive_service.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _pageController = PageController();
  int _currentStep = 0;

  // Step 1 fields
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  double _passwordStrength = 0;

  // Step 2 fields
  final _regNoController = TextEditingController();
  String _selectedDepartment = AppConstants.departments.first;
  final _collegeController =
      TextEditingController(text: 'Excel Engineering College');
  int _admissionYear = 2023;
  int _currentSem = 1;

  // Step 3 fields
  String _selectedRegulation = '2020(R)';

  bool _isLoading = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _regNoController.dispose();
    _collegeController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _register();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      context.pop();
    }
  }

  void _register() async {
    setState(() => _isLoading = true);

    final user = UserModel(
      uid: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text.isNotEmpty ? _phoneController.text : null,
      regNo: _regNoController.text.isNotEmpty ? _regNoController.text : null,
      department: _selectedDepartment,
      college: _collegeController.text,
      admissionYear: _admissionYear,
      currentSem: _currentSem,
      regulation: _selectedRegulation,
    );

    await HiveService.saveUserProfile(user);
    await HiveService.setGuestMode(false);
    ref.read(userProfileProvider.notifier).updateProfile(user);
    ref.read(authStateProvider.notifier).setAuthenticated();

    setState(() => _isLoading = false);

    if (mounted) {
      context.go('/home');
    }
  }

  void _calculatePasswordStrength(String password) {
    double strength = 0;
    if (password.length >= 6) strength += 0.2;
    if (password.length >= 8) strength += 0.15;
    if (password.contains(RegExp(r'[A-Z]'))) strength += 0.2;
    if (password.contains(RegExp(r'[0-9]'))) strength += 0.2;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 0.25;
    setState(() => _passwordStrength = strength.clamp(0, 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            _buildTopBar(),

            // Step indicator
            _buildStepIndicator(),

            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),

            // Bottom buttons
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: _prevStep,
            icon: const Icon(Icons.arrow_back_ios, size: 20),
            color: AppColors.textPrimary,
          ),
          Expanded(
            child: Text(
              'Create Account',
              style: GoogleFonts.sora(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Row(
        children: List.generate(3, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: isActive ? AppColors.secondary : AppColors.surface,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Info',
            style: GoogleFonts.sora(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tell us about yourself',
            style: GoogleFonts.dmSans(color: AppColors.textMuted),
          ),
          const SizedBox(height: 32),

          // Profile photo
          Center(
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.glassBorder, width: 2),
                  ),
                  child: const Icon(Icons.person, size: 40, color: AppColors.textMuted),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondary,
                    ),
                    child: const Icon(Icons.camera_alt, size: 16, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          TextFormField(
            controller: _nameController,
            style: GoogleFonts.dmSans(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: GoogleFonts.dmSans(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _passwordController,
            obscureText: true,
            style: GoogleFonts.dmSans(color: AppColors.textPrimary),
            onChanged: _calculatePasswordStrength,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 8),

          // Password strength bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _passwordStrength,
              backgroundColor: AppColors.surface,
              color: _passwordStrength < 0.3
                  ? AppColors.error
                  : _passwordStrength < 0.6
                      ? AppColors.warning
                      : AppColors.success,
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _passwordStrength < 0.3
                ? 'Weak'
                : _passwordStrength < 0.6
                    ? 'Medium'
                    : 'Strong',
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: _passwordStrength < 0.3
                  ? AppColors.error
                  : _passwordStrength < 0.6
                      ? AppColors.warning
                      : AppColors.success,
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            style: GoogleFonts.dmSans(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Phone Number (optional)',
              prefixIcon: Icon(Icons.phone_outlined, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Academic Info',
            style: GoogleFonts.sora(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your academic details',
            style: GoogleFonts.dmSans(color: AppColors.textMuted),
          ),
          const SizedBox(height: 32),

          TextFormField(
            controller: _regNoController,
            style: GoogleFonts.dmSans(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Register Number / Roll Number',
              prefixIcon: Icon(Icons.badge_outlined, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 16),

          // Department dropdown
          DropdownButtonFormField<String>(
            value: _selectedDepartment,
            isExpanded: true,
            dropdownColor: AppColors.surface,
            style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              labelText: 'Department',
              prefixIcon: Icon(Icons.school_outlined, color: AppColors.textMuted),
            ),
            items: AppConstants.departments
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (v) => setState(() => _selectedDepartment = v!),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _collegeController,
            style: GoogleFonts.dmSans(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'College Name',
              prefixIcon: Icon(Icons.account_balance_outlined, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 16),

          // Admission year
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Year of Joining',
                      style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _admissionYear,
                      dropdownColor: AppColors.surface,
                      style: GoogleFonts.dmSans(color: AppColors.textPrimary),
                      items: List.generate(9, (i) => 2018 + i)
                          .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                          .toList(),
                      onChanged: (v) => setState(() => _admissionYear = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Semester',
                      style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () {
                              if (_currentSem > 1) setState(() => _currentSem--);
                            },
                            icon: const Icon(Icons.remove, size: 18),
                            color: AppColors.secondary,
                          ),
                          Text(
                            '$_currentSem',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              if (_currentSem < 8) setState(() => _currentSem++);
                            },
                            icon: const Icon(Icons.add, size: 18),
                            color: AppColors.secondary,
                          ),
                        ],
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

  Widget _buildStep3() {
    final gradeTable = GradeSystem.getGradeTable(_selectedRegulation);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Grade System',
            style: GoogleFonts.sora(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select your regulation and review grade points',
            style: GoogleFonts.dmSans(color: AppColors.textMuted),
          ),
          const SizedBox(height: 32),

          // Regulation selector
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: GradeSystem.availableRegulations.map((reg) {
              final isSelected = reg == _selectedRegulation;
              return GestureDetector(
                onTap: () => setState(() => _selectedRegulation = reg),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: isSelected
                        ? AppColors.secondary.withOpacity(0.15)
                        : AppColors.surface,
                    border: Border.all(
                      color: isSelected ? AppColors.secondary : AppColors.glassBorder,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    reg,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? AppColors.secondary : AppColors.textMuted,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          // Grade table preview
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Grade Point Table',
                  style: GoogleFonts.sora(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                ...gradeTable.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: AppColors.gradeColor(entry.key).withOpacity(0.15),
                          ),
                          child: Center(
                            child: Text(
                              entry.key,
                              style: GoogleFonts.spaceMono(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.gradeColor(entry.key),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            GradeSystem.gradeRanges[entry.key] ?? '',
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        Text(
                          '${entry.value.toInt()} pts',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _nextStep,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                )
              : Text(
                  _currentStep < 2 ? 'Continue' : 'Create Account',
                  style: GoogleFonts.dmSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
