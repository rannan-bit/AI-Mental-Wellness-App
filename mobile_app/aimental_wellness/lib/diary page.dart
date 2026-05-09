import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design System
// ─────────────────────────────────────────────────────────────────────────────
class _DS {
  static const lavender  = Color(0xFFEBE8FF);
  static const babyBlue  = Color(0xFFDAEEFF);
  static const mintSoft  = Color(0xFFDAFCF4);
  static const coolWhite = Color(0xFFF4F7FA);

  static const violet    = Color(0xFF6366F1);
  static const violetMid = Color(0xFF818CF8);
  static const teal      = Color(0xFF14B8A6);

  static const ink       = Color(0xFF1A1A2E);
  static const inkSoft   = Color(0xFF6B7280);
  static const inkMuted  = Color(0xFF94A3B8);
  static const glass     = Color(0xFFFDFDFF);

  static const bgGrad = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    stops: [0.0, 0.28, 0.60, 1.0],
    colors: [lavender, babyBlue, mintSoft, coolWhite],
  );

  static const appGrad = LinearGradient(
      colors: [violet, teal],
      begin: Alignment.topLeft, end: Alignment.bottomRight);

  static const saveGrad = LinearGradient(
      colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
      begin: Alignment.centerLeft, end: Alignment.centerRight);
}

// ─────────────────────────────────────────────────────────────────────────────
// Emotion Theme System
// ─────────────────────────────────────────────────────────────────────────────
class EmotionTheme {
  final String label, emoji, micro;
  final Color primary, surface, chipBg;
  final LinearGradient orb;

  const EmotionTheme({
    required this.label, required this.emoji, required this.micro,
    required this.primary, required this.surface, required this.chipBg,
    required this.orb,
  });
}

const _em = <String, EmotionTheme>{
  'happy': EmotionTheme(
    label: 'Happy', emoji: '😊',
    micro: 'You\'re radiating wonderful energy today.',
    primary: Color(0xFF059669), surface: Color(0xFFECFDF5), chipBg: Color(0xFFD1FAE5),
    orb: LinearGradient(colors: [Color(0xFF34D399), Color(0xFF059669)]),
  ),
  'calm': EmotionTheme(
    label: 'Calm', emoji: '😌',
    micro: 'A peaceful mind is a powerful foundation.',
    primary: Color(0xFF0284C7), surface: Color(0xFFE0F2FE), chipBg: Color(0xFFBAE6FD),
    orb: LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF0284C7)]),
  ),
  'sad': EmotionTheme(
    label: 'Sad', emoji: '😔',
    micro: 'It\'s okay to feel this. You are not alone.',
    primary: Color(0xFF6366F1), surface: Color(0xFFEEF2FF), chipBg: Color(0xFFE0E7FF),
    orb: LinearGradient(colors: [Color(0xFFA5B4FC), Color(0xFF6366F1)]),
  ),
  'stressed': EmotionTheme(
    label: 'Stressed', emoji: '😰',
    micro: 'Take a slow breath. Writing helps release tension.',
    primary: Color(0xFFE11D48), surface: Color(0xFFFFF1F2), chipBg: Color(0xFFFFE4E6),
    orb: LinearGradient(colors: [Color(0xFFFDA4AF), Color(0xFFE11D48)]),
  ),
  'angry': EmotionTheme(
    label: 'Angry', emoji: '😠',
    micro: 'Journaling helps process these feelings safely.',
    primary: Color(0xFFDC2626), surface: Color(0xFFFFF1F2), chipBg: Color(0xFFFFE4E6),
    orb: LinearGradient(colors: [Color(0xFFFCA5A5), Color(0xFFDC2626)]),
  ),
  'neutral': EmotionTheme(
    label: 'Neutral', emoji: '😐',
    micro: 'Steady and balanced — a solid foundation.',
    primary: Color(0xFFD97706), surface: Color(0xFFFFFBEB), chipBg: Color(0xFFFEF3C7),
    orb: LinearGradient(colors: [Color(0xFFFCD34D), Color(0xFFD97706)]),
  ),
  'surprised': EmotionTheme(
    label: 'Surprised', emoji: '😲',
    micro: 'Something unexpected caught your attention!',
    primary: Color(0xFFAD22DF), surface: Color(0xFFFDF4FF), chipBg: Color(0xFFFAE8FF),
    orb: LinearGradient(colors: [Color(0xFFE879F9), Color(0xFFAD22DF)]),
  ),
  'fearful': EmotionTheme(
    label: 'Anxious', emoji: '😨',
    micro: 'You\'re safe here. Breathe and write freely.',
    primary: Color(0xFF7C3AED), surface: Color(0xFFF5F3FF), chipBg: Color(0xFFEDE9FE),
    orb: LinearGradient(colors: [Color(0xFFC4B5FD), Color(0xFF7C3AED)]),
  ),
  'unknown': EmotionTheme(
    label: 'Detecting…', emoji: '🔮',
    micro: 'AI is reading your expression via front camera…',
    primary: Color(0xFF64748B), surface: Color(0xFFF1F5F9), chipBg: Color(0xFFE2E8F0),
    orb: LinearGradient(colors: [Color(0xFFCBD5E1), Color(0xFF64748B)]),
  ),
};

