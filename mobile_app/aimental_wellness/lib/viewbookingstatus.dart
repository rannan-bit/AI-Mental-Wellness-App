import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'home.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design Tokens
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  static const lavender   = Color(0xFFEAE6FF);
  static const babyBlue   = Color(0xFFDBEFFF);
  static const mint       = Color(0xFFDDFFF4);
  static const coolWhite  = Color(0xFFF5F7FC);
  static const violet     = Color(0xFF6366F1);
  static const violetSoft = Color(0xFF818CF8);
  static const teal       = Color(0xFF14B8A6);
  static const textDark   = Color(0xFF1A1A2E);
  static const textMid    = Color(0xFF4A4A6A);
  static const textMuted  = Color(0xFF94A3B8);
  static const cardWhite  = Color(0xFFFDFDFF);

  // Status palettes — all soft pastel
  static const approvedPrimary = Color(0xFF059669);
  static const approvedBg      = Color(0xFFD1FAE5);
  static const approvedBorder  = Color(0xFFA7F3D0);
  static const pendingPrimary  = Color(0xFFD97706);
  static const pendingBg       = Color(0xFFFEF3C7);
  static const pendingBorder   = Color(0xFFFDE68A);
  static const rejectedPrimary = Color(0xFFE11D48);
  static const rejectedBg      = Color(0xFFFFE4E6);
  static const rejectedBorder  = Color(0xFFFDA4AF);
  static const unknownPrimary  = Color(0xFF64748B);
  static const unknownBg       = Color(0xFFF1F5F9);
  static const unknownBorder   = Color(0xFFCBD5E1);

  static const bgGrad = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    stops: [0.0, 0.28, 0.62, 1.0],
    colors: [lavender, babyBlue, mint, coolWhite],
  );

  static const iconGrads = [
    LinearGradient(colors: [Color(0xFF818CF8), Color(0xFF6366F1)]),
    LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF0EA5E9)]),
    LinearGradient(colors: [Color(0xFF2DD4BF), Color(0xFF14B8A6)]),
    LinearGradient(colors: [Color(0xFFFCD34D), Color(0xFFD97706)]),
    LinearGradient(colors: [Color(0xFFE879F9), Color(0xFFAD22DF)]),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Status helper
// ─────────────────────────────────────────────────────────────────────────────
class _SC {
  final Color primary, bg, border;
  final String label;
  const _SC({required this.primary, required this.bg,
    required this.border, required this.label});
}

