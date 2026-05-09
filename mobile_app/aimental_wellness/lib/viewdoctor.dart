import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'home.dart';
import 'userviewschedule.dart';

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
  static const rose        = Color(0xFFF43F5E);
  static const emerald     = Color(0xFF10B981);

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
    colors: [Color(0xFF6366F1), Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const violetGrad = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const tealGrad = LinearGradient(
    colors: [Color(0xFF2DD4BF), Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────
class UserViewDoctor extends StatefulWidget {
  const UserViewDoctor({super.key, required this.title});
  final String title;

  @override
  State<UserViewDoctor> createState() => _UserViewDoctorState();
}

class _UserViewDoctorState extends State<UserViewDoctor>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _doctors        = [];
  List<Map<String, dynamic>> _filteredDoctors = [];
  bool _isLoading = true;
  bool _searchFocused = false;
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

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

    _searchFocus.addListener(
            () => setState(() => _searchFocused = _searchFocus.hasFocus));

    _fetchDoctors();
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  // ── Network ────────────────────────────────────────────────────────────────
  Future<void> _fetchDoctors() async {
    try {
      final sh   = await SharedPreferences.getInstance();
      final url  = sh.getString('url') ?? '';
      final img  = sh.getString('img_url') ?? '';

      final response =
      await http.post(Uri.parse('$url/userviewdoctor/'), body: {});
      final json = jsonDecode(response.body);

      if (json['status'] == 'ok') {
        final list = (json['data'] as List).map<Map<String, dynamic>>((item) => {
          'id'            : item['id'],
          'name'          : item['name'],
          'gender'        : item['gender'],
          'email'         : item['email'],
          'phone'         : item['phone'],
          'qualification' : item['qualification'],
          'post'          : item['post'],
          'photo'         : img + item['photo'],
        }).toList();

        if (mounted) {
          setState(() {
            _doctors         = list;
            _filteredDoctors = list;
            _isLoading       = false;
          });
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

  void _filterSearch(String q) {
    setState(() {
      _filteredDoctors = q.trim().isEmpty
          ? _doctors
          : _doctors
          .where((d) => d['name']
          .toString()
          .toLowerCase()
          .contains(q.toLowerCase()))
          .toList();
    });
  }

  void _openSchedule(Map<String, dynamic> doc) async {
    HapticFeedback.lightImpact();
    final sh = await SharedPreferences.getInstance();
    sh.setString('did', doc['id'].toString());
    if (!mounted) return;
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => const UserViewSchedule(title: 'Schedule'),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
                begin: const Offset(0.04, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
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
          _blob(top: -80,  left: -80,  size: 240,
              color: const Color(0xFFBDB4FF).withOpacity(0.42)),
          _blob(top: size.height * 0.30, right: -100, size: 220,
              color: const Color(0xFFA5E9FF).withOpacity(0.35)),
          _blob(bottom: -80, left: -60, size: 240,
              color: const Color(0xFFBBF7D0).withOpacity(0.32)),
          _blob(bottom: -60, right: -50, size: 200,
              color: const Color(0xFFFDA4AF).withOpacity(0.26)),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header area
                FadeTransition(
                  opacity: _headerFade,
                  child: SlideTransition(
                    position: _headerSlide,
                    child: Column(
                      children: [
                        _buildPageHeader(),
                        _buildSearchBar(),
                      ],
                    ),
                  ),
                ),

                // Stats row
                FadeTransition(
                  opacity: _headerFade,
                  child: _buildStatsRow(),
                ),

                const SizedBox(height: 8),

                // List / loader
                Expanded(
                  child: _isLoading
                      ? _buildLoader()
                      : _filteredDoctors.isEmpty
                      ? _buildEmpty()
                      : _buildList(),
                ),
              ],
            ),
          ),
        ],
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
                  MaterialPageRoute(builder: (_) => const WellnessHomeScreen()),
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
              'Health Specialists',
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
                      child: const Icon(Icons.tune_rounded,
                          size: 17, color: _T.violet),
                    ),
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1,
                  color: Colors.white.withOpacity(0.40)),
            ),
          ),
        ),
      ),
    );
  }

  // ── Page header ────────────────────────────────────────────────────────────
  Widget _buildPageHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(
                  fontSize: 23, fontWeight: FontWeight.w800,
                  color: _T.textDark, letterSpacing: -0.5, height: 1.2),
              children: [
                const TextSpan(text: 'Find Your\n'),
                TextSpan(
                  text: 'Perfect Specialist ',
                  style: TextStyle(
                    foreground: Paint()
                      ..shader = const LinearGradient(
                          colors: [_T.violet, _T.teal])
                          .createShader(const Rect.fromLTWH(0, 0, 220, 30)),
                  ),
                ),
                const TextSpan(text: '🩺'),
              ],
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Certified mental health professionals, ready for you.',
            style: TextStyle(
                fontSize: 13, color: _T.textMuted, height: 1.4),
          ),
        ],
      ),
    );
  }

  // ── Search bar ─────────────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: _T.cardWhite.withOpacity(0.80),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _searchFocused
                ? _T.violet.withOpacity(0.40)
                : Colors.white.withOpacity(0.70),
            width: _searchFocused ? 1.6 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _searchFocused
                  ? _T.violet.withOpacity(0.12)
                  : Colors.black.withOpacity(0.04),
              blurRadius: _searchFocused ? 20 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: TextField(
              controller: _searchCtrl,
              focusNode: _searchFocus,
              onChanged: _filterSearch,
              style: const TextStyle(
                  fontSize: 14, color: _T.textDark, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'Search by name…',
                hintStyle:
                const TextStyle(color: _T.textMuted, fontSize: 14),
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      gradient: _T.violetGrad,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.search_rounded,
                        color: Colors.white, size: 18),
                  ),
                ),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: _T.textMuted, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    _filterSearch('');
                  },
                )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 4),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Stats row ──────────────────────────────────────────────────────────────
  Widget _buildStatsRow() {
    if (_isLoading) return const SizedBox.shrink();
    final total    = _doctors.length;
    final showing  = _filteredDoctors.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 4),
      child: Row(
        children: [
          _statChip(Icons.person_outline_rounded,
              '$total Specialists', _T.violet),
          const SizedBox(width: 10),
          _statChip(Icons.visibility_outlined,
              'Showing $showing', _T.teal),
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
                fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }

  // ── Doctor list ────────────────────────────────────────────────────────────
  Widget _buildList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      itemCount: _filteredDoctors.length,
      itemBuilder: (_, i) {
        final delay = i * 60;
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 400 + delay),
          curve: Curves.easeOut,
          builder: (_, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, 20 * (1 - v)),
              child: child,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _DoctorCard(
              doc: _filteredDoctors[i],
              index: i,
              onTap: () => _openSchedule(_filteredDoctors[i]),
            ),
          ),
        );
      },
    );
  }

  // ── Loading ────────────────────────────────────────────────────────────────
  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60, height: 60,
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
              padding: EdgeInsets.all(14),
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2.5),
            ),
          ),
          const SizedBox(height: 14),
          const Text('Finding specialists…',
              style: TextStyle(fontSize: 14, color: _T.textMuted)),
        ],
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: _T.violet.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search_off_rounded,
                size: 34, color: _T.violet),
          ),
          const SizedBox(height: 16),
          const Text('No specialists found',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                  color: _T.textDark)),
          const SizedBox(height: 6),
          const Text('Try a different name or clear the search',
              style: TextStyle(fontSize: 13, color: _T.textMuted)),
        ],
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
// Doctor Card
// ─────────────────────────────────────────────────────────────────────────────
class _DoctorCard extends StatefulWidget {
  final Map<String, dynamic> doc;
  final int index;
  final VoidCallback onTap;
  const _DoctorCard({
    required this.doc,
    required this.index,
    required this.onTap,
  });

