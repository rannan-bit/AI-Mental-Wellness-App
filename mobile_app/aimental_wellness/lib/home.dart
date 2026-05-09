import 'dart:convert';
import 'dart:ui' as ui;
import 'package:aimental_wellness/puzzle_type1.dart';
import 'package:aimental_wellness/viewdiary.dart';
import 'package:aimental_wellness/viewsuggestion.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'bot.dart';
import 'chatbot.dart';
import 'doctorside.dart';
import 'sentfeedback.dart';
import 'viewapprovedbooking.dart';
import 'viewbookingstatus.dart';
import 'changepassword.dart';
import 'login.dart';
import 'viewpuzzle.dart';
import 'viewexercise.dart';
import 'diary%20page.dart';
import 'user_view_word_rearragment.dart';
import 'viewreply.dart';
import 'userviewprofile.dart';
import 'viewdoctor.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design Tokens
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  // Palette
  static const lavender    = Color(0xFFE8E4FF);
  static const babyBlue    = Color(0xFFDCF0FF);
  static const mint        = Color(0xFFDEFFF5);
  static const powderPink  = Color(0xFFFFE8F3);
  static const coolWhite   = Color(0xFFF6F8FC);

  static const violet      = Color(0xFF6366F1);
  static const violetLight = Color(0xFF818CF8);
  static const teal        = Color(0xFF14B8A6);
  static const rose        = Color(0xFFF43F5E);
  static const amber       = Color(0xFFF59E0B);
  static const sky         = Color(0xFF0EA5E9);
  static const emerald     = Color(0xFF10B981);
  static const fuchsia     = Color(0xFFD946EF);

  static const textDark    = Color(0xFF1A1A2E);
  static const textMid     = Color(0xFF4A4A6A);
  static const textMuted   = Color(0xFF94A3B8);
  static const cardWhite   = Color(0xFFFDFDFF);

  // Gradients
  static const bgGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.3, 0.65, 1.0],
    colors: [lavender, babyBlue, mint, coolWhite],
  );

  static const violetGrad = LinearGradient(
    colors: [violet, teal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const roseGrad = LinearGradient(
    colors: [Color(0xFFFF6B9D), Color(0xFFF43F5E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const amberGrad = LinearGradient(
    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const skyGrad = LinearGradient(
    colors: [Color(0xFF38BDF8), Color(0xFF0EA5E9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const emeraldGrad = LinearGradient(
    colors: [Color(0xFF34D399), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const fuchsiaGrad = LinearGradient(
    colors: [Color(0xFFE879F9), Color(0xFFD946EF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Main Screen
// ─────────────────────────────────────────────────────────────────────────────
class WellnessHomeScreen extends StatefulWidget {
  const WellnessHomeScreen({super.key});

  @override
  State<WellnessHomeScreen> createState() => _WellnessHomeScreenState();
}

class _WellnessHomeScreenState extends State<WellnessHomeScreen>
    with TickerProviderStateMixin {
  int _navIndex       = 0;
  int _selectedMood   = -1;
  String _userName    = 'Friend';
  bool _didAnimate    = false;

  late AnimationController _headerCtrl;
  late AnimationController _cardsCtrl;
  late Animation<double>   _headerFade;
  late Animation<Offset>   _headerSlide;
  late Animation<double>   _cardsFade;
  late Animation<Offset>   _cardsSlide;



  String name_ = "";
  String photo_ = "";
  bool isLoading = true;


  // --- API LOGIC ---
  void _fetchProfileData() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();
    String lid = sh.getString('lid').toString();
    String img = sh.getString('img_url').toString();

    final urls = Uri.parse('$url/userviewprofile/');

    try {
      final response = await http.post(urls, body: {'lid': lid});

      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);

        if (jsonData['status'] == 'ok') {
          setState(() {
            name_ = jsonData['name'] ?? "User";
            photo_ = img + (jsonData['photo'] ?? "");
            isLoading = false;
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Connection Error: $e");
      setState(() => isLoading = false);
    }
  }



  // Mood options
  final _moods = [
    _MoodItem('😄', 'Great',   const Color(0xFF34D399)),
    _MoodItem('🙂', 'Good',    const Color(0xFF60A5FA)),
    _MoodItem('😐', 'Okay',    const Color(0xFFFBBF24)),
    _MoodItem('😔', 'Low',     const Color(0xFFF87171)),
    _MoodItem('😰', 'Anxious', const Color(0xFFC084FC)),
  ];

  // Recent activity
  // final _recentActivity = [
  //   _ActivityItem(Icons.psychology_alt_outlined, 'AI Chat Session',
  //       '2 min ago', _T.violet),
  //   _ActivityItem(Icons.self_improvement_rounded, 'Breathing Exercise',
  //       '1 hr ago', _T.teal),
  //   _ActivityItem(Icons.edit_note_rounded, 'Diary Entry',
  //       'Yesterday', _T.rose),
  //   _ActivityItem(Icons.extension_rounded, 'Puzzle Completed',
  //       'Yesterday', _T.amber),
  // ];

  @override
  void initState() {
    super.initState();
    _fetchProfileData();


    _headerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _cardsCtrl  = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    _headerFade  = CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(begin: const Offset(0, -0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));
    _cardsFade   = CurvedAnimation(parent: _cardsCtrl,  curve: Curves.easeOut);
    _cardsSlide  = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardsCtrl, curve: Curves.easeOut));

    Future.delayed(const Duration(milliseconds: 100), () {
      _headerCtrl.forward();
      Future.delayed(const Duration(milliseconds: 250), () => _cardsCtrl.forward());
    });
  }



  @override
  void dispose() {
    _headerCtrl.dispose();
    _cardsCtrl.dispose();
    super.dispose();
  }

  // ── Nav destinations ───────────────────────────────────────────────────────
  void _onNavTap(int i) {
    setState(() => _navIndex = i);
    if (i == 1) _push(const docservice(title: '',));
    if (i == 2) _push(const ViewComplaints(title: ''));
    if (i == 3) _push(const ViewProfilePage(title: ''));
  }

  void _push(Widget page) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => page));

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // ── Background gradient ────────────────────────────────────
          Container(
            width: double.infinity, height: double.infinity,
            decoration: const BoxDecoration(gradient: _T.bgGrad),
          ),

          // ── Depth blobs ────────────────────────────────────────────
          _blob(top: -90,  left: -90,  size: 260,
              color: const Color(0xFFC7D2FE).withOpacity(0.45)),
          _blob(top: size.height * 0.22, right: -110, size: 230,
              color: const Color(0xFFA5F3FC).withOpacity(0.38)),
          _blob(top: size.height * 0.55, left: -70, size: 200,
              color: const Color(0xFFBBF7D0).withOpacity(0.32)),
          _blob(bottom: -100, right: -60, size: 290,
              color: const Color(0xFFFDA4AF).withOpacity(0.30)),

          // ── Main scroll content ────────────────────────────────────
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Header
                SliverToBoxAdapter(child: _buildHeader()),

                // Mood section
                SliverToBoxAdapter(
                  child: FadeTransition(opacity: _cardsFade,
                      child: SlideTransition(position: _cardsSlide,
                          child: _buildMoodSection())),
                ),

                // Quick actions
                SliverToBoxAdapter(
                  child: FadeTransition(opacity: _cardsFade,
                      child: SlideTransition(position: _cardsSlide,
                          child: _buildQuickActions())),
                ),

                // All features grid
                SliverToBoxAdapter(
                  child: FadeTransition(opacity: _cardsFade,
                      child: SlideTransition(position: _cardsSlide,
                          child: _buildAllFeatures())),
                ),

                // Recent activity
                // SliverToBoxAdapter(
                //   child: FadeTransition(opacity: _cardsFade,
                //       child: SlideTransition(position: _cardsSlide,
                //           child: _buildRecentActivity())),
                // ),

                // Bottom padding for nav bar
                const SliverToBoxAdapter(child: SizedBox(height: 110)),
              ],
            ),
          ),
        ],
      ),

      // ── Bottom Nav ─────────────────────────────────────────────────────────
      bottomNavigationBar: _buildBottomNav(),

      // ── FAB ───────────────────────────────────────────────────────────────
      floatingActionButton: _buildFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  // ── Blurred blob ────────────────────────────────────────────────────────────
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

  // ── Header ──────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return FadeTransition(
      opacity: _headerFade,
      child: SlideTransition(
        position: _headerSlide,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('Hi, ', style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w400,
                          color: _T.textMid)),
                      Text(name_, style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800,
                          color: _T.textDark, letterSpacing: -0.4)),
                      const Text(' 👋', style: TextStyle(fontSize: 26)),
                    ]),
                    const SizedBox(height: 4),
                    const Text('How are you feeling today?',
                        style: TextStyle(fontSize: 14, color: _T.textMuted,
                            letterSpacing: 0.1)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Notification bell
              _glassCircle(
                size: 46,
                child: Stack(
                  children: [
                    const Center(child: Icon(Icons.notifications_outlined,
                        color: _T.textDark, size: 22)),
                    Positioned(top: 10, right: 10,
                        child: Container(width: 7, height: 7,
                            decoration: BoxDecoration(
                                color: _T.rose,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 1.5)))),
                  ],
                ),
                onTap: () {},
              ),
              const SizedBox(width: 10),
              // Profile avatar
              GestureDetector(
                onTap: () => _push(const ViewProfilePage(title: '')),
                child: CircleAvatar(
                  radius: 24, // smaller for header
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: photo_.isNotEmpty
                      ? NetworkImage(photo_)
                      : null,
                  child: photo_.isEmpty
                      ? const Icon(Icons.person, color: Colors.grey)
                      : null,
                ),
              ),
              // GestureDetector(
              //   onTap: () => _push(const ViewProfilePage(title: '')),
              //   child: Container(
              //     width: 46, height: 46,
              //     decoration: BoxDecoration(
              //       shape: BoxShape.circle,
              //       gradient: const LinearGradient(
              //           colors: [_T.violet, _T.teal],
              //           begin: Alignment.topLeft, end: Alignment.bottomRight),
              //       boxShadow: [BoxShadow(color: _T.violet.withOpacity(0.30),
              //           blurRadius: 12, offset: const Offset(0, 4))],
              //     ),
              //     child: const Icon(Icons.person_rounded,
              //         color: Colors.white, size: 24),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Daily quote card ─────────────────────────────────────────────────────────
  Widget _buildDailyQuote() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: _glassCard(
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                    colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)]),
              ),
              child: const Icon(Icons.format_quote_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                '"Small steps every day lead to big changes."',
                style: TextStyle(
                    fontStyle: FontStyle.italic, color: _T.textMid,
                    fontSize: 13, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Mood section ─────────────────────────────────────────────────────────────
  Widget _buildMoodSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Your Mood Today'),
          const SizedBox(height: 14),
          _glassCard(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tap to select how you feel right now',
                    style: TextStyle(fontSize: 12, color: _T.textMuted)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(_moods.length, (i) {
                    final selected = _selectedMood == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedMood = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? _moods[i].color.withOpacity(0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: selected
                              ? Border.all(
                              color: _moods[i].color.withOpacity(0.50),
                              width: 1.5)
                              : Border.all(color: Colors.transparent),
                        ),
                        child: Column(
                          children: [
                            AnimatedScale(
                              scale: selected ? 1.20 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Text(_moods[i].emoji,
                                  style: const TextStyle(fontSize: 26)),
                            ),
                            const SizedBox(height: 6),
                            Text(_moods[i].label,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: selected
                                        ? FontWeight.w700 : FontWeight.w400,
                                    color: selected
                                        ? _moods[i].color : _T.textMuted)),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
                if (_selectedMood >= 0) ...[
                  const SizedBox(height: 14),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _moods[_selectedMood].color.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(children: [
                      Icon(Icons.favorite_rounded, size: 14,
                          color: _moods[_selectedMood].color),
                      const SizedBox(width: 8),
                      Text(
                        'Logged: ${_moods[_selectedMood].label} today',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: _moods[_selectedMood].color),
                      ),
                    ]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Quick actions ─────────────────────────────────────────────────────────
  Widget _buildQuickActions() {
    final actions = [
      _QuickAction('Chat with AI', Icons.psychology_rounded, _T.violetGrad,
              () => _push(const GenerativeChatPage())),
      _QuickAction('Book Doctor', Icons.medical_services_rounded, _T.skyGrad,
              () => _push(const UserViewDoctor(title: ''))),
      _QuickAction('Exercises', Icons.self_improvement_rounded, _T.emeraldGrad,
              () => _push(const ViewExercisePage(title: ''))),
      _QuickAction('My Diary', Icons.edit_note_rounded, _T.roseGrad,
              () => _push(const DiaryPage())),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Quick Actions'),
          const SizedBox(height: 14),
          Row(
            children: actions.map((a) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                    right: a != actions.last ? 11 : 0),
                child: _QuickActionCard(action: a),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }

  // ── All features ──────────────────────────────────────────────────────────
  Widget _buildAllFeatures() {
    final features = [
      _FeatureItem('Find Doctors', Icons.local_hospital_outlined,
          _T.skyGrad, const UserViewDoctor(title: '')),
      _FeatureItem('My Bookings', Icons.event_note_rounded,
          _T.amberGrad, const ViewBookingStatus(title: '')),
      _FeatureItem('Approved', Icons.verified_rounded,
          _T.emeraldGrad, const ViewBookingApprooved(title: '')),
      _FeatureItem('Puzzle', Icons.extension_rounded,
          _T.fuchsiaGrad, const viewpuzzle(title: '')),
      // _FeatureItem('New Puzzle', Icons.extension_rounded,
      //     _T.fuchsiaGrad, const PuzzleGame()),
      _FeatureItem('Word Game', Icons.text_fields_rounded,
          _T.violetGrad, const WordRearrangement()),
      _FeatureItem('Chat Support', Icons.support_agent_rounded,
          _T.skyGrad, const ViewComplaints(title: '')),
      _FeatureItem('Diary', Icons.edit_note_rounded,
          _T.skyGrad, const Viewdiary(title: '')),
      _FeatureItem('Feedback', Icons.rate_review_outlined,
          _T.roseGrad, const SentFeedback(title: '')),
      _FeatureItem('Security', Icons.shield_outlined,
          _T.amberGrad, const ChangePassword(title: '')),
      _FeatureItem('View Suggestions', Icons.shield_outlined,
          _T.amberGrad, const EmotionSuggestionsPage()),
      _FeatureItem('Logout', Icons.logout_rounded,
          const LinearGradient(colors: [Color(0xFF94A3B8), Color(0xFF64748B)]),
          const MyLoginPage(title: '')),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('All Features'),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemCount: features.length,
            itemBuilder: (_, i) => _FeatureCard(feature: features[i]),
          ),
        ],
      ),
    );
  }

  // ── Recent activity ─────────────────────────────────────────────────────────
  // Widget _buildRecentActivity() {
  //   return Padding(
  //     padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _sectionTitle('Recent Activity'),
  //         const SizedBox(height: 14),
  //         _glassCard(
  //           padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
  //           child: Column(
  //             children: _recentActivity.map((a) {
  //               final isLast = a == _recentActivity.last;
  //               return Column(
  //                 children: [
  //                   Padding(
  //                     padding: const EdgeInsets.symmetric(vertical: 12),
  //                     child: Row(children: [
  //                       Container(
  //                         width: 42, height: 42,
  //                         decoration: BoxDecoration(
  //                           color: a.color.withOpacity(0.12),
  //                           borderRadius: BorderRadius.circular(12),
  //                         ),
  //                         child: Icon(a.icon, color: a.color, size: 20),
  //                       ),
  //                       const SizedBox(width: 14),
  //                       Expanded(child: Text(a.label,
  //                           style: const TextStyle(
  //                               fontSize: 14, fontWeight: FontWeight.w600,
  //                               color: _T.textDark))),
  //                       Text(a.time,
  //                           style: const TextStyle(
  //                               fontSize: 11, color: _T.textMuted)),
  //                     ]),
  //                   ),
  //                   if (!isLast)
  //                     const Divider(height: 1, color: Color(0xFFEEF1F8)),
  //                 ],
  //               );
  //             }).toList(),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // ── Bottom navigation ──────────────────────────────────────────────────────
  Widget _buildBottomNav() {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: _T.cardWhite.withOpacity(0.82),
            border: Border(top: BorderSide(
                color: Colors.white.withOpacity(0.60), width: 1)),
            boxShadow: [
              BoxShadow(color: _T.violet.withOpacity(0.06),
                  blurRadius: 20, offset: const Offset(0, -4)),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 66,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(0, Icons.home_rounded, 'Home'),
                  _navItem(1, Icons.medical_services_rounded, 'Doctor'),
                  const SizedBox(width: 60), // FAB space
                  _navItem(2, Icons.report_problem_rounded, 'Complaints'),
                  _navItem(3, Icons.person_rounded, 'Profile'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData icon, String label) {
    final active = _navIndex == idx;
    return GestureDetector(
      onTap: () => _onNavTap(idx),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: active ? _T.violet.withOpacity(0.12) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon,
                  size: 22,
                  color: active ? _T.violet : _T.textMuted),
            ),
            const SizedBox(height: 3),
            Text(label,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    color: active ? _T.violet : _T.textMuted)),
          ],
        ),
      ),
    );
  }

  // ── FAB ───────────────────────────────────────────────────────────────────
  Widget _buildFab() {
    return Container(
      width: 58, height: 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
            colors: [_T.violet, _T.teal],
            begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [
          BoxShadow(color: _T.violet.withOpacity(0.40),
              blurRadius: 20, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _push(const GenerativeChatPage()),
          child: const Icon(Icons.psychology_rounded,
              color: Colors.white, size: 28),
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Widget _sectionTitle(String title) {
    return Row(children: [
      Container(
        width: 4, height: 18,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [_T.violet, _T.teal],
              begin: Alignment.topCenter, end: Alignment.bottomCenter),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      const SizedBox(width: 9),
      Text(title,
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700,
              color: _T.textDark, letterSpacing: -0.2)),
    ]);
  }

  Widget _glassCard({required Widget child,
    EdgeInsetsGeometry? padding, double radius = 20}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding ?? const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _T.cardWhite.withOpacity(0.72),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withOpacity(0.70), width: 1.4),
            boxShadow: [
              BoxShadow(color: _T.violet.withOpacity(0.05),
                  blurRadius: 30, offset: const Offset(0, 10)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _glassCircle({required Widget child, required double size,
    VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: ClipOval(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            width: size, height: size,
            decoration: BoxDecoration(
              color: _T.cardWhite.withOpacity(0.65),
              shape: BoxShape.circle,
              border: Border.all(
                  color: Colors.white.withOpacity(0.70), width: 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _QuickActionCard extends StatefulWidget {
  final _QuickAction action;
  const _QuickActionCard({required this.action});

  @override
  State<_QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<_QuickActionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 120), lowerBound: 0, upperBound: 1);
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final a = widget.action;
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp:   (_) { _ctrl.reverse(); a.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              height: 90,
              decoration: BoxDecoration(
                color: _T.cardWhite.withOpacity(0.70),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: Colors.white.withOpacity(0.65), width: 1.2),
                boxShadow: [
                  BoxShadow(color: _T.violet.withOpacity(0.06),
                      blurRadius: 16, offset: const Offset(0, 6)),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      gradient: a.gradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: (a.gradient.colors.first).withOpacity(0.30),
                          blurRadius: 10, offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(a.icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(a.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 10.5, fontWeight: FontWeight.w600,
                          color: _T.textDark),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatefulWidget {
  final _FeatureItem feature;
  const _FeatureCard({required this.feature});

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 120), lowerBound: 0, upperBound: 1);
    _scale = Tween<double>(begin: 1.0, end: 0.92).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final f = widget.feature;
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp:   (_) {
        _ctrl.reverse();
        Navigator.push(context, MaterialPageRoute(builder: (_) => f.dest));
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              decoration: BoxDecoration(
                color: _T.cardWhite.withOpacity(0.70),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: Colors.white.withOpacity(0.65), width: 1.2),
                boxShadow: [
                  BoxShadow(color: _T.violet.withOpacity(0.05),
                      blurRadius: 14, offset: const Offset(0, 5)),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      gradient: f.gradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: (f.gradient.colors.first).withOpacity(0.28),
                          blurRadius: 10, offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(f.icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(f.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w600,
                            color: _T.textDark, height: 1.3),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data models
// ─────────────────────────────────────────────────────────────────────────────
class _MoodItem {
  final String emoji, label;
  final Color color;
  const _MoodItem(this.emoji, this.label, this.color);
}

class _QuickAction {
  final String label;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;
  const _QuickAction(this.label, this.icon, this.gradient, this.onTap);
}

class _FeatureItem {
  final String label;
  final IconData icon;
  final LinearGradient gradient;
  final Widget dest;
  const _FeatureItem(this.label, this.icon, this.gradient, this.dest);
}

class _ActivityItem {
  final IconData icon;
  final String label, time;
  final Color color;
  const _ActivityItem(this.icon, this.label, this.time, this.color);
}
// import 'package:aimental_wellness/diary%20page.dart';
// import 'package:aimental_wellness/user_view_word_rearragment.dart';
// import 'package:aimental_wellness/viewexercise.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'chatbot.dart';
// import 'sentfeedback.dart';
// import 'viewapprovedbooking.dart';
// import 'viewbookingstatus.dart';
// import 'changepassword.dart';
// import 'login.dart';
// import 'viewpuzzle.dart';
// import 'viewreply.dart';
// import 'userviewprofile.dart';
// import 'viewdoctor.dart';
//
// class WellnessHomeScreen extends StatefulWidget {
//   const WellnessHomeScreen({super.key});
//
//   @override
//   State<WellnessHomeScreen> createState() => _WellnessHomeScreenState();
// }
//
// class _WellnessHomeScreenState extends State<WellnessHomeScreen> {
//   final Color primaryTeal = const Color(0xFF4DB6AC);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF7F9FB),
//       body: Stack(
//         children: [
//           // 1. TOP BACKGROUND DECOR
//           Container(
//             height: 220,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [primaryTeal, primaryTeal.withOpacity(0.7)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: const BorderRadius.only(
//                 bottomLeft: Radius.circular(40),
//                 bottomRight: Radius.circular(40),
//               ),
//             ),
//           ),
//
//           SafeArea(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // 2. HEADER SECTION
//                 Padding(
//                   padding: const EdgeInsets.all(25.0),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: const [
//                           Text(
//                             'Hello there,',
//                             style: TextStyle(color: Colors.white70, fontSize: 16),
//                           ),
//                           Text(
//                             'Wellness Hub',
//                             style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
//                           ),
//                         ],
//                       ),
//                       GestureDetector(
//                         onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ViewProfilePage(title: ''))),
//                         child: const CircleAvatar(
//                           radius: 28,
//                           backgroundColor: Colors.white24,
//                           child: Icon(Icons.person, color: Colors.white, size: 30),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // 3. DAILY QUOTE / STATUS CARD
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 25),
//                   child: Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(25),
//                       boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))],
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(Icons.spa, color: primaryTeal, size: 40),
//                         const SizedBox(width: 15),
//                         const Expanded(
//                           child: Text(
//                             '"Small steps every day lead to big changes."',
//                             style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black54),
//                           ),
//                         )
//                       ],
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 30),
//                 const Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 25),
//                   child: Text(
//                     'Your Wellness Menu',
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
//                   ),
//                 ),
//                 const SizedBox(height: 15),
//
//                 // 4. GRID OF ACTIONS
//                 Expanded(
//                   child: GridView.count(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     crossAxisCount: 2,
//                     crossAxisSpacing: 15,
//                     mainAxisSpacing: 15,
//                     childAspectRatio: 1.1,
//                     children: [
//                       _buildAction(context, 'Find Doctors', Icons.medical_services_outlined, Colors.blue, const UserViewDoctor(title: '')),
//                       _buildAction(context, 'My Bookings', Icons.event_note_rounded, Colors.orange, const ViewBookingStatus(title: '')),
//                       _buildAction(context, 'Approved', Icons.check_circle_outline, Colors.green, const ViewBookingApprooved(title: '')),
//                       _buildAction(context, 'Puzzle', Icons.check_circle_outline, Colors.green, const viewpuzzle(title: '')),
//                       _buildAction(context, 'Exercise', Icons.check_circle_outline, Colors.green, const viewexercise(title: '')),
//                       _buildAction(context, 'Diary', Icons.check_circle_outline, Colors.green, const DiaryPage()),
//                       _buildAction(context, 'Word', Icons.check_circle_outline, Colors.green, const WordRearrangement()),
//                       _buildAction(context, 'Chat Support', Icons.support_agent_rounded, Colors.teal, const ViewComplaints(title: '')),
//                       _buildAction(context, 'Feedback', Icons.rate_review_outlined, Colors.purple, const SentFeedback(title: '')),
//                       _buildAction(context, 'Security', Icons.lock_outline_rounded, Colors.redAccent, const ChangePassword(title: '')),
//                       _buildAction(context, 'Logout', Icons.logout_rounded, Colors.grey, const MyLoginPage(title: '')),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: primaryTeal,
//         onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ChatScreen())),
//         child: const Icon(Icons.psychology, color: Colors.white, size: 30), // Brain/Psychology icon for AI Chat
//       ),
//     );
//   }
//
//   Widget _buildAction(BuildContext context, String title, IconData icon, Color color, Widget destination) {
//     return GestureDetector(
//       onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => destination)),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(25),
//           boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircleAvatar(
//               backgroundColor: color.withOpacity(0.1),
//               radius: 25,
//               child: Icon(icon, color: color, size: 28),
//             ),
//             const SizedBox(height: 12),
//             Text(
//               title,
//               style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }// import 'package:aimental_wellness/chatbot.dart';
// // import 'package:aimental_wellness/sentfeedback.dart';
// // import 'package:aimental_wellness/viewapprovedbooking.dart';
// // import 'package:aimental_wellness/viewbookingstatus.dart';
// // import 'package:flutter/material.dart';
// //
// // import 'changepassword.dart';
// // import 'login.dart';
// // import 'sentcomplaints.dart';
// // import 'userviewprofile.dart';
// // import 'viewdoctor.dart';
// // import 'viewreply.dart';
// //
// //
// // void main() {
// //   runApp(const MaterialApp(
// //     debugShowCheckedModeBanner: false,
// //     home: WellnessHomeScreen(),
// //   ));
// // }
// //
// // class WellnessHomeScreen extends StatefulWidget {
// //   const WellnessHomeScreen({super.key});
// //
// //   @override
// //   State<WellnessHomeScreen> createState() => _WellnessHomeScreenState();
// // }
// //
// // class _WellnessHomeScreenState extends State<WellnessHomeScreen> {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       // drawer: const Drawer(
// //       //   child: DrawerContent(),
// //       // ),
// //       appBar: AppBar(
// //         backgroundColor: Colors.white,
// //         elevation: 0,
// //         iconTheme: const IconThemeData(color: Colors.black87),
// //         // actions: const [
// //         //   Icon(Icons.notifications_none),
// //         //   SizedBox(width: 16),
// //         // ],
// //       ),
// //       backgroundColor: const Color(0xFFF5F6FA),
// //       body: Padding(
// //         padding: const EdgeInsets.all(20.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             const Row(
// //               children: [
// //                 CircleAvatar(
// //                   backgroundImage: AssetImage('assets/user.jpg'),
// //                   radius: 25,
// //                 ),
// //                 SizedBox(width: 12),
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       'Hi User,',
// //                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                     ),
// //                     Text(
// //                       'What do you want to do today?',
// //                       style: TextStyle(color: Colors.black54),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 30),
// //             Container(
// //               padding: const EdgeInsets.all(20),
// //               decoration: BoxDecoration(
// //                 color: Colors.white,
// //                 borderRadius: BorderRadius.circular(20),
// //               ),
// //               child: Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: const [
// //                   Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(''),
// //                       SizedBox(height: 6),
// //                       Text(
// //                         '',
// //                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                       ),
// //                     ],
// //                   ),
// //                   Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(''),
// //                       SizedBox(height: 6),
// //                       Text(
// //                         '',
// //                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                       ),
// //                     ],
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             const SizedBox(height: 25),
// //             const Text(
// //               'Quick Actions',
// //               style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
// //             ),
// //             const SizedBox(height: 15),
// //             Expanded(
// //               child: GridView.count(
// //                 crossAxisCount: 2,
// //                 crossAxisSpacing: 15,
// //                 mainAxisSpacing: 15,
// //                 children: [
// //                   ActionCard(
// //                     title: 'Profile',
// //                     color: Colors.pinkAccent,
// //                     icon: Icons.verified_user,
// //                     onTap: () {
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => ViewProfilePage(title: '')),
// //                       );
// //                     },
// //                   ),
// //                   ActionCard(
// //                     title: 'Change Password',
// //                     color: Colors.deepPurple,
// //                     icon: Icons.table_view_outlined,
// //                     onTap: () {
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => ChangePassword(title: '')),
// //                       );
// //                     },
// //                   ), ActionCard(
// //                     title: 'ViewDoctor',
// //                     color: Colors.deepPurple,
// //                     icon: Icons.table_view_outlined,
// //                     onTap: () {
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => UserViewDoctor(title: '')),
// //                       );
// //                     },
// //                   ),ActionCard(
// //                     title: 'complaint',
// //                     color: Colors.deepPurple,
// //                     icon: Icons.table_view_outlined,
// //                     onTap: () {
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => ViewComplaints(title: '')),
// //                       );
// //                     },
// //                   ),ActionCard(
// //                     title: 'feedback',
// //                     color: Colors.deepPurple,
// //                     icon: Icons.table_view_outlined,
// //                     onTap: () {
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => SentFeedback(title: '')),
// //                       );
// //                     },
// //                   ),ActionCard(
// //                     title: 'View Booking Status',
// //                     color: Colors.deepPurple,
// //                     icon: Icons.table_view_outlined,
// //                     onTap: () {
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => ViewBookingStatus(title: '')),
// //                       );
// //                     },
// //                   ),ActionCard(
// //                     title: 'View Approoved Booking',
// //                     color: Colors.deepPurple,
// //                     icon: Icons.table_view_outlined,
// //                     onTap: () {
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => ViewBookingApprooved(title: '')),
// //                       );
// //                     },
// //                   ),ActionCard(
// //                     title: 'Games',
// //                     color: Colors.deepPurple,
// //                     icon: Icons.table_view_outlined,
// //                     onTap: () {
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => ViewBookingApprooved(title: '')),
// //                       );
// //                     },
// //                   ),ActionCard(
// //                     title: 'logout',
// //                     color: Colors.deepPurple,
// //                     icon: Icons.table_view_outlined,
// //                     onTap: () {
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => MyLoginPage(title: '')),
// //                       );
// //                     },
// //                   ),
// //                 ],
// //               ),
// //             ),
// //
// //           ],
// //         ),
// //       ),
// //       floatingActionButton: FloatingActionButton(onPressed: (){
// //         Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(),));
// //       },child: Icon(Icons.chat),),
// //     );
// //   }
// // }
// //
// // class ActionCard extends StatelessWidget {
// //   final String title;
// //   final Color color;
// //   final IconData icon;
// //   final VoidCallback? onTap; // ADD this
// //
// //   const ActionCard({
// //     super.key,
// //     required this.title,
// //     required this.color,
// //     required this.icon,
// //     this.onTap, // ADD this
// //   });
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return GestureDetector(
// //       onTap: onTap, // USE this
// //       child: Container(
// //         padding: const EdgeInsets.all(16),
// //         decoration: BoxDecoration(
// //           color: color.withOpacity(0.1),
// //           borderRadius: BorderRadius.circular(20),
// //         ),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             CircleAvatar(
// //               backgroundColor: color,
// //               child: Icon(icon, color: Colors.white),
// //             ),
// //             const SizedBox(height: 10),
// //             Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