_SC _sc(String raw) {
  switch (raw.trim().toLowerCase()) {
    case 'approved': case 'confirmed':
    return const _SC(primary: _T.approvedPrimary, bg: _T.approvedBg,
        border: _T.approvedBorder, label: 'Confirmed');
    case 'pending':
      return const _SC(primary: _T.pendingPrimary, bg: _T.pendingBg,
          border: _T.pendingBorder, label: 'Pending');
    case 'rejected': case 'cancelled':
    return const _SC(primary: _T.rejectedPrimary, bg: _T.rejectedBg,
        border: _T.rejectedBorder, label: 'Cancelled');
    default:
      return const _SC(primary: _T.unknownPrimary, bg: _T.unknownBg,
          border: _T.unknownBorder, label: 'Processing');
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────
class ViewBookingStatus extends StatefulWidget {
  const ViewBookingStatus({super.key, required this.title});
  final String title;
  @override State<ViewBookingStatus> createState() => _ViewBookingStatusState();
}

class _ViewBookingStatusState extends State<ViewBookingStatus>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;

  late AnimationController _hCtrl;
  late Animation<double>   _hFade;
  late Animation<Offset>   _hSlide;

  @override
  void initState() {
    super.initState();
    _hCtrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 780));
    _hFade  = CurvedAnimation(parent: _hCtrl, curve: Curves.easeOut);
    _hSlide = Tween<Offset>(begin: const Offset(0, -0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _hCtrl, curve: Curves.easeOut));
    _fetchBookings();
  }

  @override
  void dispose() { _hCtrl.dispose(); super.dispose(); }

  Future<void> _fetchBookings() async {
    try {
      final sh  = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final lid = sh.getString('lid') ?? '';
      final res = await http.post(Uri.parse('$url/userviewbooking/'),
          body: {'lid': lid});
      final data = json.decode(res.body);
      if (data['status'] == 'ok') {
        final list = (data['data'] as List).map<Map<String, dynamic>>((item) => {
          'id'      : item['id'].toString(),
          'date'    : item['date'].toString(),
          'schedule': item['schedule'].toString(),
          'status'  : item['status'].toString(),
          'doctor'  : item['doctor'].toString(),
        }).toList();
        if (mounted) {
          setState(() { _bookings = list; _isLoading = false; });
          _hCtrl.forward();
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.of(context).size;
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const WellnessHomeScreen()));
        return false;
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _appBar(),
        body: Stack(children: [
          Container(decoration: const BoxDecoration(gradient: _T.bgGrad)),
          _blob(top: -80, left: -80, size: 240,
              c: const Color(0xFFBDB4FF).withOpacity(0.44)),
          _blob(top: sz.height * 0.30, right: -100, size: 220,
              c: const Color(0xFFA5E9FF).withOpacity(0.36)),
          _blob(bottom: -90, left: -60, size: 250,
              c: const Color(0xFFBBF7D0).withOpacity(0.30)),
          _blob(bottom: -50, right: -60, size: 200,
              c: const Color(0xFFFDA4AF).withOpacity(0.22)),
          SafeArea(
            child: Column(children: [
              FadeTransition(opacity: _hFade,
                child: SlideTransition(position: _hSlide,
                  child: Column(children: [
                    _pageTitle(),
                    _banner(),
                    if (!_isLoading && _bookings.isNotEmpty) _statsRow(),
                  ]),
                ),
              ),
              Expanded(
                child: _isLoading ? _loader()
                    : _bookings.isEmpty ? _empty()
                    : _list(),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  // ── App bar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _appBar() => PreferredSize(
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
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const WellnessHomeScreen()));
              },
              child: ClipOval(child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.72), shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.60), width: 1)),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 16, color: _T.textDark)),
              )),
            ),
          ),
          title: const Text('My Appointments',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                  color: _T.textDark, letterSpacing: -0.3)),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14, top: 8, bottom: 8),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _isLoading = true);
                  _fetchBookings();
                },
                child: ClipOval(child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.72), shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.60), width: 1)),
                      child: const Icon(Icons.refresh_rounded, size: 18, color: _T.violet)),
                )),
              ),
            ),
          ],
          bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: Colors.white.withOpacity(0.40))),
        ),
      ),
    ),
  );

  // ── Page title ─────────────────────────────────────────────────────────────
  Widget _pageTitle() => Padding(
    padding: const EdgeInsets.fromLTRB(22, 14, 22, 4),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      RichText(text: TextSpan(
        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800,
            color: _T.textDark, letterSpacing: -0.5, height: 1.2),
        children: [
          const TextSpan(text: 'Your Session\n'),
          TextSpan(text: 'Timeline ', style: TextStyle(
            foreground: Paint()..shader = const LinearGradient(
                colors: [_T.violet, _T.teal])
                .createShader(const Rect.fromLTWH(0, 0, 180, 30)),
          )),
          const TextSpan(text: '🗓️'),
        ],
      )),
      const SizedBox(height: 5),
      const Text('All your wellness consultations, in one calm place.',
          style: TextStyle(fontSize: 13, color: _T.textMuted, height: 1.4)),
    ]),
  );

  // ── Banner ─────────────────────────────────────────────────────────────────
  Widget _banner() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              _T.violet.withOpacity(0.85), _T.teal.withOpacity(0.78)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: _T.violet.withOpacity(0.24),
                blurRadius: 26, offset: const Offset(0, 10))],
          ),
          child: Row(children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.20), shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.30), width: 1.4)),
              child: const Icon(Icons.event_available_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            const Expanded(child: Text(
              'Track your upcoming sessions and wellness consultations.',
              style: TextStyle(color: Colors.white, fontSize: 13,
                  height: 1.5, fontStyle: FontStyle.italic, fontWeight: FontWeight.w500),
            )),
          ]),
        ),
      ),
    ),
  );

  // ── Stats row ──────────────────────────────────────────────────────────────
  Widget _statsRow() {
    final confirmed = _bookings.where((b) =>
        ['approved','confirmed'].contains(b['status'].toString().toLowerCase())).length;
    final pending = _bookings.where((b) =>
    b['status'].toString().toLowerCase() == 'pending').length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Row(children: [
        _chip(Icons.check_circle_outline_rounded, '$confirmed Confirmed', _T.approvedPrimary),
        const SizedBox(width: 8),
        _chip(Icons.schedule_rounded, '$pending Pending', _T.pendingPrimary),
        const SizedBox(width: 8),
        _chip(Icons.list_alt_rounded, '${_bookings.length} Total', _T.violet),
      ]),
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
        color: color.withOpacity(0.10), borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withOpacity(0.22), width: 1)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12, color: color), const SizedBox(width: 4),
      Text(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: color)),
    ]),
  );

  // ── List ───────────────────────────────────────────────────────────────────
  Widget _list() => ListView.builder(
    physics: const BouncingScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
    itemCount: _bookings.length,
    itemBuilder: (_, i) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + i * 60),
      curve: Curves.easeOut,
      builder: (_, v, child) => Opacity(opacity: v,
          child: Transform.translate(offset: Offset(0, 22 * (1 - v)), child: child)),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _Card(data: _bookings[i], index: i),
      ),
    ),
  );

  // ── Loader ─────────────────────────────────────────────────────────────────
  Widget _loader() => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(
      width: 62, height: 62,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [_T.violet, _T.teal]),
          boxShadow: [BoxShadow(color: _T.violet.withOpacity(0.28),
              blurRadius: 20, offset: const Offset(0, 8))]),
      child: const Padding(padding: EdgeInsets.all(15),
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)),
    ),
    const SizedBox(height: 14),
    const Text('Loading your appointments…',
        style: TextStyle(fontSize: 13.5, color: _T.textMuted)),
  ]));

  // ── Empty ──────────────────────────────────────────────────────────────────
  Widget _empty() => Center(child: Padding(
    padding: const EdgeInsets.all(40),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 92, height: 92,
        decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              _T.violet.withOpacity(0.10), _T.teal.withOpacity(0.10)]),
            shape: BoxShape.circle),
        child: const Icon(Icons.event_note_outlined, size: 42, color: _T.textMuted),
      ),
      const SizedBox(height: 22),
      const Text('No appointments yet.',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
              color: _T.textDark, letterSpacing: -0.2)),
      const SizedBox(height: 9),
      const Text('Book a session with a specialist to start your wellness journey.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.5, color: _T.textMuted, height: 1.5)),
    ]),
  ));

  Widget _blob({double? top, double? left, double? right, double? bottom,
    required double size, required Color c}) =>
      Positioned(top: top, left: left, right: right, bottom: bottom,
          child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(width: size, height: size,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c))));
}

