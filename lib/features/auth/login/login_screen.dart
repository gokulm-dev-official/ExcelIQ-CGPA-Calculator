import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../models/user_model.dart';
import '../../../services/hive_service.dart';
import '../../../services/mongo_service.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _hasError = false;

  late AnimationController _bgController;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _bgController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) {
      _triggerShake();
      return;
    }

    setState(() => _isLoading = true);

    // Simulate login delay
    await Future.delayed(const Duration(seconds: 1));

    final email = _emailController.text.trim();

    // Check if user already exists with this email — preserve their data
    final existingProfile = HiveService.getUserProfile();
    UserModel user;
    if (existingProfile != null && existingProfile.email == email) {
      // Same user logging in again — keep their profile intact
      user = existingProfile;
    } else {
      // New user — create profile with deterministic UID from email
      user = UserModel(
        uid: 'user_${email.hashCode.abs()}',
        name: email.split('@').first,
        email: email,
        regulation: '2020(R)',
        currentSem: 4,
        department: 'Computer Science & Engineering (CSE)',
      );
      await HiveService.saveUserProfile(user);
    }

    await HiveService.setGuestMode(false);
    ref.read(userProfileProvider.notifier).updateProfile(user);
    ref.read(authStateProvider.notifier).setAuthenticated();

    // Check MongoDB for remote data sync
    final isConnected = await MongoService.checkConnection();
    if (isConnected) {
      // Pull remote profile or create/sync one
      await MongoService.loginOrRegister(
        email: email,
        name: user.name,
        regulation: user.regulation,
        department: user.department,
      );
      
      // Pull remote semesters and sync to local Hive
      await ref.read(semestersProvider.notifier).syncFromMongo(email);
    } else {
      ref.read(semestersProvider.notifier).refresh();
    }

    setState(() => _isLoading = false);

    if (mounted) {
      context.go('/home');
    }
  }


  void _loginAsGuest() async {
    setState(() => _isLoading = true);

    final guest = UserModel.guest();
    await HiveService.saveUserProfile(guest);
    await HiveService.setGuestMode(true);
    await HiveService.loadSampleData();
    ref.read(userProfileProvider.notifier).updateProfile(guest);
    ref.read(authStateProvider.notifier).setGuest();
    ref.read(semestersProvider.notifier).refresh();

    setState(() => _isLoading = false);

    if (mounted) {
      context.go('/home');
    }
  }

  void _triggerShake() {
    HapticFeedback.mediumImpact();
    setState(() => _hasError = true);
    _shakeController.forward(from: 0);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _hasError = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Animated particle background
          _buildParticleBackground(),

          // Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: AnimatedBuilder(
                  animation: _shakeAnimation,
                  builder: (context, child) {
                    final shakeOffset =
                        sin(_shakeAnimation.value * 4 * pi) * 8 * (1 - _shakeAnimation.value);
                    return Transform.translate(
                      offset: Offset(shakeOffset, 0),
                      child: child,
                    );
                  },
                  child: _buildLoginForm(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticleBackground() {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, child) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: _ParticleMeshPainter(progress: _bgController.value),
        );
      },
    );
  }

  Widget _buildLoginForm() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Logo
        Text(
          'ExcelIQ',
          style: GoogleFonts.sora(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: AppColors.secondary,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'From Excel to Excellence',
          style: GoogleFonts.dmSans(
            fontSize: 13,
            color: AppColors.textMuted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 48),

        // Login Card
        GlassCard(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back',
                  style: GoogleFonts.sora(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sign in to continue your academic journey',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 28),

                // Google Sign In
                _buildGoogleButton(),
                const SizedBox(height: 20),

                // Divider
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        color: AppColors.glassBorder,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'or continue with email',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: AppColors.glassBorder,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Email field
                _buildEmailField(),
                const SizedBox(height: 16),

                // Password field
                _buildPasswordField(),
                const SizedBox(height: 8),

                // Forgot password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: Text(
                      'Forgot Password?',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Login button
                _buildLoginButton(),
                const SizedBox(height: 16),

                // Guest mode
                _buildGuestButton(),
                const SizedBox(height: 20),

                // Register link
                Center(
                  child: GestureDetector(
                    onTap: () => context.push('/register'),
                    child: RichText(
                      text: TextSpan(
                        text: 'New here? ',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                        children: [
                          TextSpan(
                            text: 'Create Account',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _login,
        icon: const Icon(Icons.g_mobiledata, size: 24),
        label: Text(
          'Sign in with Google',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      style: GoogleFonts.dmSans(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: 'Email',
        prefixIcon: Icon(Icons.email_outlined, color: AppColors.textMuted),
        suffixIcon: _emailController.text.isNotEmpty
            ? Icon(
                _hasError ? Icons.error : Icons.check_circle,
                color: _hasError ? AppColors.error : AppColors.success,
                size: 20,
              )
            : null,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Email is required';
        if (!value.contains('@')) return 'Invalid email';
        return null;
      },
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: !_isPasswordVisible,
      style: GoogleFonts.dmSans(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: Icon(Icons.lock_outline, color: AppColors.textMuted),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: AppColors.textMuted,
          ),
          onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Password is required';
        if (value.length < 6) return 'Minimum 6 characters';
        return null;
      },
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _login,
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
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : Text(
                'Sign In',
                style: GoogleFonts.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildGuestButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _isLoading ? null : _loginAsGuest,
        icon: const Icon(Icons.explore_outlined, size: 18),
        label: Text(
          'Guest / Explore Mode',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w500),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textMuted,
          side: BorderSide(color: AppColors.textMuted.withOpacity(0.3)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _ParticleMeshPainter extends CustomPainter {
  final double progress;

  _ParticleMeshPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(12345);
    final particles = <Offset>[];

    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final dx = sin((progress + i * 0.1) * 2 * pi) * 15;
      final dy = cos((progress + i * 0.15) * 2 * pi) * 10;
      particles.add(Offset(x + dx, y + dy));
    }

    final linePaint = Paint()
      ..color = AppColors.secondary.withOpacity(0.04)
      ..strokeWidth = 0.5;

    final dotPaint = Paint()
      ..color = AppColors.secondary.withOpacity(0.08);

    for (int i = 0; i < particles.length; i++) {
      canvas.drawCircle(particles[i], 1.5, dotPaint);
      for (int j = i + 1; j < particles.length; j++) {
        final dist = (particles[i] - particles[j]).distance;
        if (dist < 150) {
          canvas.drawLine(particles[i], particles[j], linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ParticleMeshPainter oldDelegate) => true;
}