  @override
  State<_DoctorCard> createState() => _DoctorCardState();
}

class _DoctorCardState extends State<_DoctorCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double>   _scale;
  late Animation<double>   _shadowOpacity;

  // Cycle through accent gradients for variety
  static const _gradients = [
    _T.violetGrad,
    _T.tealGrad,
    LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF0EA5E9)]),
    LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)]),
    LinearGradient(colors: [Color(0xFF34D399), Color(0xFF10B981)]),
    LinearGradient(colors: [Color(0xFFF87171), Color(0xFFF43F5E)]),
  ];

  LinearGradient get _accentGrad =>
      _gradients[widget.index % _gradients.length];

  Color get _accentColor =>
      _accentGrad.colors.first;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 120),
        lowerBound: 0, upperBound: 1);
    _scale = Tween<double>(begin: 1.0, end: 0.968)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut));
    _shadowOpacity = Tween<double>(begin: 1.0, end: 0.35)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _pressCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doc;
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
                      color: _accentColor
                          .withOpacity(0.10 * _shadowOpacity.value),
                      blurRadius: 22 * _shadowOpacity.value,
                      offset: Offset(0, 10 * _shadowOpacity.value),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.85),
                      blurRadius: 1,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    // ── Avatar ─────────────────────────────────────
                    _buildAvatar(doc['photo']),
                    const SizedBox(width: 16),

                    // ── Info ───────────────────────────────────────
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doc['name'],
                              style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: _T.textDark,
                                  letterSpacing: -0.2)),
                          const SizedBox(height: 4),
                          // Qualification chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _accentColor.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(doc['qualification'],
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _accentColor)),
                          ),
                          const SizedBox(height: 5),
                          Row(children: [
                            const Icon(Icons.work_outline_rounded,
                                size: 12, color: _T.textMuted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(doc['post'],
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: _T.textMuted,
                                      height: 1.3),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ]),
                          const SizedBox(height: 5),
                          // Rating / availability pill
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(children: [
                                Icon(Icons.circle,
                                    size: 6, color: Color(0xFF10B981)),
                                SizedBox(width: 4),
                                Text('Available',
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF10B981))),
                              ]),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.star_rounded,
                                size: 13, color: Color(0xFFF59E0B)),
                            const SizedBox(width: 3),
                            const Text('4.9',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _T.textMid)),
                          ]),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // ── Arrow ──────────────────────────────────────
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        gradient: _accentGrad,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: _accentColor.withOpacity(0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 4)),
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

  Widget _buildAvatar(String photoUrl) {
    final ringColor = _accentColor;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(
          colors: [
            ringColor.withOpacity(0.6),
            ringColor.withOpacity(0.1),
            ringColor.withOpacity(0.6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: ringColor.withOpacity(0.22),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(2.5),
      child: CircleAvatar(
        radius: 32,
        backgroundColor: _T.cardWhite,
        child: ClipOval(
          child: Image.network(
            photoUrl,
            width: 64, height: 64,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: ringColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person_rounded, color: ringColor, size: 30),
            ),
          ),
        ),
      ),
    );
  }
}
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'home.dart';
// import 'userviewschedule.dart';
//
// class UserViewDoctor extends StatefulWidget {
//   const UserViewDoctor({super.key, required this.title});
//   final String title;
//
//   @override
//   State<UserViewDoctor> createState() => _UserViewDoctorState();
// }
//
// class _UserViewDoctorState extends State<UserViewDoctor> {
//   List<Map<String, dynamic>> doctors = [];
//   List<Map<String, dynamic>> filteredDoctors = [];
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchDoctors();
//   }
//
//   Future<void> _fetchDoctors() async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String urls = sh.getString('url') ?? '';
//       String img = sh.getString('img_url') ?? '';
//
//       var response = await http.post(Uri.parse('$urls/userviewdoctor/'), body: {});
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         List<Map<String, dynamic>> tempList = [];
//         for (var item in jsonData['data']) {
//           tempList.add({
//             'id': item['id'],
//             'name': item['name'],
//             'gender': item['gender'],
//             'email': item['email'],
//             'phone': item['phone'],
//             'qualification': item['qualification'],
//             'post': item['post'],
//             'photo': img + item['photo'],
//           });
//         }
//
//         setState(() {
//           doctors = tempList;
//           filteredDoctors = tempList;
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       debugPrint("Error: $e");
//       setState(() => isLoading = false);
//     }
//   }
//
//   void _filterSearch(String query) {
//     setState(() {
//       filteredDoctors = doctors
//           .where((doc) => doc['name']
//           .toString()
//           .toLowerCase()
//           .contains(query.toLowerCase()))
//           .toList();
//     });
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
//         title: const Text("Health Specialists", style: TextStyle(fontWeight: FontWeight.w600)),
//         centerTitle: true,
//       ),
//       body: Column(
//         children: [
//           // SEARCH HEADER
//           Container(
//             padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
//             decoration: const BoxDecoration(
//               color: primaryTeal,
//               borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
//             ),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: TextField(
//                 onChanged: _filterSearch,
//                 decoration: const InputDecoration(
//                   hintText: "Search by name...",
//                   prefixIcon: Icon(Icons.search, color: primaryTeal),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(vertical: 15),
//                 ),
//               ),
//             ),
//           ),
//
//           // LIST AREA
//           Expanded(
//             child: isLoading
//                 ? const Center(child: CircularProgressIndicator(color: primaryTeal))
//                 : ListView.builder(
//               padding: const EdgeInsets.only(top: 10),
//               itemCount: filteredDoctors.length,
//               itemBuilder: (context, index) => _buildDoctorCard(filteredDoctors[index], primaryTeal),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDoctorCard(Map<String, dynamic> doc, Color themeColor) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 30,
//             backgroundImage: NetworkImage(doc['photo']),
//           ),
//           const SizedBox(width: 15),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   doc['name'],
//                   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//                 Text(
//                   doc['qualification'],
//                   style: TextStyle(color: themeColor, fontSize: 12),
//                 ),
//                 Text(
//                   doc['post'],
//                   style: const TextStyle(color: Colors.grey, fontSize: 12),
//                 ),
//               ],
//             ),
//           ),
//           IconButton(
//             onPressed: () async {
//               SharedPreferences sh = await SharedPreferences.getInstance();
//               sh.setString('did', doc['id'].toString());
//               Navigator.push(context, MaterialPageRoute(builder: (context) => const UserViewSchedule(title: "Schedule")));
//             },
//             icon: Icon(Icons.arrow_forward_ios, color: themeColor, size: 20),
//           )
//         ],
//       ),
//     );
//   }
// }// import 'dart:convert';
// // import 'package:flutter/material.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:http/http.dart' as http;
// // import 'home.dart';
// // import 'userviewschedule.dart';
// //
// // void main() {
// //   runApp(const ViewDoctorApp());
// // }
// //
// // class ViewDoctorApp extends StatelessWidget {
// //   const ViewDoctorApp({Key? key}) : super(key: key);
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return const MaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       home: UserViewDoctor(title: 'Find Doctors'),
// //     );
// //   }
// // }
// //
// // class UserViewDoctor extends StatefulWidget {
// //   const UserViewDoctor({super.key, required this.title});
// //   final String title;
// //
// //   @override
// //   State<UserViewDoctor> createState() => _UserViewDoctorState();
// // }
// //
// // class _UserViewDoctorState extends State<UserViewDoctor> {
// //
// //   List<Map<String, dynamic>> doctors = [];
// //   List<Map<String, dynamic>> filteredDoctors = [];
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     viewDoctors("");
// //   }
// //
// //   Future<void> viewDoctors(String searchValue) async {
// //     try {
// //       SharedPreferences sh = await SharedPreferences.getInstance();
// //       String urls = sh.getString('url') ?? '';
// //       String img = sh.getString('img_url') ?? '';
// //       String apiUrl = '$urls/userviewdoctor/';
// //
// //       var response = await http.post(Uri.parse(apiUrl), body: {});
// //       var jsonData = json.decode(response.body);
// //
// //       if (jsonData['status'] == 'ok') {
// //         List<Map<String, dynamic>> tempList = [];
// //         for (var item in jsonData['data']) {
// //           tempList.add({
// //             'id': item['id'],
// //             'name': item['name'],
// //             'gender': item['gender'],
// //             'email': item['email'],
// //             'phone': item['phone'],
// //             'qualification': item['qualification'],
// //             'post': item['post'],
// //             'photo': img + item['photo'],
// //           });
// //         }
// //
// //         setState(() {
// //           doctors = tempList;
// //           filteredDoctors = tempList
// //               .where((doc) => doc['name']
// //               .toString()
// //               .toLowerCase()
// //               .contains(searchValue.toLowerCase()))
// //               .toList();
// //         });
// //       }
// //     } catch (e) {
// //       print("Error: $e");
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return WillPopScope(
// //       onWillPop: () async {
// //         Navigator.pushReplacement(
// //           context,
// //           MaterialPageRoute(builder: (context) => const BankingDashboard()),
// //         );
// //         return false;
// //       },
// //       child: Scaffold(
// //         backgroundColor: const Color(0xFFF4F6FA),
// //         appBar: AppBar(
// //           backgroundColor: Colors.deepPurple,
// //           title: const Text("Find Mental Health Doctors"),
// //           centerTitle: true,
// //         ),
// //         body: Column(
// //           children: [
// //
// //             /// 🔷 SEARCH BAR
// //             Padding(
// //               padding: const EdgeInsets.all(15),
// //               child: TextField(
// //                 onChanged: (value) {
// //                   viewDoctors(value);
// //                 },
// //                 decoration: InputDecoration(
// //                   hintText: "Search doctor by name...",
// //                   prefixIcon: const Icon(Icons.search),
// //                   border: OutlineInputBorder(
// //                       borderRadius: BorderRadius.circular(30)),
// //                 ),
// //               ),
// //             ),
// //
// //             /// 🔷 DOCTOR LIST
// //             Expanded(
// //               child: ListView.builder(
// //                 itemCount: filteredDoctors.length,
// //                 itemBuilder: (context, index) {
// //                   final doc = filteredDoctors[index];
// //
// //                   return Padding(
// //                     padding:
// //                     const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
// //                     child: Card(
// //                       elevation: 5,
// //                       shape: RoundedRectangleBorder(
// //                           borderRadius: BorderRadius.circular(20)),
// //                       child: Padding(
// //                         padding: const EdgeInsets.all(15),
// //                         child: Column(
// //                           children: [
// //
// //                             Row(
// //                               children: [
// //                                 CircleAvatar(
// //                                   radius: 35,
// //                                   backgroundImage:
// //                                   NetworkImage(doc['photo']),
// //                                 ),
// //                                 const SizedBox(width: 15),
// //
// //                                 Expanded(
// //                                   child: Column(
// //                                     crossAxisAlignment:
// //                                     CrossAxisAlignment.start,
// //                                     children: [
// //                                       Text(
// //                                         doc['name'],
// //                                         style: const TextStyle(
// //                                             fontSize: 18,
// //                                             fontWeight:
// //                                             FontWeight.bold),
// //                                       ),
// //                                       Text(
// //                                           doc['qualification']),
// //                                       Text(
// //                                           "Specialization: ${doc['post']}"),
// //                                     ],
// //                                   ),
// //                                 ),
// //                               ],
// //                             ),
// //
// //                             const SizedBox(height: 15),
// //
// //                             ElevatedButton(
// //                               style: ElevatedButton.styleFrom(
// //                                 backgroundColor:
// //                                 Colors.deepPurple,
// //                                 minimumSize: const Size(
// //                                     double.infinity, 45),
// //                                 shape:
// //                                 RoundedRectangleBorder(
// //                                   borderRadius:
// //                                   BorderRadius.circular(
// //                                       30),
// //                                 ),
// //                               ),
// //                               onPressed: () async {
// //                                 SharedPreferences sh =
// //                                 await SharedPreferences
// //                                     .getInstance();
// //                                 sh.setString(
// //                                     'did', doc['id'].toString());
// //
// //                                 Navigator.push(
// //                                     context,
// //                                     MaterialPageRoute(
// //                                         builder: (context) =>
// //                                         const UserViewSchedule(
// //                                             title:
// //                                             "Schedule")));
// //                               },
// //                               child: const Text(
// //                                 "View Schedule",
// //                                 style: TextStyle(
// //                                     color: Colors.white),
// //                               ),
// //                             )
// //                           ],
// //                         ),
// //                       ),
// //                     ),
// //                   );
// //                 },
// //               ),
// //             )
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// // // import 'dart:convert';
// // //
// // // import 'package:flutter/material.dart';
// // // import 'package:shared_preferences/shared_preferences.dart';
// // // import 'package:http/http.dart' as http;
// // //
// // // import 'home.dart';
// // // import 'userviewschedule.dart';
// // //
// // // void main() {
// // //   runApp(const ViewHouseApp());
// // // }
// // //
// // // class ViewHouseApp extends StatelessWidget {
// // //   const ViewHouseApp({Key? key}) : super(key: key);
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return const MaterialApp(
// // //       home: UserViewDoctor(title: 'View Users'),
// // //     );
// // //   }
// // // }
// // //
// // // class UserViewDoctor extends StatefulWidget {
// // //   const UserViewDoctor({super.key, required this.title});
// // //   final String title;
// // //
// // //   @override
// // //   State<UserViewDoctor> createState() => _UserViewDoctorState();
// // // }
// // //
// // // class _UserViewDoctorState extends State<UserViewDoctor> {
// // //   List<Map<String, dynamic>> users = [];
// // //   List<Map<String, dynamic>> filteredUsers = [];
// // //   List<String> nameSuggestions = [];
// // //
// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     viewUsers("");
// // //   }
// // //
// // //   Future<void> viewUsers(String searchValue) async {
// // //     try {
// // //       SharedPreferences sh = await SharedPreferences.getInstance();
// // //       String urls = sh.getString('url') ?? '';
// // //       String img = sh.getString('img_url') ?? '';
// // //       String apiUrl = '$urls/userviewdoctor/';
// // //
// // //       var response = await http.post(Uri.parse(apiUrl), body: {});
// // //       var jsonData = json.decode(response.body);
// // //
// // //       if (jsonData['status'] == 'ok') {
// // //         List<Map<String, dynamic>> tempList = [];
// // //         for (var item in jsonData['data']) {
// // //           tempList.add({
// // //             'id': item['id'],
// // //             'name': item['name'],
// // //             'gender': item['gender'],
// // //             'email': item['email'],
// // //             'dob': item['dob'],
// // //             'phone': item['phone'],
// // //             'pin': item['pin'],
// // //             'qualification': item['qualification'],
// // //             'post': item['post'],
// // //             'photo': img + item['photo'],
// // //           });
// // //         }
// // //         setState(() {
// // //           users = tempList;
// // //           filteredUsers = tempList
// // //               .where((user) =>
// // //               user['name']
// // //                   .toString()
// // //                   .toLowerCase()
// // //                   .contains(searchValue.toLowerCase()))
// // //               .toList();
// // //           nameSuggestions = users.map((e) => e['name'].toString()).toSet().toList();
// // //         });
// // //       }
// // //     } catch (e) {
// // //       print("Error fetching users: $e");
// // //     }
// // //   }
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return WillPopScope(
// // //         onWillPop: () async {
// // //           Navigator.pushReplacement(
// // //             context,
// // //             MaterialPageRoute(builder: (context) => const BankingDashboard()),
// // //           );
// // //           return false; // Prevent default pop
// // //         },
// // //         child:Scaffold(
// // //           appBar: AppBar(
// // //             backgroundColor: Color.fromARGB(255, 232, 177, 61),
// // //             title: Text('Search by name'),
// // //           ),
// // //           body: ListView.builder(
// // //             shrinkWrap: true,
// // //             physics: BouncingScrollPhysics(),
// // //             itemCount: filteredUsers.length,
// // //             itemBuilder: (context, index) {
// // //               final user = filteredUsers[index];
// // //               return Card(
// // //                 margin: const EdgeInsets.all(10),
// // //                 elevation: 5,
// // //                 child: ListTile(
// // //                   leading: CircleAvatar(
// // //                     backgroundImage: NetworkImage(user['photo']),
// // //                     radius: 30,
// // //                   ),
// // //                   title: Text(user['name'], style: TextStyle(fontWeight: FontWeight.bold)),
// // //                   subtitle: Column(
// // //                     crossAxisAlignment: CrossAxisAlignment.start,
// // //                     children: [
// // //                       Text("id: ${user['id']}"),
// // //                       Text("gender: ${user['gender']}"),
// // //                       Text("email: ${user['email']}"),
// // //                       Text("dob: ${user['dob']}"),
// // //                       Text("phone: ${user['phone']}"),
// // //                       Text("pin: ${user['pin']}"),
// // //                       Text("qualification: ${user['qualification']}"),
// // //                       Text("post: ${user['post']}"),
// // //                       ElevatedButton(onPressed: () async {
// // //
// // //                         SharedPreferences sh=await SharedPreferences.getInstance();
// // //                         sh.setString('did', user['id'].toString());
// // //                         Navigator.push(context, MaterialPageRoute(builder: (context)=>UserViewSchedule(title: '',)));
// // //
// // //                       }, child: Text('View Schedule'))
// // //                     ],
// // //                   ),
// // //                 ),
// // //               );
// // //             },
// // //           ),
// // //         ));
// // //   }
// // // }