EmotionTheme _et(String raw) =>
    _em[raw.trim().toLowerCase()] ?? _em['unknown']!;

// ─────────────────────────────────────────────────────────────────────────────
// Main Screen
// ─────────────────────────────────────────────────────────────────────────────
class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});
  @override State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> with TickerProviderStateMixin {
  final _textCtrl  = TextEditingController();
  final _focusNode = FocusNode();

  CameraController? _cam;
  Timer?            _captureTimer;
  bool              _camReady   = false;
  bool              _capturing  = false;

  String _rawEmotion   = 'unknown';
  bool   _analysing    = false;
  bool   _inputFocused = false;
  int    _charCount    = 0;
  int    _saveCount    = 0;

  // Animation controllers
  late AnimationController _pulseCtrl;
  late AnimationController _scanCtrl;
  late AnimationController _entranceCtrl;
  late AnimationController _emotionCtrl;
  late AnimationController _emotionBlobCtrl;

  late Animation<double> _pulseAnim;
  late Animation<double> _scanAnim;
  late Animation<double> _entranceFade;
  late Animation<Offset> _entranceSlide;
  late Animation<double> _emotionScale;
  late Animation<double> _emotionBlobAnim;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
    _pulseAnim = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut);

    _scanCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 2600))..repeat();
    _scanAnim = CurvedAnimation(parent: _scanCtrl, curve: Curves.linear);

    _entranceCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 860));
    _entranceFade  = CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);
    _entranceSlide = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut));

    _emotionCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 520));
    _emotionScale = CurvedAnimation(parent: _emotionCtrl, curve: Curves.elasticOut);

    _emotionBlobCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 650));
    _emotionBlobAnim = CurvedAnimation(parent: _emotionBlobCtrl, curve: Curves.easeOut);

    _textCtrl.addListener(() => setState(() => _charCount = _textCtrl.text.length));
    _focusNode.addListener(() => setState(() => _inputFocused = _focusNode.hasFocus));

    _entranceCtrl.forward();
    _emotionCtrl.forward();
    _emotionBlobCtrl.forward();

    Future.delayed(const Duration(milliseconds: 250), _initCamera);
  }

  @override
  void dispose() {
    _captureTimer?.cancel();
    _cam?.dispose();
    _textCtrl.dispose();
    _focusNode.dispose();
    _pulseCtrl.dispose();
    _scanCtrl.dispose();
    _entranceCtrl.dispose();
    _emotionCtrl.dispose();
    _emotionBlobCtrl.dispose();
    super.dispose();
  }

  // ── Camera logic ───────────────────────────────────────────────────────────
  Future<void> _initCamera() async {
    try {
      final cams  = await availableCameras();
      final front = cams.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cams.first,
      );
      _cam = CameraController(front, ResolutionPreset.low, enableAudio: false);
      await _cam!.initialize();
      _camReady = true;
      _captureTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
        if (_camReady && !_capturing) await _captureAndSend();
      });
    } catch (e) {
      debugPrint('Camera: $e');
    }
  }

  Future<void> _captureAndSend() async {
    if (_cam == null || _cam!.value.isTakingPicture) return;
    _capturing = true;
    if (mounted) setState(() => _analysing = true);
    try {
      final xf = await _cam!.takePicture();
      await _sendToBackend(File(xf.path));
    } catch (e) {
      debugPrint('Capture: $e');
    } finally {
      _capturing = false;
      if (mounted) setState(() => _analysing = false);
    }
  }

  Future<void> _sendToBackend(File file) async {
    final sh  = await SharedPreferences.getInstance();
    final url = sh.getString('url');
    final lid = sh.getString('lid');
    if (url == null || lid == null) return;

    final req = http.MultipartRequest('POST', Uri.parse('$url/uploaddiary/'))
      ..fields['lid']        = lid
      ..fields['mode']       = 'save'
      ..fields['diary_text'] = _textCtrl.text;
    req.files.add(await http.MultipartFile.fromPath('image', file.path));

    final res    = await req.send();
    final resStr = await res.stream.bytesToString();

    if (res.statusCode == 200) {
      final data    = jsonDecode(resStr);
      final newEmot = (data['face_emotion'] ?? 'unknown') as String;
      if (mounted) {
        final changed = newEmot.toLowerCase() != _rawEmotion.toLowerCase();
        if (changed) {
          _emotionCtrl.reset();
          _emotionBlobCtrl.reset();
          setState(() { _rawEmotion = newEmot; _saveCount++; });
          _emotionCtrl.forward();
          _emotionBlobCtrl.forward();
        } else {
          setState(() => _saveCount++);
        }
      }
    }
  }

  Future<void> _onSaveTap() async {
    HapticFeedback.mediumImpact();
    Fluttertoast.showToast(
      msg: '✨  Auto-saving every 5 seconds',
      backgroundColor: _DS.violet,
      textColor: Colors.white,
      fontSize: 13,
      gravity: ToastGravity.BOTTOM,
      toastLength: Toast.LENGTH_SHORT,
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final et   = _et(_rawEmotion);
    final size = MediaQuery.of(context).size;
    final kb   = MediaQuery.of(context).viewInsets.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(et),
        body: Stack(
          children: [
            // Base gradient
            Container(decoration: const BoxDecoration(gradient: _DS.bgGrad)),

            // Static blobs
            _blob(top: -90,  left: -90,  size: 260,
                color: const Color(0xFFC4B5FD).withOpacity(0.40)),
            _blob(top: size.height * 0.32, right: -110, size: 230,
                color: const Color(0xFFBAE6FD).withOpacity(0.34)),
            _blob(bottom: -60, left: -60, size: 220,
                color: const Color(0xFFBBF7D0).withOpacity(0.28)),

            // Emotion-reactive blob bottom-right
            AnimatedBuilder(
              animation: _emotionBlobAnim,
              builder: (_, __) => _blob(
                bottom: -100, right: -70, size: 290,
                color: et.primary.withOpacity(0.12 * _emotionBlobAnim.value + 0.04),
              ),
            ),

            // Content
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20, 10, 20, kb > 0 ? 24 : 40),
                child: FadeTransition(
                  opacity: _entranceFade,
                  child: SlideTransition(
                    position: _entranceSlide,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPageTitle(),
                        const SizedBox(height: 20),
                        _buildEmotionCard(et),
                        const SizedBox(height: 16),
                        _buildAutoSaveRow(),
                        const SizedBox(height: 14),
                        _buildDiaryInput(),
                        const SizedBox(height: 20),
                        _buildSaveButton(),
                        const SizedBox(height: 16),
                        _buildTipCard(),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── App bar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(EmotionTheme et) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(58),
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: AppBar(
            backgroundColor: _DS.glass.withOpacity(0.52),
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
              child: GestureDetector(
                onTap: () { HapticFeedback.lightImpact(); Navigator.pop(context); },
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.70),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.58), width: 1),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 15, color: _DS.ink),
                    ),
                  ),
                ),
              ),
            ),
            title: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_DS.violet, _DS.teal]),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [BoxShadow(color: _DS.violet.withOpacity(0.28),
                      blurRadius: 10, offset: const Offset(0, 3))],
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    color: Colors.white, size: 15),
              ),
              const SizedBox(width: 9),
              const Text('AI Emotion Diary',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                      color: _DS.ink, letterSpacing: -0.4)),
            ]),
            centerTitle: true,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 14, top: 9, bottom: 9),
                child: _buildCamChip(et),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: Colors.white.withOpacity(0.38)),
            ),
          ),
        ),
      ),
    );
  }

  // ── Camera chip with spinning arc ─────────────────────────────────────────
  Widget _buildCamChip(EmotionTheme et) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.65),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.55), width: 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 14, height: 14,
              child: AnimatedBuilder(
                animation: _scanAnim,
                builder: (_, __) => Transform.rotate(
                  angle: _scanAnim.value * 2 * math.pi,
                  child: CustomPaint(painter: _ArcPainter(
                    color: _analysing ? const Color(0xFFF59E0B) : et.primary,
                  )),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(_analysing ? 'Scanning' : 'Live AI',
                style: const TextStyle(fontSize: 10.5,
                    fontWeight: FontWeight.w700, color: _DS.ink)),
          ]),
        ),
      ),
    );
  }

  // ── Page title ─────────────────────────────────────────────────────────────
  Widget _buildPageTitle() {
    final now  = DateTime.now();
    const days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    const mons = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${days[now.weekday - 1]}, ${now.day} ${mons[now.month - 1]} ${now.year}',
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600,
              color: _DS.inkMuted, letterSpacing: 0.1)),
      const SizedBox(height: 4),
      RichText(text: TextSpan(
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900,
            color: _DS.ink, letterSpacing: -0.7, height: 1.15),
        children: [
          const TextSpan(text: 'Your\n'),
          WidgetSpan(child: ShaderMask(
            shaderCallback: (r) => const LinearGradient(
                colors: [_DS.violet, _DS.teal]).createShader(r),
            child: const Text('Emotion Journal ',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900,
                    color: Colors.white, letterSpacing: -0.7)),
          )),
          const TextSpan(text: '📓'),
        ],
      )),
      const SizedBox(height: 5),
      const Text('Your private space to reflect and heal.',
          style: TextStyle(fontSize: 13, color: _DS.inkMuted, height: 1.4)),
    ]);
  }

  // ── Emotion card ───────────────────────────────────────────────────────────
  Widget _buildEmotionCard(EmotionTheme et) {
    return _glass(
      borderColor: et.primary.withOpacity(0.20),
      shadowColor: et.primary.withOpacity(0.10),
      child: Row(children: [
        // Pulsing orb
        AnimatedBuilder(
          animation: _pulseAnim,
          builder: (_, __) {
            final glow = 0.16 + 0.20 * _pulseAnim.value;
            final blur = 14.0 + 10.0 * _pulseAnim.value;
            return Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: et.orb,
                boxShadow: [BoxShadow(
                    color: et.primary.withOpacity(glow),
                    blurRadius: blur, spreadRadius: blur * 0.25)],
              ),
              child: ScaleTransition(
                scale: _emotionScale,
                child: Center(child: Text(et.emoji,
                    style: const TextStyle(fontSize: 32))),
              ),
            );
          },
        ),

        const SizedBox(width: 18),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('LIVE EMOTION',
              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700,
                  color: _DS.inkMuted, letterSpacing: 1.1)),
          const SizedBox(height: 9),

          // Pill chip
          ScaleTransition(
            scale: _emotionScale,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: et.chipBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: et.primary.withOpacity(0.28), width: 1),
                boxShadow: [BoxShadow(color: et.primary.withOpacity(0.12),
                    blurRadius: 12, offset: const Offset(0, 3))],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AnimatedBuilder(
                  animation: _pulseAnim,
                  builder: (_, __) => Container(
                    width: 7, height: 7,
                    decoration: BoxDecoration(
                      color: et.primary, shape: BoxShape.circle,
                      boxShadow: [BoxShadow(
                          color: et.primary.withOpacity(
                              0.35 + 0.45 * _pulseAnim.value),
                          blurRadius: 7, spreadRadius: 1)],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(et.label, style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800,
                    color: et.primary, letterSpacing: -0.3)),
              ]),
            ),
          ),

          const SizedBox(height: 9),
          Text(et.micro,
              style: const TextStyle(fontSize: 12, color: _DS.inkSoft,
                  height: 1.45, fontStyle: FontStyle.italic),
              maxLines: 2),
        ])),
      ]),
    );
  }

  // ── Auto-save row ──────────────────────────────────────────────────────────
  Widget _buildAutoSaveRow() {
    return Row(children: [
      _chip(Icons.save_rounded, '$_saveCount saves', _DS.violet),
      const SizedBox(width: 10),
      _chip(Icons.camera_front_rounded, 'Vision active', _DS.teal),
      const Spacer(),
      AnimatedBuilder(
        animation: _pulseAnim,
        builder: (_, __) => Row(children: [
          Opacity(
            opacity: 0.4 + 0.6 * _pulseAnim.value,
            child: Container(
              width: 6, height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981), shape: BoxShape.circle,
                boxShadow: [BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(
                        0.5 * _pulseAnim.value), blurRadius: 6)],
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text('Auto-saving',
              style: TextStyle(fontSize: 11, color: _DS.inkMuted,
                  fontWeight: FontWeight.w500)),
        ]),
      ),
    ]);
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.20), width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11,
            fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }

  // ── Diary input ────────────────────────────────────────────────────────────
  Widget _buildDiaryInput() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(
          color: _inputFocused
              ? _DS.violet.withOpacity(0.14) : Colors.black.withOpacity(0.04),
          blurRadius: _inputFocused ? 28 : 14,
          offset: const Offset(0, 8),
        )],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              color: _DS.glass.withOpacity(0.80),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _inputFocused
                    ? _DS.violet.withOpacity(0.42) : Colors.white.withOpacity(0.70),
                width: _inputFocused ? 1.8 : 1.3,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(children: [
              // Header row
              Row(children: [
                Container(
                  width: 30, height: 30,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [_DS.violet, _DS.violetMid]),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.edit_rounded, color: Colors.white, size: 15),
                ),
                const SizedBox(width: 10),
                const Text("Today's Entry",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                        color: _DS.ink)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _DS.violet.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text('$_charCount',
                      style: const TextStyle(fontSize: 10,
                          fontWeight: FontWeight.w600, color: _DS.violet)),
                ),
              ]),
              const SizedBox(height: 14),

              // Text field
              TextField(
                controller: _textCtrl,
                focusNode: _focusNode,
                maxLines: 10, minLines: 8,
                style: const TextStyle(
                    fontSize: 15, color: _DS.ink, height: 1.70,
                    fontWeight: FontWeight.w400),
                decoration: InputDecoration(
                  hintText:
                  "What's on your mind today?\n\nThis is your safe, private space. Write freely…",
                  hintStyle: TextStyle(
                      color: _DS.inkMuted.withOpacity(0.65),
                      fontSize: 14.5, height: 1.65,
                      fontStyle: FontStyle.italic),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),

              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_charCount / 800).clamp(0.0, 1.0),
                  minHeight: 3,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(
                      _DS.violet.withOpacity(0.55)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  // ── Save button ────────────────────────────────────────────────────────────
  Widget _buildSaveButton() {
    return _TapScale(
      onTap: _onSaveTap,
      child: Container(
        width: double.infinity, height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [_DS.violet, _DS.violetMid],
              begin: Alignment.centerLeft, end: Alignment.centerRight),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(
              color: _DS.violet.withOpacity(0.36),
              blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_added_outlined, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text('Save Entry',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                    color: Colors.white, letterSpacing: 0.1)),
          ],
        ),
      ),
    );
  }

  // ── Wellness tip card ─────────────────────────────────────────────────────
  Widget _buildTipCard() {
    return _glass(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(child: Text('🌿',
              style: TextStyle(fontSize: 20))),
        ),
        const SizedBox(width: 12),
        const Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wellness Tip',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                    color: _DS.ink)),
            SizedBox(height: 3),
            Text(
                'Just 5 minutes of journaling a day can reduce anxiety and boost self-awareness.',
                style: TextStyle(fontSize: 11.5, color: _DS.inkSoft, height: 1.4)),
          ],
        )),
      ]),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Widget _glass({required Widget child, EdgeInsets? padding,
    Color? borderColor, Color? shadowColor}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding ?? const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _DS.glass.withOpacity(0.78),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
                color: borderColor ?? Colors.white.withOpacity(0.70), width: 1.4),
            boxShadow: [BoxShadow(
                color: shadowColor ?? Colors.black.withOpacity(0.04),
                blurRadius: 24, offset: const Offset(0, 10))],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _blob({double? top, double? left, double? right, double? bottom,
    required double size, required Color color}) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 44, sigmaY: 44),
        child: Container(
          width: size, height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Press-scale wrapper
// ─────────────────────────────────────────────────────────────────────────────
class _TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _TapScale({required this.child, required this.onTap});
  @override State<_TapScale> createState() => _TapScaleState();
}
class _TapScaleState extends State<_TapScale> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this,
      duration: const Duration(milliseconds: 110), lowerBound: 0, upperBound: 1);
  late final Animation<double> _s   = Tween<double>(begin: 1.0, end: 0.945)
      .animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));
  @override void dispose() { _c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) { _c.forward(); HapticFeedback.mediumImpact(); },
      onTapUp:   (_) { _c.reverse(); widget.onTap(); },
      onTapCancel: () => _c.reverse(),
      child: ScaleTransition(scale: _s, child: widget.child),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Spinning arc painter for camera indicator
