import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'home.dart';
import 'viewdoctor.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design Tokens
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  // Palette
  static const lavender    = Color(0xFFEAE6FF);
  static const babyBlue    = Color(0xFFDBEFFF);
  static const mint        = Color(0xFFDDFFF4);
  static const coolWhite   = Color(0xFFF5F7FC);

  static const violet      = Color(0xFF6366F1);
  static const violetLight = Color(0xFF818CF8);
  static const teal        = Color(0xFF14B8A6);
  static const sky         = Color(0xFF0EA5E9);
  static const emerald     = Color(0xFF10B981);
  static const rose        = Color(0xFFF43F5E);

  static const textDark    = Color(0xFF1A1A2E);
  static const textMid     = Color(0xFF4A4A6A);
  static const textMuted   = Color(0xFF94A3B8);
  static const cardWhite   = Color(0xFFFDFDFF);

  // Gradients
  static const bgGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.30, 0.65, 1.0],
    colors: [lavender, babyBlue, mint, coolWhite],
  );

  static const heroGrad = LinearGradient(
    colors: [Color(0xFF7C6FF7), Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const confirmGrad = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const calendarGrad = LinearGradient(
    colors: [Color(0xFF818CF8), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const clockGrad = LinearGradient(
    colors: [Color(0xFF2DD4BF), Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const locGrad = LinearGradient(
    colors: [Color(0xFF38BDF8), Color(0xFF0EA5E9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────
class UserViewSchedule extends StatefulWidget {
  const UserViewSchedule({super.key, required this.title});
  final String title;

  @override
  State<UserViewSchedule> createState() => _UserViewScheduleState();
}

class _UserViewScheduleState extends State<UserViewSchedule>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _schedules = [];
  bool _isLoading = true;
  String? _bookingInProgress; // sid being booked

  late AnimationController _headerCtrl;
  late Animation<double>   _headerFade;
  late Animation<Offset>   _headerSlide;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 750));
    _headerFade  = CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
        begin: const Offset(0, -0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));
    _fetchSchedules();
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    super.dispose();
  }

  // ── Network ────────────────────────────────────────────────────────────────
  Future<void> _fetchSchedules() async {
    try {
      final sh  = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final did = sh.getString('did') ?? '';

      final response = await http.post(
        Uri.parse('$url/userviewschedule/'),
        body: {'did': did},
      );
      final jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        final list = (jsonData['data'] as List).map<Map<String, dynamic>>((item) => {
          'id'        : item['id'].toString(),
          'date'      : item['date'].toString(),
          'from_time' : item['from_time'].toString(),
          'to_time'   : item['to_time'].toString(),
          'place'     : item['place'].toString(),
          'statuss'   : item['statuss'].toString(),
        }).toList();

        if (mounted) {
          setState(() { _schedules = list; _isLoading = false; });
          _headerCtrl.forward();
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _bookSession(String sid) async {
    setState(() => _bookingInProgress = sid);
    try {
      final sh  = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final lid = sh.getString('lid') ?? '';

      final response = await http.post(
        Uri.parse('$url/userbooking/'),
        body: {'sid': sid, 'lid': lid},
      );
      final data = jsonDecode(response.body);

      if (data['status'] == 'ok') {
        Fluttertoast.showToast(msg: '✅ Session booked successfully!');
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (_, a, __) => const WellnessHomeScreen(),
            transitionsBuilder: (_, a, __, child) => FadeTransition(
              opacity: a,
              child: child,
            ),
            transitionDuration: const Duration(milliseconds: 380),
          ),
              (r) => false,
        );
      } else {
        Fluttertoast.showToast(msg: 'This slot is no longer available');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Booking error. Please try again.');
    } finally {
      if (mounted) setState(() => _bookingInProgress = null);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const UserViewDoctor(title: '')),
        );
        return false;
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(context),
        body: Stack(
          children: [
            // Background gradient
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(gradient: _T.bgGrad),
            ),

            // Depth blobs
            _blob(top: -70,  left: -70,  size: 230,
                color: const Color(0xFFBDB4FF).withOpacity(0.45)),
            _blob(top: size.height * 0.35, right: -110, size: 220,
                color: const Color(0xFFA5E9FF).withOpacity(0.35)),
            _blob(bottom: -90, left: -60, size: 250,
                color: const Color(0xFFBBF7D0).withOpacity(0.30)),
            _blob(bottom: -50, right: -60, size: 200,
                color: const Color(0xFFFDA4AF).withOpacity(0.25)),

            // Content
            SafeArea(
              child: Column(
                children: [
                  // Header (banner + stats)
                  FadeTransition(
                    opacity: _headerFade,
                    child: SlideTransition(
                      position: _headerSlide,
                      child: Column(
                        children: [
                          _buildBanner(),
                          _buildStatsRow(),
                        ],
                      ),
                    ),
                  ),

                  // List / states
                  Expanded(
                    child: _isLoading
                        ? _buildLoader()
                        : _schedules.isEmpty
                        ? _buildEmptyState()
                        : _buildList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── App bar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: AppBar(
            backgroundColor: _T.cardWhite.withOpacity(0.55),
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            leading: Padding(
              padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
              child: GestureDetector(
                onTap: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const UserViewDoctor(title: '')),
                ),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.72),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.60), width: 1),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 16, color: _T.textDark),
                    ),
                  ),
                ),
              ),
            ),
            title: const Text(
              'Select a Timeslot',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _T.textDark,
                letterSpacing: -0.3,
              ),
            ),
            centerTitle: true,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 14, top: 8, bottom: 8),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.72),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.60), width: 1),
                      ),
                      child: const Icon(Icons.calendar_month_rounded,
                          size: 17, color: _T.violet),
                    ),
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                  height: 1, color: Colors.white.withOpacity(0.40)),
            ),
          ),
        ),
      ),
    );
  }

  // ── Info banner ────────────────────────────────────────────────────────────
  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _T.violet.withOpacity(0.85),
                  _T.teal.withOpacity(0.80),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _T.violet.withOpacity(0.26),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon orb
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withOpacity(0.30), width: 1.5),
                  ),
                  child: const Icon(Icons.self_improvement_rounded,
                      color: Colors.white, size: 26),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Wellness Appointment',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Choose a time that works best for your wellness journey.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.4,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Stats row ──────────────────────────────────────────────────────────────
  Widget _buildStatsRow() {
    if (_isLoading || _schedules.isEmpty) return const SizedBox(height: 10);
    final available = _schedules
        .where((s) => s['statuss'].toString().toLowerCase() == 'available')
        .length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          _statChip(Icons.event_available_rounded,
              '$available Available', _T.emerald),
          const SizedBox(width: 10),
          _statChip(Icons.calendar_today_rounded,
              '${_schedules.length} Total Slots', _T.violet),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.20), width: 1),
      ),
      child: Row(children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: color)),
      ]),
    );
  }

  // ── Schedule list ──────────────────────────────────────────────────────────
  Widget _buildList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      itemCount: _schedules.length,
      itemBuilder: (_, i) {
        final delay = i * 60;
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 420 + delay),
          curve: Curves.easeOut,
          builder: (_, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, 22 * (1 - v)),
              child: child,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _ScheduleCard(
              slot: _schedules[i],
              index: i,
              isBooking: _bookingInProgress == _schedules[i]['id'],
              onBook: () => _bookSession(_schedules[i]['id']),
            ),
          ),
        );
      },
    );
  }

  // ── Loader ─────────────────────────────────────────────────────────────────
  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 62, height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [_T.violet, _T.teal]),
              boxShadow: [
                BoxShadow(color: _T.violet.withOpacity(0.28),
                    blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: const Padding(
              padding: EdgeInsets.all(15),
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2.5),
            ),
          ),
          const SizedBox(height: 14),
          const Text('Loading available slots…',
              style: TextStyle(fontSize: 13.5, color: _T.textMuted)),
        ],
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _T.violet.withOpacity(0.10),
                    _T.teal.withOpacity(0.10),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.event_busy_rounded,
                  size: 40, color: _T.textMuted),
            ),
            const SizedBox(height: 20),
            const Text(
              'No sessions available yet.',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700,
                  color: _T.textDark, letterSpacing: -0.2),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check back soon — new slots are added regularly.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: _T.textMuted, height: 1.5),
            ),
            const SizedBox(height: 24),
            // Soft refresh pill
            GestureDetector(
              onTap: () {
                setState(() => _isLoading = true);
                _fetchSchedules();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 11),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [_T.violet, _T.teal]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(color: _T.violet.withOpacity(0.28),
                        blurRadius: 14, offset: const Offset(0, 6)),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text('Refresh',
                        style: TextStyle(fontSize: 14,
                            fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Blurred blob ───────────────────────────────────────────────────────────
  Widget _blob({double? top, double? left, double? right, double? bottom,
    required double size, required Color color}) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          width: size, height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Schedule Card
// ─────────────────────────────────────────────────────────────────────────────
class _ScheduleCard extends StatefulWidget {
  final Map<String, dynamic> slot;
  final int index;
  final bool isBooking;
  final VoidCallback onBook;
  const _ScheduleCard({
    required this.slot,
    required this.index,
    required this.isBooking,
    required this.onBook,
  });

  @override
  State<_ScheduleCard> createState() => _ScheduleCardState();
}

class _ScheduleCardState extends State<_ScheduleCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double>   _scale;
  late Animation<double>   _shadow;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 130),
        lowerBound: 0, upperBound: 1);
    _scale  = Tween<double>(begin: 1.0, end: 0.970)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut));
    _shadow = Tween<double>(begin: 1.0, end: 0.35)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _pressCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    final isAvailable =
        slot['statuss'].toString().toLowerCase() == 'available';

    // Accent varies slightly per card for visual freshness
    const accents = [_T.violet, _T.teal, _T.sky];
    final accent = accents[widget.index % accents.length];

    return GestureDetector(
      onTapDown: (_) {
        if (isAvailable) {
          _pressCtrl.forward();
          HapticFeedback.lightImpact();
        }
      },
      onTapUp: (_) => _pressCtrl.reverse(),
      onTapCancel: () => _pressCtrl.reverse(),
      child: AnimatedBuilder(
        animation: _pressCtrl,
        builder: (_, __) => Transform.scale(
          scale: _scale.value,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: _T.cardWhite.withOpacity(0.78),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.72), width: 1.4),
                  boxShadow: [
                    BoxShadow(
                      color: accent
                          .withOpacity(0.10 * _shadow.value),
                      blurRadius: 22 * _shadow.value,
                      offset: Offset(0, 10 * _shadow.value),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.85),
                      blurRadius: 1,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // ── Top row ────────────────────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Calendar icon
                        Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                                color: accent.withOpacity(0.18), width: 1),
                          ),
                          child: ShaderMask(
                            shaderCallback: (r) =>
                                LinearGradient(colors: [accent, accent.withOpacity(0.6)])
                                    .createShader(r),
                            child: const Icon(Icons.calendar_today_rounded,
                                color: Colors.white, size: 24),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Date + time
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatDate(slot['date']),
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: _T.textDark,
                                    letterSpacing: -0.3),
                              ),
                              const SizedBox(height: 4),
                              Row(children: [
                                Container(
                                  width: 24, height: 24,
                                  decoration: BoxDecoration(
                                    color: _T.teal.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(Icons.access_time_rounded,
                                      size: 13, color: _T.teal),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${slot['from_time']}  –  ${slot['to_time']}',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: _T.textMid,
                                      fontWeight: FontWeight.w500),
                                ),
                              ]),
                            ],
                          ),
                        ),

                        // Status chip
                        _StatusChip(
                            status: slot['statuss'],
                            isAvailable: isAvailable),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ── Divider ────────────────────────────────────
                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            const Color(0xFFE2E8F0).withOpacity(0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── Bottom row ─────────────────────────────────
                    Row(
                      children: [
                        // Location
                        Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            color: _T.sky.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.location_on_outlined,
                              size: 15, color: _T.sky),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            slot['place'],
                            style: const TextStyle(
                                fontSize: 13,
                                color: _T.textMuted,
                                fontWeight: FontWeight.w500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        if (isAvailable) ...[
                          const SizedBox(width: 12),
                          _ConfirmButton(
                            isBooking: widget.isBooking,
                            onTap: widget.onBook,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      final parts = raw.split('-');
      if (parts.length < 3) return raw;
      final months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final m = int.tryParse(parts[1]) ?? 0;
      return '${parts[2]} ${months[m]}, ${parts[0]}';
    } catch (_) { return raw; }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status Chip
// ─────────────────────────────────────────────────────────────────────────────
class _StatusChip extends StatelessWidget {
  final String status;
  final bool isAvailable;
  const _StatusChip({required this.status, required this.isAvailable});

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? _T.emerald : _T.rose;
    final bg    = isAvailable
        ? const Color(0xFF10B981).withOpacity(0.12)
        : const Color(0xFFF43F5E).withOpacity(0.10);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.50), blurRadius: 4),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
            status.toUpperCase(),
            style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Confirm Button
// ─────────────────────────────────────────────────────────────────────────────
class _ConfirmButton extends StatefulWidget {
  final bool isBooking;
  final VoidCallback onTap;
  const _ConfirmButton({required this.isBooking, required this.onTap});

  @override
  State<_ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<_ConfirmButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 110),
        lowerBound: 0, upperBound: 1);
    _scale = Tween<double>(begin: 1.0, end: 0.92)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) { _ctrl.forward(); HapticFeedback.lightImpact(); },
      onTapUp:   (_) { _ctrl.reverse(); if (!widget.isBooking) widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Transform.scale(
          scale: _scale.value,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_T.violet, _T.violetLight],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: _T.violet.withOpacity(0.30),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: widget.isBooking
                ? const SizedBox(
              width: 16, height: 16,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2),
            )
                : const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_outline_rounded,
                    color: Colors.white, size: 14),
                SizedBox(width: 6),
                Text(
                  'Confirm',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'home.dart';
// import 'viewdoctor.dart';
//
// class UserViewSchedule extends StatefulWidget {
//   const UserViewSchedule({super.key, required this.title});
//   final String title;
//
//   @override
//   State<UserViewSchedule> createState() => _UserViewScheduleState();
// }
//
// class _UserViewScheduleState extends State<UserViewSchedule> {
//   List<Map<String, dynamic>> schedules = [];
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchSchedules();
//   }
//
//   Future<void> _fetchSchedules() async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url') ?? '';
//       String did = sh.getString('did').toString();
//
//       var response = await http.post(Uri.parse('$url/userviewschedule/'), body: {'did': did});
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         List<Map<String, dynamic>> tempList = [];
//         for (var item in jsonData['data']) {
//           tempList.add({
//             'id': item['id'].toString(),
//             'date': item['date'].toString(),
//             'from_time': item['from_time'].toString(),
//             'to_time': item['to_time'].toString(),
//             'place': item['place'].toString(),
//             'statuss': item['statuss'].toString(),
//           });
//         }
//         setState(() {
//           schedules = tempList;
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       debugPrint("Error: $e");
//       setState(() => isLoading = false);
//     }
//   }
//
//   Future<void> _bookSession(String sid) async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String url = sh.getString('url') ?? '';
//     String lid = sh.getString('lid').toString();
//
//     try {
//       final response = await http.post(Uri.parse('$url/userbooking/'), body: {
//         'sid': sid,
//         'lid': lid,
//       });
//       var data = jsonDecode(response.body);
//
//       if (data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: "Booking Confirmed");
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) => const WellnessHomeScreen()),
//               (route) => false,
//         );
//       } else {
//         Fluttertoast.showToast(msg: "Slot unavailable");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Booking Error: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     const primaryTeal = Color(0xFF4DB6AC);
//
//     return Scaffold(
//       backgroundColor: const Color(0xFFF7F9FB),
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: primaryTeal,
//         title: const Text("Select a Timeslot", style: TextStyle(fontWeight: FontWeight.w600)),
//         centerTitle: true,
//       ),
//       body: Column(
//         children: [
//           _buildInfoBanner(primaryTeal),
//           Expanded(
//             child: isLoading
//                 ? const Center(child: CircularProgressIndicator(color: primaryTeal))
//                 : schedules.isEmpty
//                 ? _buildEmptyState()
//                 : ListView.builder(
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               itemCount: schedules.length,
//               itemBuilder: (context, index) => _buildScheduleCard(schedules[index], primaryTeal),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoBanner(Color color) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: color,
//         borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
//       ),
//       child: const Text(
//         "Choose a time that works best for your mental wellness journey.",
//         textAlign: TextAlign.center,
//         style: TextStyle(color: Colors.white, fontSize: 14, fontStyle: FontStyle.italic),
//       ),
//     );
//   }
//
//   Widget _buildScheduleCard(Map<String, dynamic> slot, Color themeColor) {
//     bool isAvailable = slot['statuss'].toLowerCase() == 'available';
//
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(color: themeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
//                   child: Icon(Icons.calendar_today, color: themeColor),
//                 ),
//                 const SizedBox(width: 15),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(slot['date'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                       Text("${slot['from_time']} - ${slot['to_time']}", style: const TextStyle(color: Colors.black54)),
//                     ],
//                   ),
//                 ),
//                 _statusChip(slot['statuss'], isAvailable),
//               ],
//             ),
//             const Divider(height: 30),
//             Row(
//               children: [
//                 const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
//                 const SizedBox(width: 5),
//                 Text(slot['place'], style: const TextStyle(color: Colors.grey, fontSize: 13)),
//                 const Spacer(),
//                 if (isAvailable)
//                   ElevatedButton(
//                     onPressed: () => _bookSession(slot['id']),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: themeColor,
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       elevation: 0,
//                     ),
//                     child: const Text("Confirm"),
//                   ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _statusChip(String status, bool available) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: available ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Text(
//         status.toUpperCase(),
//         style: TextStyle(color: available ? Colors.green : Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.event_busy, size: 60, color: Colors.grey[300]),
//           const SizedBox(height: 10),
//           const Text("No sessions scheduled yet.", style: TextStyle(color: Colors.grey)),
//         ],
//       ),
//     );
//   }
// }// import 'dart:convert';
// //
// // import 'package:aimental_wellness/Doctor/editschedule.dart';
// // import 'package:aimental_wellness/UserViewSchedule.dart';
// // import 'package:aimental_wellness/viewdoctor.dart';
// // import 'package:flutter/material.dart';
// // import 'package:fluttertoast/fluttertoast.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:http/http.dart' as http;
// //
// // import '../home.dart';
// // import 'Doctor/Doctorhome.dart';
// //
// //
// // void main() {
// //   runApp(const ViewHouseApp());
// // }
// //
// // class ViewHouseApp extends StatelessWidget {
// //   const ViewHouseApp({Key? key}) : super(key: key);
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return const MaterialApp(
// //       home: UserViewSchedule(title: 'View Users'),
// //     );
// //   }
// // }
// //
// // class UserViewSchedule extends StatefulWidget {
// //   const UserViewSchedule({super.key, required this.title});
// //   final String title;
// //
// //   @override
// //   State<UserViewSchedule> createState() => _UserViewScheduleState();
// // }
// //
// // class _UserViewScheduleState extends State<UserViewSchedule> {
// //   List<Map<String, dynamic>> users = [];
// //   List<Map<String, dynamic>> filteredUsers = [];
// //   List<String> nameSuggestions = [];
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     viewUsers("");
// //   }
// //
// //   Future<void> viewUsers(String searchValue) async {
// //     try {
// //       SharedPreferences sh = await SharedPreferences.getInstance();
// //       String urls = sh.getString('url') ?? '';
// //       String img = sh.getString('img_url') ?? '';
// //       String did = sh.getString('did').toString();
// //       String apiUrl = '$urls/userviewschedule/';
// //
// //       var response = await http.post(Uri.parse(apiUrl), body: {
// //         'did':did
// //       });
// //       var jsonData = json.decode(response.body);
// //
// //       if (jsonData['status'] == 'ok') {
// //         List<Map<String, dynamic>> tempList = [];
// //         for (var item in jsonData['data']) {
// //           tempList.add({
// //             'id': item['id'].toString(),
// //             'date': item['date'].toString(),
// //             'from_time': item['from_time'].toString(),
// //             'to_time': item['to_time'].toString(),
// //             'place': item['place'].toString(),
// //             'statuss': item['statuss'].toString(),
// //           });
// //         }
// //         setState(() {
// //           users = tempList;
// //           filteredUsers = tempList
// //               .where((user) =>
// //               user['place']
// //                   .toString()
// //                   .toLowerCase()
// //                   .contains(searchValue.toLowerCase()))
// //               .toList();
// //           nameSuggestions = users.map((e) => e['place'].toString()).toSet().toList();
// //         });
// //       }
// //     } catch (e) {
// //       print("Error fetching users: $e");
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return WillPopScope(
// //         onWillPop: () async {
// //           Navigator.pushReplacement(
// //             context,
// //             MaterialPageRoute(builder: (context) => const UserViewDoctor(title: '',)),
// //           );
// //           return false; // Prevent default pop
// //         },
// //         child:Scaffold(
// //           appBar: AppBar(
// //             backgroundColor: Color.fromARGB(255, 232, 177, 61),
// //             title: Text('Search by name'),
// //           ),
// //           body: ListView.builder(
// //             shrinkWrap: true,
// //             physics: BouncingScrollPhysics(),
// //             itemCount: filteredUsers.length,
// //             itemBuilder: (context, index) {
// //               final user = filteredUsers[index];
// //               return Card(
// //                 margin: const EdgeInsets.all(10),
// //                 elevation: 5,
// //                 child: ListTile(
// //
// //                   title: Text(user['place'], style: TextStyle(fontWeight: FontWeight.bold)),
// //                   subtitle: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text("date: ${user['date']}"),
// //                       Text("from_time: ${user['from_time']}"),
// //                       Text("to_time: ${user['to_time']}"),
// //                       Text("statuss: ${user['statuss']}"),
// //
// //                       ElevatedButton(onPressed: () async {
// //
// //                         SharedPreferences sh = await SharedPreferences.getInstance();
// //                         String? url = sh.getString('url');
// //                         String? lid = sh.getString('lid').toString();
// //
// //                         if (url == null) {
// //                           Fluttertoast.showToast(msg: "Server URL not found.");
// //                           return;
// //                         }
// //
// //                         final uri = Uri.parse('$url/userbooking/');
// //                         var request = http.MultipartRequest('POST', uri);
// //                         request.fields['sid'] = user['id'].toString();
// //                         request.fields['lid'] = lid;
// //                         try {
// //                           var response = await request.send();
// //                           var respStr = await response.stream.bytesToString();
// //                           var data = jsonDecode(respStr);
// //
// //                           if (response.statusCode == 200 && data['status'] == 'ok') {
// //                             Fluttertoast.showToast(msg: "Booked successfully.");
// //                             Navigator.push(context, MaterialPageRoute(builder: (context)=>BankingDashboard()));
// //                           } else {
// //                             Fluttertoast.showToast(msg: "Submission failed.");
// //                           }
// //                         } catch (e) {
// //                           Fluttertoast.showToast(msg: "Error: $e");
// //                         }
// //
// //
// //                       }, child: Text('Book')),
// //                       // ElevatedButton(onPressed: (){
// //                       //   Navigator.push(context, MaterialPageRoute(builder: (context)=>EditSchedule(title: '',)));
// //                       // }, child: Text('Edit'))
// //                     ],
// //                   ),
// //                 ),
// //               );
// //             },
// //           ),
// //         ));
// //   }
// // }