// ─────────────────────────────────────────────────────────────────────────────
// Appointment Card
// ─────────────────────────────────────────────────────────────────────────────
class _Card extends StatefulWidget {
  final Map<String, dynamic> data;
  final int index;
  const _Card({required this.data, required this.index});
  @override State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> with SingleTickerProviderStateMixin {
  late AnimationController _p;
  late Animation<double> _s, _sh;

  LinearGradient get _ig =>
      _T.iconGrads[widget.index % _T.iconGrads.length];
  Color get _ia => _ig.colors.first;

  @override
  void initState() {
    super.initState();
    _p  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 120), lowerBound: 0, upperBound: 1);
    _s  = Tween<double>(begin: 1.0, end: 0.968)
        .animate(CurvedAnimation(parent: _p, curve: Curves.easeOut));
    _sh = Tween<double>(begin: 1.0, end: 0.30)
        .animate(CurvedAnimation(parent: _p, curve: Curves.easeOut));
  }

  @override void dispose() { _p.dispose(); super.dispose(); }

  String _fmt(String raw) {
    try {
      final pts = raw.split('-');
      if (pts.length < 3) return raw;
      const m = ['','Jan','Feb','Mar','Apr','May','Jun',
        'Jul','Aug','Sep','Oct','Nov','Dec'];
      final mo = int.tryParse(pts[1]) ?? 0;
      return '${pts[2]} ${m[mo]}, ${pts[0]}';
    } catch (_) { return raw; }
  }

  @override
  Widget build(BuildContext context) {
    final d  = widget.data;
    final sc = _sc(d['status']);
    return GestureDetector(
      onTapDown:   (_) { _p.forward(); HapticFeedback.lightImpact(); },
      onTapUp:     (_) => _p.reverse(),
      onTapCancel: () => _p.reverse(),
      child: AnimatedBuilder(
        animation: _p,
        builder: (_, __) => Transform.scale(
          scale: _s.value,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: _T.cardWhite.withOpacity(0.78),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.72), width: 1.4),
                  boxShadow: [
                    BoxShadow(color: _ia.withOpacity(0.09 * _sh.value),
                        blurRadius: 24 * _sh.value,
                        offset: Offset(0, 10 * _sh.value)),
                    BoxShadow(color: Colors.white.withOpacity(0.88),
                        blurRadius: 1, offset: const Offset(0, 1)),
                  ],
                ),
                padding: const EdgeInsets.all(18),
                child: Column(children: [
                  // Top row
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    // Icon orb
                    Container(
                      width: 54, height: 54,
                      decoration: BoxDecoration(
                          gradient: _ig,
                          borderRadius: BorderRadius.circular(17),
                          boxShadow: [BoxShadow(color: _ia.withOpacity(0.28),
                              blurRadius: 12, offset: const Offset(0, 4))]),
                      child: const Icon(Icons.calendar_month_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    // Name + date
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dr. ${d['doctor']}',
                            style: const TextStyle(fontSize: 15.5,
                                fontWeight: FontWeight.w700, color: _T.textDark,
                                letterSpacing: -0.25)),
                        const SizedBox(height: 5),
                        Row(children: [
                          const Icon(Icons.calendar_today_outlined,
                              size: 12, color: _T.textMuted),
                          const SizedBox(width: 5),
                          Text(_fmt(d['date']),
                              style: const TextStyle(fontSize: 12.5,
                                  color: _T.textMuted, fontWeight: FontWeight.w500)),
                        ]),
                      ],
                    )),
                    // Status pill
                    _Pill(sc: sc),
                  ]),

                  const SizedBox(height: 14),
                  // Gradient divider
                  Container(height: 1, decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        Colors.transparent,
                        const Color(0xFFE2E8F0).withOpacity(0.85),
                        Colors.transparent]))),
                  const SizedBox(height: 12),

                  // Bottom row
                  Row(children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                          color: _T.violet.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.access_time_rounded,
                          size: 15, color: _T.violet),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Slot: ${d['schedule']}',
                        style: const TextStyle(fontSize: 13,
                            color: _T.textMid, fontWeight: FontWeight.w500),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                    // ID badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                              color: const Color(0xFFE2E8F0), width: 1)),
                      child: Text('#${d['id']}',
                          style: const TextStyle(fontSize: 10,
                              fontWeight: FontWeight.w600, color: _T.textMuted)),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status Pill
