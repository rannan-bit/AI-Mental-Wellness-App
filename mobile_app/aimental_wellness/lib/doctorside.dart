import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'home.dart';
import 'viewdoctor.dart';
import 'viewbookingstatus.dart';
import 'viewapprovedbooking.dart';
import 'sentcomplaints.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design Tokens
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  static const lavender     = Color(0xFFEAE6FF);
  static const babyBlue     = Color(0xFFDBEFFF);
  static const mint         = Color(0xFFDDFFF4);
  static const powderPink   = Color(0xFFFFE8F3);
  static const coolWhite    = Color(0xFFF5F7FC);

  static const violet       = Color(0xFF6366F1);
  static const violetLight  = Color(0xFF818CF8);
  static const teal         = Color(0xFF14B8A6);
  static const sky          = Color(0xFF0EA5E9);
  static const rose         = Color(0xFFF43F5E);
  static const amber        = Color(0xFFF59E0B);
  static const emerald      = Color(0xFF10B981);
  static const fuchsia      = Color(0xFFD946EF);
  static const indigo       = Color(0xFF4F46E5);

  static const textDark     = Color(0xFF1A1A2E);
  static const textMid      = Color(0xFF4A4A6A);
  static const textMuted    = Color(0xFF94A3B8);
  static const cardWhite    = Color(0xFFFDFDFF);

  static const bgGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.30, 0.65, 1.0],
    colors: [lavender, babyBlue, mint, coolWhite],
  );

  static const violetGrad = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const skyGrad = LinearGradient(
    colors: [Color(0xFF38BDF8), Color(0xFF0EA5E9)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const tealGrad = LinearGradient(
    colors: [Color(0xFF2DD4BF), Color(0xFF14B8A6)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const emeraldGrad = LinearGradient(
    colors: [Color(0xFF34D399), Color(0xFF10B981)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const roseGrad = LinearGradient(
    colors: [Color(0xFFFB7185), Color(0xFFF43F5E)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const amberGrad = LinearGradient(
    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const fuchsiaGrad = LinearGradient(
    colors: [Color(0xFFE879F9), Color(0xFFD946EF)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const indigoGrad = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Data Model
// ─────────────────────────────────────────────────────────────────────────────
class _ServiceItem {
  final String title;
  final String subtitle;
  final String tag;
  final IconData icon;
  final LinearGradient gradient;
  final Color bgTint;
  final Widget destination;

  const _ServiceItem({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.icon,
    required this.gradient,
    required this.bgTint,
    required this.destination,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Main Screen
// ─────────────────────────────────────────────────────────────────────────────
class docservice extends StatefulWidget {
  const docservice({super.key, required this.title});
  final String title;

  @override
  State<docservice> createState() => _docserviceState();
}

class _docserviceState extends State<docservice>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<Animation<double>>   _fades;
  late List<Animation<Offset>>   _slides;

  final _services = const [
    _ServiceItem(
      title: 'Find Doctors',
      subtitle: 'Browse verified mental health professionals and specialists',
      tag: 'Recommended',
      icon: Icons.local_hospital_outlined,
      gradient: _T.violetGrad,
      bgTint: Color(0xFFF0EFFE),
      destination: UserViewDoctor(title: ''),
    ),
    _ServiceItem(
      title: 'My Bookings',
      subtitle: 'View and manage all your upcoming session requests',
      tag: 'Active',
      icon: Icons.event_note_rounded,
      gradient: _T.skyGrad,
      bgTint: Color(0xFFEBF7FF),
      destination: ViewBookingStatus(title: ''),
    ),
    _ServiceItem(
      title: 'Approved Sessions',
      subtitle: 'See confirmed appointments ready for your next step',
      tag: 'Confirmed',
      icon: Icons.verified_rounded,
      gradient: _T.emeraldGrad,
      bgTint: Color(0xFFEAFDF6),
      destination: ViewBookingApprooved(title: ''),
    ),
    _ServiceItem(
      title: 'Chat Support',
      subtitle: 'Reach out to our support team for questions or concerns',
      tag: 'Support',
      icon: Icons.support_agent_rounded,
      gradient: _T.tealGrad,
      bgTint: Color(0xFFEBFBF9),
      destination: SentComplaints(title: ''),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Staggered animations per card
    _fades  = List.generate(_services.length, (i) {
      final start = i * 0.15;
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _ctrl,
          curve: Interval(start, (start + 0.5).clamp(0, 1), curve: Curves.easeOut),
        ),
      );
    });

    _slides = List.generate(_services.length, (i) {
      final start = i * 0.15;
      return Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _ctrl,
          curve: Interval(start, (start + 0.5).clamp(0, 1), curve: Curves.easeOut),
        ),
      );
    });

    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _navigate(Widget dest) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => dest,
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 340),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const WellnessHomeScreen()),
        );
        return false;
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(context),
        body: Stack(
          children: [
            // ── Background gradient ──────────────────────────────────
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(gradient: _T.bgGrad),
            ),

            // ── Depth blobs ──────────────────────────────────────────
            _blob(top: -80,  left: -80,  size: 240,
                color: const Color(0xFFBDB4FF).withOpacity(0.42)),
            _blob(top: size.height * 0.35, right: -100, size: 210,
                color: const Color(0xFFA5E9FF).withOpacity(0.35)),
            _blob(bottom: -90, left: -60, size: 260,
                color: const Color(0xFFFDA4AF).withOpacity(0.28)),
            _blob(bottom: -40, right: -50, size: 200,
                color: const Color(0xFFBBF7D0).withOpacity(0.32)),

            // ── Content ──────────────────────────────────────────────
            SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Header
                  SliverToBoxAdapter(child: _buildHeader()),

                  // Hero banner card
                  SliverToBoxAdapter(child: _buildHeroBanner()),

                  // Service cards
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: FadeTransition(
                            opacity: _fades[i],
                            child: SlideTransition(
                              position: _slides[i],
                              child: _ServiceCard(
                                service: _services[i],
                                onTap: () => _navigate(_services[i].destination),
                              ),
                            ),
                          ),
                        ),
                        childCount: _services.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── App bar ───────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: AppBar(
            backgroundColor: _T.cardWhite.withOpacity(0.55),
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            leading: Padding(
              padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
              child: GestureDetector(
                onTap: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const WellnessHomeScreen())),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.70),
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
              'Explore Support',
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
                        color: Colors.white.withOpacity(0.70),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.60), width: 1),
                      ),
                      child: const Icon(Icons.tune_rounded,
                          size: 18, color: _T.violet),
                    ),
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: Colors.white.withOpacity(0.40),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Page header ───────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 24, color: _T.textDark,
                  fontWeight: FontWeight.w800, letterSpacing: -0.5, height: 1.2),
              children: [
                const TextSpan(text: 'Choose Your\n'),
                TextSpan(text: 'Support Path ', style: TextStyle(
                    foreground: Paint()
                      ..shader = LinearGradient(
                          colors: [_T.violet, _T.teal]).createShader(
                          const Rect.fromLTWH(0, 0, 200, 30)))),
                const TextSpan(text: '🌿'),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'All the care you need, in one calm place.',
            style: TextStyle(fontSize: 13.5, color: _T.textMuted, height: 1.4),
          ),
        ],
      ),
    );
  }

  // ── Hero banner ───────────────────────────────────────────────────────────
  Widget _buildHeroBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _T.violet.withOpacity(0.88),
                  _T.teal.withOpacity(0.80),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: _T.violet.withOpacity(0.28),
                    blurRadius: 30, offset: const Offset(0, 12)),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('✨ New',
                            style: TextStyle(fontSize: 11,
                                color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 10),
                      const Text('Your Wellness\nJourney Starts Here',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800,
                              color: Colors.white, height: 1.25,
                              letterSpacing: -0.3)),
                      const SizedBox(height: 8),
                      const Text('Trusted care from certified professionals',
                          style: TextStyle(
                              fontSize: 12, color: Colors.white70, height: 1.4)),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('Get Started →',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700,
                                color: _T.violet)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  children: [
                    _statPill('50+', 'Doctors'),
                    const SizedBox(height: 10),
                    _statPill('4.9★', 'Rating'),
                    const SizedBox(height: 10),
                    _statPill('24/7', 'Support'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statPill(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.30), width: 1),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
          Text(label, style: const TextStyle(fontSize: 9, color: Colors.white70)),
        ],
      ),
    );
  }

  // ── Blob ──────────────────────────────────────────────────────────────────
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
// Service Card
// ─────────────────────────────────────────────────────────────────────────────
class _ServiceCard extends StatefulWidget {
  final _ServiceItem service;
  final VoidCallback onTap;
  const _ServiceCard({required this.service, required this.onTap});

