import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/color_tokens.dart';

// ─── Splash Color Palette ───
class _C {
  static const black = Color(0xFF000000);
  static const deepSpace = Color(0xFF060D1F);
  static const navyCore = Color(0xFF0A1628);
  static const cyan = Color(0xFF00E5FF);
  static const cyanDim = Color(0xFF00B4CC);
  static const white = Color(0xFFFFFFFF);
  static const coolWhite = Color(0xFFE2E8F0);
  static const mutedSlate = Color(0xFF94A3B8);
  static const purpleNeb = Color(0xFF7C3AED);
  static const purpleDim = Color(0xFF4C1D95);
  static const gold = Color(0xFFFFD700);
  static const goldDim = Color(0xFFB8860B);
}

class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Phase controllers
  late AnimationController _p0; // Void
  late AnimationController _p1; // Big Bang
  late AnimationController _p2; // Circuit
  late AnimationController _p3; // MG Logo
  late AnimationController _p4; // Excel Logo
  late AnimationController _p5; // Typography
  late AnimationController _p6; // Hold
  late AnimationController _p7; // Exit
  late AnimationController _particleCtrl;
  late AnimationController _breatheCtrl;

  // Animations
  late Animation<double> _voidLine;
  late Animation<double> _photonPulse;
  late Animation<double> _shockwave;
  late Animation<double> _starFade;
  late Animation<double> _circuitProgress;
  late Animation<double> _energyConverge;
  late Animation<double> _mgScale;
  late Animation<double> _excelSlide;
  late Animation<double> _excelOpacity;
  late Animation<double> _separatorDraw;
  late Animation<double> _exitWarp;

  int _typedChars = 0;
  bool _showTagline = false;
  bool _showBadge = false;
  bool _showSkip = false;
  bool _isExiting = false;

  final String _appName = 'ExcelIQ';
  final Random _rng = Random(42);

  // Pre-calculated star positions
  late List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    try {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    } catch (_) {}
    _generateStars();
    _initAnimations();
    _startSequence();
  }

  void _generateStars() {
    _stars = List.generate(220, (_) {
      return _Star(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        size: 1.0 + _rng.nextDouble() * 1.5,
        twinkleSpeed: 0.5 + _rng.nextDouble() * 2.0,
        twinkleOffset: _rng.nextDouble() * pi * 2,
        brightness: 0.3 + _rng.nextDouble() * 0.7,
      );
    });
  }

  void _initAnimations() {
    // Phase 0: Void (0-400ms)
    _p0 = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _voidLine = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _p0, curve: const Interval(0.75, 1.0, curve: Curves.easeOut)),
    );

    // Phase 1: Big Bang (400-1200ms)
    _p1 = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _photonPulse = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.8), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.8, end: 1.0), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 20),
    ]).animate(CurvedAnimation(parent: _p1, curve: const Interval(0.0, 0.15)));
    _shockwave = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _p1, curve: const Interval(0.1, 0.8, curve: Curves.easeOut)),
    );
    _starFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _p1, curve: const Interval(0.3, 1.0, curve: Curves.easeIn)),
    );

    // Phase 2: Circuit (1200-2200ms)
    _p2 = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _circuitProgress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _p2, curve: Curves.easeInOut),
    );

    // Phase 3: MG Logo (2200-3200ms)
    _p3 = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _energyConverge = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _p3, curve: const Interval(0.0, 0.3, curve: Curves.easeIn)),
    );
    _mgScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.05), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _p3, curve: const Interval(0.2, 0.85, curve: Curves.easeOutCubic)));

    // Phase 4: Excel Logo (3200-3900ms)
    _p4 = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _excelSlide = Tween<double>(begin: 80, end: 0).animate(
      CurvedAnimation(parent: _p4, curve: Curves.easeOutBack),
    );
    _excelOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _p4, curve: const Interval(0.0, 0.5)),
    );
    _separatorDraw = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _p4, curve: const Interval(0.5, 1.0, curve: Curves.easeOut)),
    );

    // Phase 5: Typography (3900-5000ms)
    _p5 = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
    _p5.addListener(() {
      final newCount = (_p5.value * 1.2 * _appName.length).round().clamp(0, _appName.length);
      if (newCount != _typedChars) setState(() => _typedChars = newCount);
      if (_p5.value > 0.65 && !_showTagline) setState(() => _showTagline = true);
      if (_p5.value > 0.85 && !_showBadge) setState(() => _showBadge = true);
    });

    // Phase 6: Hold (5000-5800ms)
    _p6 = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

    // Phase 7: Exit (5800-6500ms)
    _p7 = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _exitWarp = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _p7, curve: Curves.easeInCubic),
    );

    // Continuous animations
    _particleCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    _breatheCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  void _startSequence() async {
    // Phase 0
    _p0.forward();
    await Future.delayed(const Duration(milliseconds: 400));

    // Phase 1
    _p1.forward();
    await Future.delayed(const Duration(milliseconds: 800));

    // Phase 2
    _p2.forward();
    await Future.delayed(const Duration(milliseconds: 1000));

    // Phase 3
    _p3.forward();
    await Future.delayed(const Duration(milliseconds: 1000));

    // Phase 4
    _p4.forward();
    await Future.delayed(const Duration(milliseconds: 700));

    // Phase 5
    _p5.forward();

    // Show skip at 3.5s
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _showSkip = true);
    });

    await Future.delayed(const Duration(milliseconds: 1100));

    // Phase 6 Hold
    _p6.forward();
    await Future.delayed(const Duration(milliseconds: 800));

    // Phase 7 Exit
    _doExit();
  }

  void _doExit() async {
    if (_isExiting) return;
    if (mounted) setState(() => _isExiting = true);
    _p7.forward();
    await Future.delayed(const Duration(milliseconds: 700));
    try {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } catch (_) {}
    if (mounted) widget.onComplete();
  }

  @override
  void dispose() {
    _p0.dispose(); _p1.dispose(); _p2.dispose(); _p3.dispose();
    _p4.dispose(); _p5.dispose(); _p6.dispose(); _p7.dispose();
    _particleCtrl.dispose(); _breatheCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.black,
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _p0, _p1, _p2, _p3, _p4, _p5, _p6, _p7, _particleCtrl, _breatheCtrl,
        ]),
        builder: (context, _) {
          // Exit flash
          if (_isExiting && _exitWarp.value > 0.7) {
            final flashOpacity = ((_exitWarp.value - 0.7) / 0.15).clamp(0.0, 1.0);
            if (_exitWarp.value > 0.85) {
              return Container(color: _C.white.withOpacity((1.0 - (_exitWarp.value - 0.85) / 0.15).clamp(0.0, 1.0)));
            }
            return Stack(
              children: [
                _buildMainContent(),
                Container(color: _C.white.withOpacity(flashOpacity)),
              ],
            );
          }
          return _buildMainContent();
        },
      ),
    );
  }

  Widget _buildMainContent() {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: [
        // Layer 0: Background
        _BgPainter(
          bgProgress: _p1.value,
          filmGrain: _p0.value > 0,
        ),

        // Layer 1: Void line
        if (_voidLine.value > 0 && _p1.value < 0.3)
          _VoidLinePainter(progress: _voidLine.value, screenSize: size),

        // Layer 2: Shockwave
        if (_shockwave.value > 0)
          CustomPaint(
            size: size,
            painter: _ShockwavePainter(progress: _shockwave.value),
          ),

        // Layer 3: Star field
        if (_starFade.value > 0)
          CustomPaint(
            size: size,
            painter: _StarFieldPainter(
              stars: _stars,
              opacity: _starFade.value,
              time: _particleCtrl.value,
              warpFactor: _isExiting ? _exitWarp.value : 0,
            ),
          ),

        // Layer 4: Nebula
        if (_starFade.value > 0.3)
          CustomPaint(
            size: size,
            painter: _NebulaPainter(
              opacity: (_starFade.value - 0.3) / 0.7,
              time: _particleCtrl.value,
            ),
          ),

        // Layer 5: Circuit traces
        if (_circuitProgress.value > 0)
          CustomPaint(
            size: size,
            painter: _CircuitPainter(
              progress: _circuitProgress.value,
              pulseTime: _particleCtrl.value,
              converge: _isExiting ? _exitWarp.value : 0,
            ),
          ),

        // Layer 6: Screen edge glow
        if (_circuitProgress.value > 0.5)
          _ScreenEdgeGlow(
            opacity: ((_circuitProgress.value - 0.5) * 2).clamp(0.0, 1.0) * 0.2,
            breathe: _breatheCtrl.value,
          ),

        // Layer 7: Energy singularity pre MG
        if (_energyConverge.value > 0 && _mgScale.value < 0.5)
          Center(
            child: Container(
              width: 80 * _energyConverge.value,
              height: 80 * _energyConverge.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    _C.white.withOpacity(0.9 * _energyConverge.value),
                    _C.cyan.withOpacity(0.4 * _energyConverge.value),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

        // Layer 8: Center content (logos + text)
        if (_mgScale.value > 0)
          _buildCenterContent(),

        // Layer 9: Digital snow during hold
        if (_p6.value > 0.3)
          CustomPaint(
            size: size,
            painter: _DigitalSnowPainter(
              progress: _particleCtrl.value,
              opacity: ((_p6.value - 0.3) / 0.7).clamp(0.0, 1.0),
            ),
          ),

        // Skip button
        if (_showSkip && !_isExiting)
          Positioned(
            bottom: 48,
            right: 32,
            child: AnimatedOpacity(
              opacity: _showSkip ? 1 : 0,
              duration: const Duration(milliseconds: 400),
              child: GestureDetector(
                onTap: _doExit,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: _C.white.withOpacity(0.08),
                    border: Border.all(color: _C.white.withOpacity(0.15)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SKIP',
                        style: GoogleFonts.spaceMono(
                          fontSize: 12,
                          color: _C.mutedSlate,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.arrow_forward_ios, size: 10, color: _C.mutedSlate),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCenterContent() {
    final breatheScale = 1.0 + _breatheCtrl.value * 0.02;

    return Center(
      child: Transform.scale(
        scale: _isExiting ? (1.0 - _exitWarp.value * 0.15) : 1.0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logos inline (MG — separator — Excel) on the same line
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // MG Logo
                Transform.scale(
                  scale: _mgScale.value * breatheScale,
                  child: _buildMGLogo(),
                ),

                // Vertical separator between logos
                if (_separatorDraw.value > 0) ...[
                  const SizedBox(width: 20),
                  _buildSeparator(),
                  const SizedBox(width: 20),
                ],

                // Excel Logo (slides in from right)
                if (_excelOpacity.value > 0)
                  Transform.translate(
                    offset: Offset(_excelSlide.value, 0),
                    child: Opacity(
                      opacity: _excelOpacity.value,
                      child: _buildExcelLogo(),
                    ),
                  ),
              ],
            ),

            // Wordmark
            if (_typedChars > 0) ...[
              const SizedBox(height: 32),
              _buildWordmark(),
            ],

            // Tagline
            if (_showTagline) ...[
              const SizedBox(height: 12),
              _buildTagline(),
            ],

            // Badge
            if (_showBadge) ...[
              const SizedBox(height: 8),
              _buildBadge(),
            ],
          ],
        ),
      ),
    );
  }


  Widget _buildMGLogo() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: _C.cyan.withOpacity(0.8), blurRadius: 4, spreadRadius: 0),
          BoxShadow(color: _C.cyan.withOpacity(0.5), blurRadius: 12, spreadRadius: 2),
          BoxShadow(color: _C.cyan.withOpacity(0.25), blurRadius: 30, spreadRadius: 5),
          BoxShadow(color: _C.cyan.withOpacity(0.12), blurRadius: 60, spreadRadius: 10),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Image.asset(
          'assets/images/MG_LOGO.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: _C.cyan.withOpacity(0.1),
            child: Center(
              child: Text('MG', style: GoogleFonts.sora(
                fontSize: 48, fontWeight: FontWeight.w800, color: _C.cyan,
              )),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSeparator() {
    return SizedBox(
      width: 2,
      height: 80 * _separatorDraw.value,
      child: ShaderMask(
        shaderCallback: (rect) => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_C.cyan, _C.gold],
        ).createShader(rect),
        child: Container(
          decoration: BoxDecoration(
            color: _C.white,
            borderRadius: BorderRadius.circular(1),
            boxShadow: [
              BoxShadow(color: _C.cyan.withOpacity(0.6), blurRadius: 6),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildExcelLogo() {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: _C.gold.withOpacity(0.4), blurRadius: 6, spreadRadius: 0),
          BoxShadow(color: _C.gold.withOpacity(0.2), blurRadius: 16, spreadRadius: 2),
          BoxShadow(color: _C.gold.withOpacity(0.1), blurRadius: 30, spreadRadius: 5),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          color: _C.white,
          child: Image.asset(
            'assets/images/Excel_College_Logo.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Center(
              child: Text('SRET', style: GoogleFonts.sora(
                fontSize: 20, fontWeight: FontWeight.w700, color: _C.goldDim,
              )),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWordmark() {
    return AnimatedOpacity(
      opacity: _typedChars > 0 ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: RichText(
        text: TextSpan(
          children: [
            // "Excel" part - white
            TextSpan(
              text: _appName.substring(0, _typedChars.clamp(0, 5)),
              style: GoogleFonts.orbitron(
                fontSize: 44,
                fontWeight: FontWeight.w800,
                color: _C.white,
                letterSpacing: 4,
                shadows: [Shadow(color: _C.white.withOpacity(0.3), blurRadius: 8)],
              ),
            ),
            // "IQ" part - cyan
            if (_typedChars > 5)
              TextSpan(
                text: _appName.substring(5, _typedChars.clamp(5, _appName.length)),
                style: GoogleFonts.orbitron(
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  color: _C.cyan,
                  letterSpacing: 4,
                  shadows: [
                    Shadow(color: _C.cyan.withOpacity(0.6), blurRadius: 12),
                    Shadow(color: _C.cyan.withOpacity(0.3), blurRadius: 24),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagline() {
    return AnimatedOpacity(
      opacity: _showTagline ? 1 : 0,
      duration: const Duration(milliseconds: 400),
      child: AnimatedSlide(
        offset: _showTagline ? Offset.zero : const Offset(0, 0.3),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        child: Text(
          'From Excel to Excellence',
          style: GoogleFonts.dmSans(
            fontSize: 16,
            fontWeight: FontWeight.w300,
            color: _C.mutedSlate,
            letterSpacing: 4,
          ),
        ),
      ),
    );
  }

  Widget _buildBadge() {
    return AnimatedScale(
      scale: _showBadge ? 1 : 0.8,
      duration: const Duration(milliseconds: 300),
      curve: Curves.elasticOut,
      child: AnimatedOpacity(
        opacity: _showBadge ? 1 : 0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: _C.white.withOpacity(0.06),
            border: Border.all(color: _C.cyan.withOpacity(0.2), width: 1),
          ),
          child: Text(
            'CBCS · GPA · CGPA · 2020R / 2022 / 2023',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              color: _C.cyan.withOpacity(0.8),
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Background with Deep Space Gradient ───
class _BgPainter extends StatelessWidget {
  final double bgProgress;
  final bool filmGrain;
  const _BgPainter({required this.bgProgress, required this.filmGrain});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: [
            Color.lerp(_C.black, _C.navyCore, bgProgress)!,
            Color.lerp(_C.black, _C.deepSpace, bgProgress)!,
            _C.black,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}

// ─── Void Tension Line ───
class _VoidLinePainter extends StatelessWidget {
  final double progress;
  final Size screenSize;
  const _VoidLinePainter({required this.progress, required this.screenSize});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: screenSize,
      painter: __VoidLineImpl(progress: progress),
    );
  }
}

class __VoidLineImpl extends CustomPainter {
  final double progress;
  __VoidLineImpl({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _C.cyan.withOpacity(0.8 * (1 - progress * 0.5))
      ..strokeWidth = 1;
    final y = size.height / 2;
    final startX = size.width / 2 - (size.width / 2) * progress;
    final endX = size.width / 2 + (size.width / 2) * progress;
    canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);
  }

  @override
  bool shouldRepaint(__VoidLineImpl old) => old.progress != progress;
}

// ─── Shockwave Rings ───
class _ShockwavePainter extends CustomPainter {
  final double progress;
  _ShockwavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.8;

    for (int i = 0; i < 3; i++) {
      final delay = i * 0.12;
      final ringProgress = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (ringProgress <= 0) continue;

      final radius = maxRadius * ringProgress;
      final opacity = (1 - ringProgress) * 0.5;

      // Color shifts white → cyan → blue
      final color = Color.lerp(
        Color.lerp(_C.white, _C.cyan, ringProgress)!,
        _C.cyanDim,
        ringProgress,
      )!;

      final paint = Paint()
        ..color = color.withOpacity(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * (1 - ringProgress);

      canvas.drawCircle(center, radius, paint);
    }

    // Photon at center
    if (progress < 0.3) {
      final photonOpacity = (1 - progress / 0.3).clamp(0.0, 1.0);
      canvas.drawCircle(
        center,
        3,
        Paint()..color = _C.white.withOpacity(photonOpacity),
      );
    }
  }

  @override
  bool shouldRepaint(_ShockwavePainter old) => old.progress != progress;
}

// ─── Star Field ───
class _Star {
  final double x, y, size, twinkleSpeed, twinkleOffset, brightness;
  _Star({
    required this.x, required this.y, required this.size,
    required this.twinkleSpeed, required this.twinkleOffset,
    required this.brightness,
  });
}

class _StarFieldPainter extends CustomPainter {
  final List<_Star> stars;
  final double opacity, time, warpFactor;
  _StarFieldPainter({
    required this.stars, required this.opacity,
    required this.time, required this.warpFactor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    for (final star in stars) {
      final twinkle = (sin(time * pi * 2 * star.twinkleSpeed + star.twinkleOffset) + 1) / 2;
      final alpha = (star.brightness * 0.5 + twinkle * 0.5) * opacity;

      var x = star.x * size.width;
      var y = star.y * size.height;

      if (warpFactor > 0) {
        // Warp: stretch stars into lines from center
        final dx = x - center.dx;
        final dy = y - center.dy;
        final dist = sqrt(dx * dx + dy * dy);
        final angle = atan2(dy, dx);
        final stretch = dist * (1 + warpFactor * 3);
        x = center.dx + cos(angle) * stretch;
        y = center.dy + sin(angle) * stretch;

        // Draw line instead of dot during warp
        if (warpFactor > 0.3) {
          final lineLength = 20 * warpFactor;
          canvas.drawLine(
            Offset(x, y),
            Offset(x + cos(angle) * lineLength, y + sin(angle) * lineLength),
            Paint()
              ..color = _C.coolWhite.withOpacity(alpha * 0.4)
              ..strokeWidth = 1,
          );
        }
      }

      canvas.drawCircle(
        Offset(x, y),
        star.size * (1 + twinkle * 0.3),
        Paint()..color = _C.coolWhite.withOpacity(alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_StarFieldPainter old) => true;
}

// ─── Nebula Clouds ───
class _NebulaPainter extends CustomPainter {
  final double opacity, time;
  _NebulaPainter({required this.opacity, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final blobs = [
      _NebulaBlob(0.3, 0.25, 200, _C.purpleNeb),
      _NebulaBlob(0.75, 0.7, 180, _C.cyan),
      _NebulaBlob(0.15, 0.8, 150, _C.purpleDim),
    ];

    for (final blob in blobs) {
      final drift = sin(time * pi * 2 + blob.x * 10) * 8;
      final paint = Paint()
        ..color = blob.color.withOpacity(0.08 * opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(blob.x * size.width + drift, blob.y * size.height),
          width: blob.radius * 2,
          height: blob.radius * 1.3,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_NebulaPainter old) => true;
}

class _NebulaBlob {
  final double x, y, radius;
  final Color color;
  _NebulaBlob(this.x, this.y, this.radius, this.color);
}

// ─── Circuit Traces ───
class _CircuitPainter extends CustomPainter {
  final double progress, pulseTime, converge;
  _CircuitPainter({required this.progress, required this.pulseTime, required this.converge});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rng = Random(77);
    final paint = Paint()
      ..color = _C.cyan.withOpacity(0.15 * progress)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Draw circuit traces radiating from center
    for (int i = 0; i < 16; i++) {
      final angle = (i / 16) * pi * 2;
      var length = 100 + rng.nextDouble() * 200;
      length *= progress;
      if (converge > 0) length *= (1 - converge);

      final path = Path();
      var currentPos = Offset(
        center.dx + cos(angle) * 40,
        center.dy + sin(angle) * 40,
      );
      path.moveTo(currentPos.dx, currentPos.dy);

      // Each trace makes 2-4 right-angle turns
      final turns = 2 + rng.nextInt(3);
      bool horizontal = rng.nextBool();

      for (int t = 0; t < turns; t++) {
        final segLen = (length / turns) * (0.6 + rng.nextDouble() * 0.8);
        if (horizontal) {
          currentPos = Offset(currentPos.dx + segLen * cos(angle), currentPos.dy);
        } else {
          currentPos = Offset(currentPos.dx, currentPos.dy + segLen * sin(angle));
        }
        path.lineTo(currentPos.dx, currentPos.dy);
        horizontal = !horizontal;

        // Junction node
        canvas.drawRect(
          Rect.fromCenter(center: currentPos, width: 4, height: 4),
          Paint()..color = _C.cyan.withOpacity(0.3 * progress),
        );
      }

      canvas.drawPath(path, paint);
    }

    // Energy pulse
    if (progress > 0.5) {
      final pulsePos = (pulseTime * 2) % 1.0;
      for (int i = 0; i < 8; i++) {
        final angle = (i / 8) * pi * 2;
        final dist = 40 + pulsePos * 180;
        canvas.drawCircle(
          Offset(
            center.dx + cos(angle) * dist,
            center.dy + sin(angle) * dist,
          ),
          3,
          Paint()
            ..color = _C.cyan.withOpacity(0.5 * (1 - pulsePos))
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CircuitPainter old) => true;
}

// ─── Screen Edge Glow ───
class _ScreenEdgeGlow extends StatelessWidget {
  final double opacity, breathe;
  const _ScreenEdgeGlow({required this.opacity, required this.breathe});

  @override
  Widget build(BuildContext context) {
    final effectiveOp = opacity * (0.8 + breathe * 0.2);
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.85,
            colors: [
              Colors.transparent,
              _C.cyan.withOpacity(effectiveOp * 0.15),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Digital Snow ───
class _DigitalSnowPainter extends CustomPainter {
  final double progress, opacity;
  _DigitalSnowPainter({required this.progress, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(99);
    final colors = [_C.cyan, _C.white, _C.purpleNeb];

    for (int i = 0; i < 50; i++) {
      final x = rng.nextDouble() * size.width;
      final baseY = rng.nextDouble();
      final y = ((baseY + progress * (0.3 + rng.nextDouble() * 0.3)) % 1.0) * size.height;
      final s = 2 + rng.nextDouble() * 2;
      final colorIdx = rng.nextInt(10) < 6 ? 0 : (rng.nextInt(10) < 9 ? 1 : 2);
      final alpha = (0.2 + rng.nextDouble() * 0.4) * opacity;

      canvas.drawCircle(
        Offset(x, y),
        s,
        Paint()..color = colors[colorIdx].withOpacity(alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_DigitalSnowPainter old) => true;
}