// ─────────────────────────────────────────────────────────────────────────────
class _Pill extends StatelessWidget {
  final _SC sc;
  const _Pill({required this.sc});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
        color: sc.bg, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sc.border, width: 1),
        boxShadow: [BoxShadow(color: sc.primary.withOpacity(0.10),
            blurRadius: 8, offset: const Offset(0, 2))]),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 6, height: 6,
        decoration: BoxDecoration(
            color: sc.primary, shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: sc.primary.withOpacity(0.48),
                blurRadius: 5, spreadRadius: 0.5)]),
      ),
      const SizedBox(width: 6),
      Text(sc.label, style: TextStyle(fontSize: 10.5,
          fontWeight: FontWeight.w700, color: sc.primary, letterSpacing: 0.2)),
    ]),
  );
}
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'home.dart';
//
// class ViewBookingStatus extends StatefulWidget {
//   const ViewBookingStatus({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ViewBookingStatus> createState() => _ViewBookingStatusState();
// }
//
// class _ViewBookingStatusState extends State<ViewBookingStatus> {
//   List<Map<String, dynamic>> bookings = [];
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchBookings();
//   }
//
//   Future<void> _fetchBookings() async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url') ?? '';
//       String lid = sh.getString('lid').toString();
//
//       var response = await http.post(Uri.parse('$url/userviewbooking/'), body: {'lid': lid});
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         List<Map<String, dynamic>> tempList = [];
//         for (var item in jsonData['data']) {
//           tempList.add({
//             'id': item['id'].toString(),
//             'date': item['date'].toString(),
//             'schedule': item['schedule'].toString(),
//             'status': item['status'].toString(),
//             'doctor': item['doctor'].toString(),
//           });
//         }
//         setState(() {
//           bookings = tempList;
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       debugPrint("Error: $e");
//       setState(() => isLoading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     const primaryTeal = Color(0xFF4DB6AC);
//
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const WellnessHomeScreen()));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF7F9FB),
//         appBar: AppBar(
//           elevation: 0,
//           backgroundColor: primaryTeal,
//           title: const Text("My Appointments", style: TextStyle(fontWeight: FontWeight.w600)),
//           centerTitle: true,
//         ),
//         body: Column(
//           children: [
//             // Status Legend or Header
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(20),
//               decoration: const BoxDecoration(
//                 color: primaryTeal,
//                 borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
//               ),
//               child: const Text(
//                 "Track your upcoming sessions and wellness consultations.",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: Colors.white70, fontSize: 13, fontStyle: FontStyle.italic),
//               ),
//             ),
//
//             Expanded(
//               child: isLoading
//                   ? const Center(child: CircularProgressIndicator(color: primaryTeal))
//                   : bookings.isEmpty
//                   ? _buildEmptyState()
//                   : ListView.builder(
//                 padding: const EdgeInsets.all(15),
//                 itemCount: bookings.length,
//                 itemBuilder: (context, index) => _buildBookingCard(bookings[index], primaryTeal),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildBookingCard(Map<String, dynamic> data, Color themeColor) {
//     // Determine color based on status
//     Color statusColor;
//     String status = data['status'].toLowerCase();
//     if (status == 'approved' || status == 'confirmed') {
//       statusColor = Colors.green;
//     } else if (status == 'pending') {
//       statusColor = Colors.orange;
//     } else {
//       statusColor = Colors.redAccent;
//     }
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 15),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 CircleAvatar(
//                   backgroundColor: themeColor.withOpacity(0.1),
//                   child: Icon(Icons.calendar_month, color: themeColor),
//                 ),
//                 const SizedBox(width: 15),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "Dr. ${data['doctor']}",
//                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         "Date: ${data['date']}",
//                         style: const TextStyle(color: Colors.black54, fontSize: 13),
//                       ),
//                       Text(
//                         "Slot: ${data['schedule']}",
//                         style: const TextStyle(color: Colors.black54, fontSize: 13),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//                   decoration: BoxDecoration(
//                     color: statusColor.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Text(
//                     data['status'].toUpperCase(),
//                     style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.event_note_outlined, size: 70, color: Colors.grey[300]),
//           const SizedBox(height: 15),
//           const Text("No bookings yet", style: TextStyle(color: Colors.grey, fontSize: 16)),
//         ],
//       ),
//     );
//   }
// }// import 'dart:convert';
// //
// // import 'package:flutter/material.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:http/http.dart' as http;
// //
// // import 'home.dart';
// // import 'userviewschedule.dart';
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
// //       home: ViewBookingStatus(title: 'View Users'),
// //     );
// //   }
// // }
// //
// // class ViewBookingStatus extends StatefulWidget {
// //   const ViewBookingStatus({super.key, required this.title});
// //   final String title;
// //
// //   @override
// //   State<ViewBookingStatus> createState() => _ViewBookingStatusState();
// // }
// //
// // class _ViewBookingStatusState extends State<ViewBookingStatus> {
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
// //       String lid = sh.getString('lid').toString();
// //       String apiUrl = '$urls/userviewbooking/';
// //
// //       var response = await http.post(Uri.parse(apiUrl), body: {'lid':lid});
// //       var jsonData = json.decode(response.body);
// //
// //       if (jsonData['status'] == 'ok') {
// //         List<Map<String, dynamic>> tempList = [];
// //         for (var item in jsonData['data']) {
// //           tempList.add({
// //             'id': item['id'].toString(),
// //             'date': item['date'].toString(),
// //             'schedule': item['schedule'].toString(),
// //             'status': item['status'].toString(),
// //             'doctor': item['doctor'].toString(),
// //           });
// //         }
// //         setState(() {
// //           users = tempList;
// //           filteredUsers = tempList
// //               .where((user) =>
// //               user['schedule']
// //                   .toString()
// //                   .toLowerCase()
// //                   .contains(searchValue.toLowerCase()))
// //               .toList();
// //           nameSuggestions = users.map((e) => e['schedule'].toString()).toSet().toList();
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
// //             MaterialPageRoute(builder: (context) => const BankingDashboard()),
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
// //                   // leading: CircleAvatar(
// //                   //   backgroundImage: NetworkImage(user['photo']),
// //                   //   radius: 30,
// //                   // ),
// //                   title: Text(user['status'], style: TextStyle(fontWeight: FontWeight.bold)),
// //                   subtitle: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       // Text("id: ${user['id']}"),
// //                       Text("date: ${user['date']}"),
// //                       Text("status: ${user['status']}"),
// //                       Text("doctor: ${user['doctor']}"),
// //                       // ElevatedButton(onPressed: () async {
// //                       //
// //                       //   SharedPreferences sh=await SharedPreferences.getInstance();
// //                       //   sh.setString('did', user['id'].toString());
// //                       //   Navigator.push(context, MaterialPageRoute(builder: (context)=>UserViewSchedule(title: '',)));
// //                       //
// //                       // }, child: Text('View Schedule'))
// //                     ],
// //                   ),
// //                 ),
// //               );
// //             },
// //           ),
// //         ));
// //   }
// // }