  @override
  State<_ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<_ServiceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double>   _scale;
  late Animation<double>   _shadow;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 130), lowerBound: 0, upperBound: 1);
    _scale  = Tween<double>(begin: 1.0, end: 0.965)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut));
    _shadow = Tween<double>(begin: 1.0, end: 0.4)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _pressCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    return GestureDetector(
      onTapDown: (_) { _pressCtrl.forward(); HapticFeedback.lightImpact(); },
      onTapUp:   (_) { _pressCtrl.reverse(); widget.onTap(); },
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
                      color: s.gradient.colors.first.withOpacity(
                          0.12 * _shadow.value),
                      blurRadius: 24 * _shadow.value,
                      offset: Offset(0, 10 * _shadow.value),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.90),
                      blurRadius: 1,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // ── Icon orb ────────────────────────────────────
                    Container(
                      width: 58, height: 58,
                      decoration: BoxDecoration(
                        color: s.bgTint,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: s.gradient.colors.first.withOpacity(0.15),
                            width: 1),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: ShaderMask(
                              shaderCallback: (r) =>
                                  s.gradient.createShader(r),
                              child: Icon(s.icon,
                                  size: 28, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 16),

                    // ── Text content ────────────────────────────────
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(s.title,
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w700,
                                      color: _T.textDark, letterSpacing: -0.3)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: s.gradient.colors.first.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(s.tag,
                                    style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        color: s.gradient.colors.first)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(s.subtitle,
                              style: const TextStyle(
                                  fontSize: 12.5, color: _T.textMuted, height: 1.4),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // ── Arrow ───────────────────────────────────────
                    Container(
                      width: 34, height: 34,
                      decoration: BoxDecoration(
                        gradient: s.gradient,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                              color: s.gradient.colors.first.withOpacity(0.28),
                              blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: Colors.white),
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
}
//
//
// import 'dart:convert';
//
// import 'package:aimental_wellness/solvepuzzle.dart';
// import 'package:aimental_wellness/solvepuzzle2.dart';
// import 'package:aimental_wellness/viewapprovedbooking.dart';
// import 'package:aimental_wellness/viewbookingstatus.dart';
// import 'package:aimental_wellness/viewdoctor.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// import 'home.dart';
// import 'sentcomplaints.dart';
//
// void main() {
//   runApp(const ViewHouseApp());
// }
//
// class ViewHouseApp extends StatelessWidget {
//   const ViewHouseApp({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       home: docservice(title: 'View Users'),
//     );
//   }
// }
//
// class docservice extends StatefulWidget {
//   const docservice({super.key, required this.title});
//   final String title;
//
//   @override
//   State<docservice> createState() => _docserviceState();
// }
//
// class _docserviceState extends State<docservice> {
//   List<Map<String, dynamic>> users = [];
//   List<Map<String, dynamic>> filteredUsers = [];
//   List<String> nameSuggestions = [];
//
//   @override
//   void initState() {
//     super.initState();
//     // viewUsers("");
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//         onWillPop: () async {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const WellnessHomeScreen()),
//           );
//           return false; // Prevent default pop
//         },
//         child:Scaffold(
//           appBar: AppBar(
//             backgroundColor: Color.fromARGB(255, 232, 177, 61),
//             title: Text('Search by name'),
//           ),
//           body: Column(
//             children: [
//               ElevatedButton(onPressed: (){
//                 Navigator.push(context, MaterialPageRoute(builder: (context)=>UserViewDoctor(title: '',)));
//               }, child: Text("DOCTORS")),
//               ElevatedButton(onPressed: (){
//                 Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewBookingStatus(title: '',)));
//               }, child: Text("BOOKINGS")),
//               ElevatedButton(onPressed: (){
//                 Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewBookingApprooved(title: '',)));
//               }, child: Text("APPROVED")),
//             ],
//           )
//
//
//
//         ));
//   }
// }
