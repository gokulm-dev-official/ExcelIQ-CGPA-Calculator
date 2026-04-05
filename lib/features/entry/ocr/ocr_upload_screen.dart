import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:uuid/uuid.dart';
import 'dart:js_interop';
import '../../../core/theme/color_tokens.dart';
import '../../../core/constants/grade_system.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../models/subject_model.dart';
import '../../../models/semester_model.dart';
import 'result_parser.dart';

// ═══════════════════════════════════════════════════════
//  JS INTEROP — Tesseract.js OCR Bridge
// ═══════════════════════════════════════════════════════
@JS('performOCR')
external JSPromise<JSAny?> _jsPerformOCR(JSString imageUrl);

@JS('isOCRAvailable')
external JSBoolean _jsIsOCRAvailable();

Future<String> _runWebOCR(String imageUrl) async {
  try {
    final result = await _jsPerformOCR(imageUrl.toJS).toDart;
    if (result == null) return '';
    return (result as JSString).toDart;
  } catch (e) {
    debugPrint('OCR interop error: $e');
    return '';
  }
}

// ═══════════════════════════════════════════════════════
//  ResultScan AI — Premium Multi-Screen OCR Flow
// ═══════════════════════════════════════════════════════
class OcrUploadScreen extends ConsumerStatefulWidget {
  const OcrUploadScreen({super.key});

  @override
  ConsumerState<OcrUploadScreen> createState() => _OcrUploadScreenState();
}

class _OcrUploadScreenState extends ConsumerState<OcrUploadScreen>
    with TickerProviderStateMixin {

  // ── State
  int _currentScreen = 0; // 0=upload, 1=scanning, 2=review
  bool _isProcessing = false;
  XFile? _selectedImage;
  String? _croppedImagePath;
  final _picker = ImagePicker();

  // ── Scanning animation
  late AnimationController _scanLineCtrl;
  late AnimationController _pulseCtrl;
  int _scanPhase = 0;
  final List<String> _scanLog = [];
  String _ocrRawText = '';

  // ── Review data
  final List<_ReviewSemester> _reviewSemesters = [];
  int _activeTab = 0;
  double _calculatedCgpa = 0;
  int _totalCredits = 0;
  int _totalSubjects = 0;

  // ── Tips
  final _tips = [
    {'icon': '💡', 'tip': 'Ensure all text is clearly visible'},
    {'icon': '📐', 'tip': 'Landscape screenshots work best'},
    {'icon': '✂️', 'tip': 'Crop to result table for accuracy'},
    {'icon': '🔆', 'tip': 'Avoid glare or blur on the image'},
    {'icon': '📱', 'tip': 'Use gallery for saved screenshots'},
  ];

  @override
  void initState() {
    super.initState();
    _scanLineCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanLineCtrl.dispose();
    _pulseCtrl.dispose();
    for (var sem in _reviewSemesters) {
      for (var sub in sem.subjects) {
        sub.nameCtrl.dispose();
        sub.codeCtrl.dispose();
      }
    }
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════
  //  IMAGE PICK & CROP
  // ═══════════════════════════════════════════════════════
  Future<void> _pickAndProcess(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source, imageQuality: 90);
      if (image == null) return;

      _croppedImagePath = null;

      // Crop
      try {
        final croppedFile = await ImageCropper().cropImage(
          sourcePath: image.path,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Crop Result Sheet',
              toolbarColor: AppColors.primary, toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false, activeControlsWidgetColor: AppColors.secondary,
            ),
            IOSUiSettings(title: 'Crop Result Sheet'),
            WebUiSettings(
              context: context, presentStyle: WebPresentStyle.dialog,
              size: const CropperSize(width: 520, height: 400),
            ),
          ],
        );
        if (croppedFile != null) {
          _croppedImagePath = croppedFile.path;
        }
      } catch (e) {
        debugPrint('Crop failed: $e');
      }

      setState(() {
        _selectedImage = image;
        _currentScreen = 1;
        _scanPhase = 0;
        _scanLog.clear();
      });

      // Run real OCR
      _runRealOCR();
    } catch (e) {
      _showMessage('Error picking image: $e');
    }
  }

  // ═══════════════════════════════════════════════════════
  //  REAL OCR — Tesseract.js
  // ═══════════════════════════════════════════════════════
  Future<void> _runRealOCR() async {
    final imagePath = _croppedImagePath ?? _selectedImage?.path ?? '';
    if (imagePath.isEmpty) {
      _showMessage('No image selected');
      return;
    }

    // Phase 1 — Initializing
    _addLog('Initializing OCR engine...');
    await Future.delayed(const Duration(milliseconds: 400));
    _addLog('Loading Tesseract.js v5...');
    await Future.delayed(const Duration(milliseconds: 300));

    // Phase 2 — Recognition
    setState(() => _scanPhase = 1);
    _addLog('Loading English language model...');
    await Future.delayed(const Duration(milliseconds: 200));
    _addLog('Analyzing image quality...');
    _addLog('Starting text recognition...');

    String ocrText = '';
    try {
      ocrText = await _runWebOCR(imagePath);
    } catch (e) {
      _addLog('⚠ OCR engine error: $e');
    }

    setState(() => _ocrRawText = ocrText);

    if (ocrText.isEmpty) {
      setState(() => _scanPhase = 3);
      _addLog('⚠ Could not read text from image');
      _addLog('Switching to manual entry mode...');
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) _showManualSetupDialog();
      return;
    }

    // Phase 3 — Parsing
    setState(() => _scanPhase = 2);
    _addLog('✓ Text recognition complete');
    _addLog('Parsing result structure...');
    await Future.delayed(const Duration(milliseconds: 300));

    // Parse the OCR text
    final parsed = ResultParser.parse(ocrText);

    if (parsed.isEmpty) {
      _addLog('⚠ Could not detect subject data');
      _addLog('Switching to manual entry...');
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) _showManualSetupDialog();
      return;
    }

    // Log detected data
    _addLog('✓ Detected ${parsed.semesterCount} semester(s)');
    for (final semNum in parsed.semesterNumbers) {
      final subs = parsed.semesters[semNum]!;
      _addLog('  Sem $semNum: ${subs.length} subjects found');
    }
    _addLog('✓ Total: ${parsed.totalSubjects} subjects');
    await Future.delayed(const Duration(milliseconds: 300));

    // Phase 4 — Populate
    setState(() => _scanPhase = 3);
    _addLog('Calculating GPA & CGPA...');
    await Future.delayed(const Duration(milliseconds: 400));

    // Build review data from parsed result
    _populateFromParsed(parsed);

    _addLog('✓ CGPA: ${_calculatedCgpa.toStringAsFixed(2)}');
    _addLog('✓ Scan complete!');
    await Future.delayed(const Duration(milliseconds: 600));

    // Go to review
    if (mounted) {
      setState(() => _currentScreen = 2);
    }
  }

  void _addLog(String msg) {
    if (mounted) setState(() => _scanLog.add(msg));
  }

  void _populateFromParsed(ParsedResult parsed) {
    // Dispose old controllers
    for (var sem in _reviewSemesters) {
      for (var sub in sem.subjects) {
        sub.nameCtrl.dispose();
        sub.codeCtrl.dispose();
      }
    }
    _reviewSemesters.clear();

    for (final semNum in parsed.semesterNumbers) {
      final parsedSubs = parsed.semesters[semNum]!;
      final reviewSubs = parsedSubs.map((ps) => _ReviewSubject(
        id: const Uuid().v4(),
        nameCtrl: TextEditingController(text: ps.name),
        codeCtrl: TextEditingController(text: ps.code),
        credits: ps.credits,
        grade: ps.grade,
        gradePoint: ps.gradePoint,
        semNumber: ps.semNumber,
        confidence: ps.confidence,
      )).toList();

      _reviewSemesters.add(_ReviewSemester(
        semNumber: semNum,
        subjects: reviewSubs,
      ));
    }

    _activeTab = 0;
    _recalculateAll();
  }

  // ═══════════════════════════════════════════════════════
  //  MANUAL SETUP FALLBACK
  // ═══════════════════════════════════════════════════════
  void _showManualSetupDialog() {
    final semCountCtrl = TextEditingController(text: '2');
    final subCountCtrl = TextEditingController(text: '8');
    final startSemCtrl = TextEditingController(text: '1');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
                color: AppColors.textMuted.withOpacity(0.3), borderRadius: BorderRadius.circular(2),
              ))),
              const SizedBox(height: 20),
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1), borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.edit_note, color: AppColors.warning, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Manual Entry', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    Text('OCR couldn\'t detect all data. Enter manually.', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted)),
                  ],
                )),
              ]),
              const SizedBox(height: 24),
              _buildInputField('Starting Semester Number', startSemCtrl, Icons.looks_one_outlined),
              const SizedBox(height: 14),
              _buildInputField('Number of Semesters', semCountCtrl, Icons.layers_outlined),
              const SizedBox(height: 14),
              _buildInputField('Subjects per Semester (avg)', subCountCtrl, Icons.list_alt_outlined),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    final semCount = int.tryParse(semCountCtrl.text) ?? 2;
                    final subCount = int.tryParse(subCountCtrl.text) ?? 8;
                    final startSem = int.tryParse(startSemCtrl.text) ?? 1;
                    _setupEmptyReview(startSem, semCount, subCount);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary, foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.edit_note, size: 20),
                    const SizedBox(width: 8),
                    Text('Enter Grades', style: GoogleFonts.sora(fontWeight: FontWeight.w600, fontSize: 15)),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController ctrl, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.5), borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(children: [
            Padding(padding: const EdgeInsets.only(left: 14), child: Icon(icon, size: 18, color: AppColors.secondary)),
            Expanded(child: TextFormField(
              controller: ctrl, keyboardType: TextInputType.number,
              style: GoogleFonts.jetBrainsMono(color: AppColors.textPrimary, fontSize: 15),
              decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
            )),
          ]),
        ),
      ],
    );
  }

  void _setupEmptyReview(int startSem, int semCount, int subCount) {
    for (var sem in _reviewSemesters) {
      for (var sub in sem.subjects) {
        sub.nameCtrl.dispose();
        sub.codeCtrl.dispose();
      }
    }
    _reviewSemesters.clear();

    for (int i = 0; i < semCount; i++) {
      final semNum = startSem + i;
      final subs = List.generate(subCount, (j) => _ReviewSubject(
        id: const Uuid().v4(),
        nameCtrl: TextEditingController(), codeCtrl: TextEditingController(),
        credits: 3, grade: 'O', semNumber: semNum,
      ));
      _reviewSemesters.add(_ReviewSemester(semNumber: semNum, subjects: subs));
    }
    setState(() { _currentScreen = 2; _activeTab = 0; });
    _recalculateAll();
  }

  // ═══════════════════════════════════════════════════════
  //  GPA CALCULATIONS
  // ═══════════════════════════════════════════════════════
  void _recalculateAll() {
    final regulation = ref.read(userProfileProvider)?.regulation ?? '2020(R)';
    double totalPoints = 0;
    int totalCreds = 0;
    int totalSubs = 0;

    for (final sem in _reviewSemesters) {
      double semPoints = 0;
      int semCreds = 0;
      for (final sub in sem.subjects) {
        final gp = GradeSystem.getGradePoint(sub.grade, regulation);
        sub.gradePoint = gp;
        if (sub.credits > 0 && GradeSystem.isPassing(sub.grade)) {
          semPoints += sub.credits * gp;
          semCreds += sub.credits;
        }
        totalSubs++;
      }
      sem.gpa = semCreds > 0 ? semPoints / semCreds : 0;
      sem.totalCredits = semCreds;
      totalPoints += semPoints;
      totalCreds += semCreds;
    }

    setState(() {
      _calculatedCgpa = totalCreds > 0 ? totalPoints / totalCreds : 0;
      _totalCredits = totalCreds;
      _totalSubjects = totalSubs;
    });
  }

  // ═══════════════════════════════════════════════════════
  //  SAVE ALL
  // ═══════════════════════════════════════════════════════
  Future<void> _saveAll() async {
    setState(() => _isProcessing = true);
    try { HapticFeedback.mediumImpact(); } catch (_) {}

    final regulation = ref.read(userProfileProvider)?.regulation ?? '2020(R)';

    for (final semData in _reviewSemesters) {
      final validSubs = semData.subjects.where((s) => s.nameCtrl.text.trim().isNotEmpty).toList();
      if (validSubs.isEmpty) continue;

      final subjects = validSubs.map((s) {
        final gp = GradeSystem.getGradePoint(s.grade, regulation);
        return SubjectModel(
          id: s.id, name: s.nameCtrl.text.trim(), code: s.codeCtrl.text.trim(),
          credits: s.credits, grade: s.grade, gradePoint: gp,
          isArrear: !GradeSystem.isPassing(s.grade), semNumber: s.semNumber,
        );
      }).toList();

      final semester = SemesterModel(
        id: 'sem_${semData.semNumber}', semNumber: semData.semNumber, subjects: subjects,
      );
      await ref.read(semestersProvider.notifier).saveSemester(semester);
    }

    setState(() => _isProcessing = false);
    if (mounted) _showSuccessDialog();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context, barrierDismissible: false,
      builder: (ctx) {
        Future.delayed(const Duration(milliseconds: 2200), () {
          if (ctx.mounted) Navigator.pop(ctx);
          if (mounted) context.go('/home');
        });
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.surface, borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.success.withOpacity(0.4)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle, color: AppColors.success.withOpacity(0.1),
                  border: Border.all(color: AppColors.success.withOpacity(0.4), width: 3),
                ),
                child: const Icon(Icons.check_rounded, color: AppColors.success, size: 44),
              ),
              const SizedBox(height: 20),
              Text('Results Saved! 🎉', style: GoogleFonts.sora(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text(
                '${_reviewSemesters.length} semester(s) · $_totalSubjects subjects · $_totalCredits credits',
                textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
                child: Text('CGPA: ${_calculatedCgpa.toStringAsFixed(2)}', style: GoogleFonts.orbitron(
                  fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.secondary,
                )),
              ),
            ]),
          ),
        );
      },
    );
  }

  void _showMessage(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ═══════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _currentScreen == 0
            ? _buildUploadLanding()
            : _currentScreen == 1
                ? _buildScanningScreen()
                : _buildReviewScreen(),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  SCREEN 1 — UPLOAD LANDING
  // ═══════════════════════════════════════════════════════
  Widget _buildUploadLanding() {
    return SafeArea(
      child: Column(children: [
        // App Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(children: [
            IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_ios, size: 20)),
            Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.auto_awesome, color: AppColors.secondary, size: 18),
              const SizedBox(width: 8),
              Text('ResultScan AI', style: GoogleFonts.orbitron(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            ])),
            const SizedBox(width: 48),
          ]),
        ),
        Expanded(child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(children: [
            const SizedBox(height: 16),
            _buildDropZone(),
            const SizedBox(height: 28),
            _buildActionBtn(Icons.camera_alt_rounded, 'Take Photo', 'Photograph your result sheet', AppColors.secondary, true, () => _pickAndProcess(ImageSource.camera)),
            const SizedBox(height: 12),
            _buildActionBtn(Icons.photo_library_rounded, 'Choose from Gallery', 'Select saved screenshot', AppColors.accent, false, () => _pickAndProcess(ImageSource.gallery)),
            const SizedBox(height: 12),
            _buildActionBtn(Icons.edit_note_rounded, 'Manual Entry', 'Type grades directly', AppColors.success, false, () => _showManualSetupDialog()),
            const SizedBox(height: 28),
            _buildTipsStrip(),
            const SizedBox(height: 24),
            _buildSteps(),
            const SizedBox(height: 20),
          ]),
        )),
      ]),
    );
  }

  Widget _buildDropZone() {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (context, _) {
        final p = _pulseCtrl.value;
        return Transform.scale(
          scale: 0.97 + p * 0.03,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24), color: AppColors.surface,
              border: Border.all(color: AppColors.secondary.withOpacity(0.2 + p * 0.15), width: 1.5),
              boxShadow: [BoxShadow(color: AppColors.secondary.withOpacity(0.05 + p * 0.04), blurRadius: 30, spreadRadius: 2)],
            ),
            child: Column(children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [AppColors.secondary.withOpacity(0.15), AppColors.secondary.withOpacity(0.03)]),
                ),
                child: Stack(alignment: Alignment.center, children: [
                  Icon(Icons.description_outlined, size: 36, color: AppColors.secondary.withOpacity(0.8)),
                  Positioned(top: 12, right: 14, child: Icon(Icons.auto_awesome, size: 16, color: AppColors.gold.withOpacity(0.6 + p * 0.4))),
                ]),
              ),
              const SizedBox(height: 20),
              Text('Snap. Scan. Store. Done.', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text('Upload your result screenshot — AI reads everything', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textMuted)),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _chip('Auto-Detect'), const SizedBox(width: 6), _chip('GPA Calc'), const SizedBox(width: 6), _chip('Cloud Sync'),
              ]),
            ]),
          ),
        );
      },
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: AppColors.secondary.withOpacity(0.06), border: Border.all(color: AppColors.secondary.withOpacity(0.15))),
      child: Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 10, color: AppColors.secondary, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildActionBtn(IconData icon, String title, String sub, Color color, bool isPrimary, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: isPrimary ? color : AppColors.surface,
          border: isPrimary ? null : Border.all(color: color.withOpacity(0.25)),
          boxShadow: isPrimary ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))] : null,
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: isPrimary ? Colors.white.withOpacity(0.2) : color.withOpacity(0.1)),
            child: Icon(icon, color: isPrimary ? Colors.white : color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.sora(fontSize: 14, fontWeight: FontWeight.w600, color: isPrimary ? Colors.white : AppColors.textPrimary)),
            Text(sub, style: GoogleFonts.dmSans(fontSize: 12, color: isPrimary ? Colors.white.withOpacity(0.7) : AppColors.textMuted)),
          ])),
          Icon(Icons.arrow_forward_ios, size: 16, color: isPrimary ? Colors.white.withOpacity(0.6) : AppColors.textMuted),
        ]),
      ),
    );
  }

  Widget _buildTipsStrip() {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal, itemCount: _tips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: AppColors.surface, border: Border.all(color: AppColors.glassBorder)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(_tips[i]['icon']!, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Text(_tips[i]['tip']!, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted)),
          ]),
        ),
      ),
    );
  }

  Widget _buildSteps() {
    final steps = [('Upload', Icons.cloud_upload_outlined), ('Crop', Icons.crop_rotate), ('Scan', Icons.auto_awesome), ('Review', Icons.rate_review_outlined), ('Save', Icons.check_circle_outline)];
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(steps.length * 2 - 1, (i) {
      if (i.isOdd) return Container(width: 20, height: 1, color: AppColors.secondary.withOpacity(0.2));
      final idx = i ~/ 2;
      final isActive = idx == 0;
      return Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 30, height: 30,
          decoration: BoxDecoration(shape: BoxShape.circle, color: isActive ? AppColors.secondary.withOpacity(0.15) : Colors.transparent,
            border: Border.all(color: isActive ? AppColors.secondary : AppColors.textMuted.withOpacity(0.3), width: 1.5)),
          child: Icon(steps[idx].$2, size: 14, color: isActive ? AppColors.secondary : AppColors.textMuted.withOpacity(0.5)),
        ),
        const SizedBox(height: 4),
        Text(steps[idx].$1, style: GoogleFonts.dmSans(fontSize: 9, color: isActive ? AppColors.secondary : AppColors.textMuted.withOpacity(0.5))),
      ]);
    }));
  }

  // ═══════════════════════════════════════════════════════
  //  SCREEN 2 — SCANNING
  // ═══════════════════════════════════════════════════════
  Widget _buildScanningScreen() {
    final labels = ['Initializing', 'Recognizing Text', 'Parsing Data', 'Complete'];
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            const SizedBox(width: 48),
            Expanded(child: Center(child: Text('Scanning...', style: GoogleFonts.orbitron(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.secondary)))),
            const SizedBox(width: 48),
          ]),
        ),
        // Phase bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(children: List.generate(4, (i) {
            final isActive = i <= _scanPhase;
            final isCurrent = i == _scanPhase;
            return Expanded(child: Container(
              height: 3, margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: isCurrent ? AppColors.secondary : isActive ? AppColors.secondary.withOpacity(0.5) : AppColors.textMuted.withOpacity(0.15)),
            ));
          })),
        ),
        const SizedBox(height: 8),
        Text(_scanPhase < labels.length ? labels[_scanPhase] : 'Done', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted)),
        const SizedBox(height: 24),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: AppColors.surface, border: Border.all(color: AppColors.secondary.withOpacity(0.2))),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(children: [
                  CustomPaint(size: Size.infinite, painter: _GridPainter()),
                  // Scan line
                  AnimatedBuilder(animation: _scanLineCtrl, builder: (context, _) {
                    return Positioned(
                      top: _scanLineCtrl.value * 400, left: 0, right: 0,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [Colors.transparent, AppColors.secondary.withOpacity(0.8), AppColors.secondary, AppColors.secondary.withOpacity(0.8), Colors.transparent]),
                          boxShadow: [BoxShadow(color: AppColors.secondary.withOpacity(0.4), blurRadius: 12, spreadRadius: 4)],
                        ),
                      ),
                    );
                  }),
                  // Log
                  Positioned(
                    left: 16, right: 16, bottom: 16, top: 16,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _scanLog.reversed.take(10).toList().reversed.map((log) {
                        final isCheck = log.startsWith('✓');
                        final isWarn = log.startsWith('⚠');
                        return Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
                          Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle,
                            color: isCheck ? AppColors.success : isWarn ? AppColors.warning : AppColors.secondary)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(log, style: GoogleFonts.jetBrainsMono(fontSize: 11,
                            color: isCheck ? AppColors.success : isWarn ? AppColors.warning : AppColors.textMuted))),
                        ]));
                      }).toList(),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ]),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  SCREEN 3 — REVIEW & CONFIRM
  // ═══════════════════════════════════════════════════════
  Widget _buildReviewScreen() {
    return SafeArea(
      child: Column(children: [
        _buildReviewTopBar(),
        _buildSummaryStrip(),
        _buildSemTabs(),
        Expanded(child: _reviewSemesters.isEmpty ? const Center(child: Text('No data')) : _buildSubjectList(_reviewSemesters[_activeTab])),
        _buildBottomBar(),
      ]),
    );
  }

  Widget _buildReviewTopBar() {
    final user = ref.watch(userProfileProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(children: [
        IconButton(onPressed: () => setState(() => _currentScreen = 0), icon: const Icon(Icons.arrow_back_ios, size: 18)),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Text(user?.name ?? 'Student', style: GoogleFonts.sora(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          Text('${_reviewSemesters.length} Semesters · $_totalSubjects Subjects · $_totalCredits Credits', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted)),
        ])),
        const SizedBox(width: 48),
      ]),
    );
  }

  Widget _buildSummaryStrip() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: [AppColors.secondary.withOpacity(0.08), AppColors.accent.withOpacity(0.05)]),
        border: Border.all(color: AppColors.secondary.withOpacity(0.15)),
      ),
      child: Row(children: [
        SizedBox(width: 52, height: 52, child: Stack(alignment: Alignment.center, children: [
          CircularProgressIndicator(value: (_calculatedCgpa / 10).clamp(0.0, 1.0), strokeWidth: 4,
            backgroundColor: AppColors.textMuted.withOpacity(0.1), color: AppColors.cgpaColor(_calculatedCgpa)),
          Text(_calculatedCgpa.toStringAsFixed(1), style: GoogleFonts.orbitron(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.cgpaColor(_calculatedCgpa))),
        ])),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('CGPA', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.textMuted)),
          ..._reviewSemesters.map((s) => Text('Sem ${s.semNumber}: ${s.gpa.toStringAsFixed(2)}', style: GoogleFonts.jetBrainsMono(fontSize: 11, color: AppColors.textSecondary))),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Text('$_totalCredits CR', style: GoogleFonts.orbitron(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary)),
        ),
      ]),
    );
  }

  Widget _buildSemTabs() {
    return Container(
      height: 46, margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal, itemCount: _reviewSemesters.length,
        itemBuilder: (context, index) {
          final sem = _reviewSemesters[index];
          final isActive = index == _activeTab;
          return GestureDetector(
            onTap: () => setState(() => _activeTab = index),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isActive ? AppColors.secondary.withOpacity(0.1) : Colors.transparent,
                border: Border.all(color: isActive ? AppColors.secondary : AppColors.glassBorder, width: isActive ? 1.5 : 1),
              ),
              child: Center(child: Text(
                'Sem ${sem.semNumber} · ${sem.gpa.toStringAsFixed(2)}',
                style: GoogleFonts.sora(fontSize: 12, fontWeight: isActive ? FontWeight.w600 : FontWeight.w400, color: isActive ? AppColors.secondary : AppColors.textMuted),
              )),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubjectList(_ReviewSemester sem) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const BouncingScrollPhysics(),
      itemCount: sem.subjects.length + 1,
      itemBuilder: (context, i) {
        if (i == sem.subjects.length) {
          return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: TextButton.icon(
            onPressed: () {
              setState(() => sem.subjects.add(_ReviewSubject(
                id: const Uuid().v4(), nameCtrl: TextEditingController(), codeCtrl: TextEditingController(),
                credits: 3, grade: 'O', semNumber: sem.semNumber,
              )));
              _recalculateAll();
            },
            icon: const Icon(Icons.add_circle_outline, size: 18), label: Text('Add Subject', style: GoogleFonts.dmSans(fontSize: 13)),
          ));
        }
        return _buildSubjectRow(sem, i);
      },
    );
  }

  Widget _buildSubjectRow(_ReviewSemester sem, int index) {
    final sub = sem.subjects[index];
    final gradeColor = AppColors.gradeColor(sub.grade);
    final regulation = ref.read(userProfileProvider)?.regulation ?? '2020(R)';
    final gp = GradeSystem.getGradePoint(sub.grade, regulation);
    final isPassing = GradeSystem.isPassing(sub.grade);

    // Confidence indicator color
    final confColor = sub.confidence >= 0.9 ? AppColors.success : sub.confidence >= 0.7 ? AppColors.warning : AppColors.error;

    return Dismissible(
      key: ValueKey(sub.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: AppColors.error.withOpacity(0.15)),
        child: const Icon(Icons.delete_outline, color: AppColors.error),
      ),
      onDismissed: (_) {
        sub.nameCtrl.dispose(); sub.codeCtrl.dispose();
        setState(() => sem.subjects.removeAt(index));
        _recalculateAll();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: !isPassing ? AppColors.error.withOpacity(0.06) : sub.confidence < 0.7 ? AppColors.warning.withOpacity(0.04) : AppColors.surface,
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Row 1: Grade indicator + Code + Name + Confidence dot
          Row(children: [
            Container(width: 4, height: 36, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: gradeColor)),
            const SizedBox(width: 10),
            SizedBox(width: 80, child: TextFormField(
              controller: sub.codeCtrl,
              style: GoogleFonts.jetBrainsMono(fontSize: 11, color: AppColors.textMuted),
              decoration: InputDecoration(isDense: true, hintText: 'Code', hintStyle: GoogleFonts.jetBrainsMono(fontSize: 11, color: AppColors.textMuted.withOpacity(0.4)), border: InputBorder.none, contentPadding: EdgeInsets.zero),
            )),
            const SizedBox(width: 8),
            Expanded(child: TextFormField(
              controller: sub.nameCtrl,
              style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textPrimary),
              decoration: InputDecoration(isDense: true, hintText: 'Subject Name', hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textMuted.withOpacity(0.4)), border: InputBorder.none, contentPadding: EdgeInsets.zero),
            )),
            // Confidence dot
            if (sub.confidence < 1.0)
              Tooltip(
                message: sub.confidence >= 0.9 ? 'High confidence' : sub.confidence >= 0.7 ? 'Please verify' : 'Low confidence - tap to correct',
                child: Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: confColor)),
              ),
          ]),
          const SizedBox(height: 8),
          // Row 2: Credits, Grade, GP, Result
          Row(children: [
            const SizedBox(width: 14),
            GestureDetector(
              onTap: () { setState(() => sub.credits = (sub.credits + 1) % 6); _recalculateAll(); },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: AppColors.secondary.withOpacity(0.08), border: Border.all(color: AppColors.secondary.withOpacity(0.2))),
                child: Text('${sub.credits} CR', style: GoogleFonts.jetBrainsMono(fontSize: 11, color: AppColors.secondary, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: gradeColor.withOpacity(0.1), border: Border.all(color: gradeColor.withOpacity(0.3))),
              child: DropdownButtonHideUnderline(child: DropdownButton<String>(
                value: sub.grade, isDense: true, dropdownColor: AppColors.surface,
                style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.w700, color: gradeColor),
                items: GradeSystem.allGrades.map((g) => DropdownMenuItem(value: g, child: Text(g, style: GoogleFonts.jetBrainsMono(fontSize: 12, color: AppColors.gradeColor(g))))).toList(),
                onChanged: (val) { if (val != null) { setState(() => sub.grade = val); _recalculateAll(); } },
              )),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: gradeColor.withOpacity(0.1)),
              child: Text(gp.toStringAsFixed(1), style: GoogleFonts.jetBrainsMono(fontSize: 11, fontWeight: FontWeight.w600, color: gradeColor)),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: isPassing ? AppColors.success.withOpacity(0.1) : AppColors.error.withOpacity(0.1)),
              child: Text(isPassing ? 'PASS' : 'FAIL', style: GoogleFonts.jetBrainsMono(fontSize: 10, fontWeight: FontWeight.w700, color: isPassing ? AppColors.success : AppColors.error)),
            ),
            if (sub.credits == 0)
              Padding(padding: const EdgeInsets.only(left: 6), child: Tooltip(message: 'Excluded from GPA (0 credits)', child: Icon(Icons.info_outline, size: 14, color: AppColors.textMuted.withOpacity(0.5)))),
          ]),
        ]),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.glassBorder))),
      child: Row(children: [
        GestureDetector(
          onTap: () {
            final nextSem = _reviewSemesters.isNotEmpty ? _reviewSemesters.last.semNumber + 1 : 1;
            _reviewSemesters.add(_ReviewSemester(semNumber: nextSem, subjects: List.generate(6, (j) => _ReviewSubject(
              id: const Uuid().v4(), nameCtrl: TextEditingController(), codeCtrl: TextEditingController(),
              credits: 3, grade: 'O', semNumber: nextSem,
            ))));
            setState(() => _activeTab = _reviewSemesters.length - 1);
            _recalculateAll();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.secondary.withOpacity(0.3))),
            child: Row(children: [
              const Icon(Icons.add, size: 16, color: AppColors.secondary),
              const SizedBox(width: 4),
              Text('Sem', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.secondary)),
            ]),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => setState(() => _currentScreen = 0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.textMuted.withOpacity(0.3))),
            child: Row(children: [
              const Icon(Icons.refresh, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text('Re-scan', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted)),
            ]),
          ),
        ),
        const Spacer(),
        SizedBox(height: 44, child: ElevatedButton.icon(
          onPressed: _isProcessing ? null : _saveAll,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary, foregroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          icon: _isProcessing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check_circle, size: 18),
          label: Text('Confirm & Save', style: GoogleFonts.sora(fontWeight: FontWeight.w600, fontSize: 13)),
        )),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  DATA MODELS
// ═══════════════════════════════════════════════════════
class _ReviewSemester {
  int semNumber;
  final List<_ReviewSubject> subjects;
  double gpa;
  int totalCredits;
  _ReviewSemester({required this.semNumber, required this.subjects, this.gpa = 0, this.totalCredits = 0});
}

class _ReviewSubject {
  final String id;
  final TextEditingController nameCtrl;
  final TextEditingController codeCtrl;
  int credits;
  String grade;
  double gradePoint;
  int semNumber;
  double confidence;
  _ReviewSubject({required this.id, required this.nameCtrl, required this.codeCtrl, required this.credits, required this.grade, this.gradePoint = 10, required this.semNumber, this.confidence = 1.0});
}

// ═══════════════════════════════════════════════════════
//  GRID PAINTER
// ═══════════════════════════════════════════════════════
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF00E5FF).withOpacity(0.04)..strokeWidth = 0.5;
    for (double x = 0; x < size.width; x += 24) canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    for (double y = 0; y < size.height; y += 24) canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