// ─────────────────────────────────────────────────────────────────────────────
class _ArcPainter extends CustomPainter {
  final Color color;
  const _ArcPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);

    // Track ring
    canvas.drawCircle(c, r, Paint()
      ..color = color.withOpacity(0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0);

    // Moving arc
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2, 2.2, false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override bool shouldRepaint(_ArcPainter o) => o.color != color;
}
//
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
//
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class DiaryPage extends StatefulWidget {
//   const DiaryPage({super.key});
//
//   @override
//   State<DiaryPage> createState() => _DiaryPageState();
// }
//
// class _DiaryPageState extends State<DiaryPage> {
//
//   TextEditingController diaryController = TextEditingController();
//
//   CameraController? _cameraController;
//   List<CameraDescription>? cameras;
//
//   Timer? _timer;
//   bool _cameraReady = false;
//   bool _isCapturing = false;
//
//   String latestFaceEmotion = "unknown";
//
//   @override
//   void initState() {
//     super.initState();
//     _initializeFrontCamera();
//   }
//
//   // ===============================
//   // INITIALIZE FRONT CAMERA
//   // ===============================
//   Future<void> _initializeFrontCamera() async {
//     try {
//       cameras = await availableCameras();
//
//       final frontCamera = cameras!.firstWhere(
//             (camera) => camera.lensDirection == CameraLensDirection.front,
//       );
//
//       _cameraController = CameraController(
//         frontCamera,
//         ResolutionPreset.medium,
//         enableAudio: false,
//       );
//
//       await _cameraController!.initialize();
//
//       _cameraReady = true;
//
//       _startPeriodicCapture();
//
//     } catch (e) {
//       print("Camera error: $e");
//     }
//   }
//
//   // ===============================
//   // CAPTURE EVERY 5 SECONDS
//   // ===============================
//   void _startPeriodicCapture() {
//     _timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
//
//       if (_cameraReady && !_isCapturing) {
//         await _captureAndSend();
//       }
//
//     });
//   }
//
//   // ===============================
//   // CAPTURE IMAGE
//   // ===============================
//   Future<void> _captureAndSend() async {
//
//     if (_cameraController == null) return;
//     if (_cameraController!.value.isTakingPicture) return;
//
//     try {
//       _isCapturing = true;
//
//       final XFile image = await _cameraController!.takePicture();
//       File file = File(image.path);
//
//       await _sendToBackend(file);
//
//     } catch (e) {
//       print("Capture error: $e");
//     } finally {
//       _isCapturing = false;
//     }
//   }
//
//   // ===============================
//   // SEND IMAGE + SAVE TO DB
//   // ===============================
//   Future<void> _sendToBackend(File file) async {
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//     String? lid = sh.getString('lid');
//
//     if (url == null || lid == null) return;
//
//     var uri = Uri.parse('$url/uploaddiary/');
//     var request = http.MultipartRequest('POST', uri);
//
//     request.fields['lid'] = lid;
//     request.fields['mode'] = "save";
//     request.fields['diary_text'] = diaryController.text;
//
//     request.files.add(
//       await http.MultipartFile.fromPath('image', file.path),
//     );
//
//     var response = await request.send();
//     var respStr = await response.stream.bytesToString();
//
//     if (response.statusCode == 200) {
//       var data = jsonDecode(respStr);
//
//       setState(() {
//         latestFaceEmotion = data['face_emotion'] ?? "unknown";
//       });
//
//       print("Saved to DB with emotion: $latestFaceEmotion");
//     }
//   }
//
//   // ===============================
//   // OPTIONAL SUBMIT BUTTON
//   // ===============================
//   Future<void> _submitDiary() async {
//     Fluttertoast.showToast(msg: "Already saving every 5 seconds 🔄");
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     _cameraController?.dispose();
//     diaryController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//       appBar: AppBar(title: const Text("Write Your Diary")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//
//             Text(
//               "Live Emotion: $latestFaceEmotion",
//               style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16),
//             ),
//
//             const SizedBox(height: 15),
//
//             Expanded(
//               child: TextFormField(
//                 controller: diaryController,
//                 expands: true,
//                 maxLines: null,
//                 decoration: InputDecoration(
//                   labelText: "Write your thoughts...",
//                   border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(20)),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 15),
//
//             ElevatedButton(
//               onPressed: _submitDiary,
//               child: const Text("Submit Diary"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }