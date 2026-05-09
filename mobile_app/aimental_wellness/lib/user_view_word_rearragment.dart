//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:fluttertoast/fluttertoast.dart';
//
// void main() {
//   runApp(const WordAssemblyApp());
// }
//
// class WordAssemblyApp extends StatelessWidget {
//   const WordAssemblyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Word Assembly',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: const Color(0xFF0D6EFD),
//           brightness: Brightness.light,
//           primary: const Color(0xFF0D6EFD),
//         ),
//         useMaterial3: true,
//         scaffoldBackgroundColor: const Color(0xFFF8FAFC),
//         cardTheme: CardTheme(
//           elevation: 0,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//           color: Colors.white,
//         ),
//       ),
//       home: const WordRearragment(),
//     );
//   }
// }
//
// class WordRearragment extends StatefulWidget {
//   const WordRearragment({super.key});
//
//   @override
//   State<WordRearragment> createState() => _WordRearragmentState();
// }
//
// class _WordRearragmentState extends State<WordRearragment> {
//   late DateTime startTime;
//   String completedTime = '';
//
//   List<String> words = [];
//   List<String> sortedWords = [];
//   int currentIndex = 0;
//
//   List<String> ids = [];
//   List<String> originalWords = [];
//   List<String> shuffledWords = [];
//
//   bool isLoading = true;
//   bool showSuccess = false;
//
//   @override
//   void initState() {
//     super.initState();
//     currentIndex = 0;
//     fetchWords();
//   }
//
//   String _formatTime(Duration duration) {
//     String twoDigits(int n) => n.toString().padLeft(2, '0');
//     return "${twoDigits(duration.inHours)}:${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}";
//   }
//
//   Future<void> fetchWords() async {
//     setState(() => isLoading = true);
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url') ?? '';
//       String lid = sh.getString('lid') ?? '';
//       String level = sh.getString('level') ?? '1';
//
//       if (url.isEmpty || lid.isEmpty) {
//         Fluttertoast.showToast(msg: "Configuration missing");
//         setState(() => isLoading = false);
//         return;
//       }
//
//       final response = await http.post(
//         Uri.parse('$url/patient_view_Word_List_post/'),
//         body: {'lvl': level, 'lid': lid},
//       );
//
//       if (response.statusCode == 200) {
//         final jsondata = json.decode(response.body);
//
//         if (jsondata['status'] == 'ok' && jsondata['data'] != null) {
//           final arr = jsondata['data'] as List;
//
//           ids.clear();
//           originalWords.clear();
//           shuffledWords.clear();
//
//           for (var item in arr) {
//             ids.add(item['id']?.toString() ?? '');
//             originalWords.add(item['word']?.toString() ?? '');
//             shuffledWords.add(item['Rearrange_word']?.toString() ?? '');
//           }
//
//           _loadCurrentPuzzle();
//         } else {
//           Fluttertoast.showToast(msg: jsondata['message'] ?? "No words found");
//         }
//       } else {
//         Fluttertoast.showToast(msg: "Network error");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//       print("Fetch error: $e");
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }
//
//   void _loadCurrentPuzzle() {
//     if (currentIndex >= originalWords.length) {
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (_) => AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//           title: const Text("All Done! 🎉"),
//           content: const Text("You've completed all available puzzles."),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("OK"),
//             ),
//           ],
//         ),
//       );
//       return;
//     }
//
//     final original = originalWords[currentIndex];
//     final shuffled = shuffledWords[currentIndex];
//
//     if (original.length == shuffled.length) {
//       setState(() {
//         words = shuffled.split('');
//         sortedWords = original.split('');
//         startTime = DateTime.now();
//         showSuccess = false;
//       });
//     } else {
//       print("Length mismatch: original=${original.length}, shuffled=${shuffled.length}");
//       currentIndex++;
//       _loadCurrentPuzzle();
//     }
//   }
//
//   Future<void> _markSolved() async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url') ?? '';
//       String lid = sh.getString('lid') ?? '';
//
//       Duration timeTaken = DateTime.now().difference(startTime);
//       completedTime = _formatTime(timeTaken);
//
//       await http.post(
//         Uri.parse('$url/ana_progress_solve/'),
//         body: {
//           'lid': lid,
//           'time': 'Completed in $completedTime',
//         },
//       );
//     } catch (e) {
//       print("Solve upload error: $e");
//     }
//   }
//
//   Future<void> _markFailed() async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url') ?? '';
//       String lid = sh.getString('lid') ?? '';
//
//       Duration timeTaken = DateTime.now().difference(startTime);
//       completedTime = _formatTime(timeTaken);
//
//       await http.post(
//         Uri.parse('$url/ana_progress_fail/'),
//         body: {
//           'lid': lid,
//           'time': 'Completed in $completedTime',
//         },
//       );
//     } catch (e) {
//       print("Fail upload error: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       appBar: AppBar(
//         title: const Text("Word Assembly"),
//         centerTitle: true,
//         backgroundColor: Colors.white,
//         foregroundColor: const Color(0xFF0D6EFD),
//         elevation: 0,
//         scrolledUnderElevation: 0,
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator(strokeWidth: 2.5))
//           : words.isEmpty
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.sentiment_dissatisfied_rounded,
//                 size: 72, color: Colors.grey[400]),
//             const SizedBox(height: 16),
//             Text(
//               "No puzzles available",
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.grey[700],
//               ),
//             ),
//           ],
//         ),
//       )
//           : SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//           child: Column(
//             children: [
//               const SizedBox(height: 16),
//
//               Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(24),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.06),
//                       blurRadius: 20,
//                       offset: const Offset(0, 8),
//                     ),
//                   ],
//                   border: Border.all(
//                     color: const Color(0xFF0D6EFD).withOpacity(0.10),
//                     width: 1.2,
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     Text(
//                       "Arrange the letters to form the word",
//                       style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                         color: const Color(0xFF1E293B),
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 32),
//                     Wrap(
//                       spacing: 12,
//                       runSpacing: 12,
//                       alignment: WrapAlignment.center,
//                       children: words.map((letter) {
//                         return Draggable<String>(
//                           data: letter,
//                           feedback: Material(
//                             color: Colors.transparent,
//                             child: _buildLetterTile(letter, const Color(0xFF0D6EFD)),
//                           ),
//                           childWhenDragging: Opacity(
//                             opacity: 0.4,
//                             child: _buildLetterTile(letter, Colors.grey[300]!),
//                           ),
//                           child: DragTarget<String>(
//                             builder: (context, candidateData, rejectedData) {
//                               return _buildLetterTile(
//                                 letter,
//                                 showSuccess ? const Color(0xFF10B981) : const Color(0xFF0D6EFD).withOpacity(0.15),
//                               );
//                             },
//                             onWillAccept: (_) => true,
//                             onAccept: (data) {
//                               setState(() {
//                                 final fromIdx = words.indexOf(data);
//                                 final toIdx = words.indexOf(letter);
//                                 final temp = words[fromIdx];
//                                 words[fromIdx] = words[toIdx];
//                                 words[toIdx] = temp;
//                               });
//                             },
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 40),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: FilledButton.icon(
//                   onPressed: () {
//                     final currentAnswer = words.join();
//                     final correctAnswer = sortedWords.join();
//
//                     if (currentAnswer == correctAnswer) {
//                       _markSolved();
//                       setState(() => showSuccess = true);
//
//                       Future.delayed(const Duration(milliseconds: 1200), () {
//                         showDialog(
//                           context: context,
//                           builder: (context) => AlertDialog(
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//                             title: const Row(
//                               children: [
//                                 Icon(Icons.check_circle_rounded, color: Color(0xFF10B981)),
//                                 SizedBox(width: 12),
//                                 Text("Great Job!"),
//                               ],
//                             ),
//                             content: const Text("You arranged the word correctly."),
//                             actions: [
//                               TextButton(
//                                 onPressed: () {
//                                   Navigator.pop(context);
//                                   currentIndex++;
//                                   _loadCurrentPuzzle();
//                                 },
//                                 child: const Text("Next Puzzle"),
//                               ),
//                             ],
//                           ),
//                         );
//                       });
//                     } else {
//                       _markFailed();
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text("Not quite right — try again!"),
//                           backgroundColor: Color(0xFFF44336),
//                         ),
//                       );
//                     }
//                   },
//                   icon: const Icon(Icons.check_rounded),
//                   label: const Text("Check Answer", style: TextStyle(fontSize: 17)),
//                   style: FilledButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 32),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLetterTile(String letter, Color bgColor) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Text(
//         letter,
//         style: TextStyle(
//           fontSize: 26,
//           fontWeight: FontWeight.bold,
//           color: bgColor == const Color(0xFF10B981) ? Colors.white : const Color(0xFF1E293B),
//         ),
//       ),
//     );
//   }
// }
//




import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';

// ─────────────────────────────────────────────
//  ENTRY
// ─────────────────────────────────────────────
void main() {
  runApp(const WordAssemblyApp());
}

class WordAssemblyApp extends StatelessWidget {
  const WordAssemblyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Word Rearrangement',
      theme: ThemeData(
        fontFamily: 'DM Sans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4974A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const WordRearrangement(),
    );
  }
}

// ─────────────────────────────────────────────
//  CONSTANTS
// ─────────────────────────────────────────────
const Color _kAmber         = Color(0xFFD4974A);
const Color _kAmberDark     = Color(0xFFC4882F);
const Color _kAmberPale     = Color(0xFFFDF0DC);
const Color _kAmberLight    = Color(0xFFE8B166);
const Color _kWarmWhite     = Color(0xFFFDFAF6);
const Color _kSand          = Color(0xFFF5EFE6);
const Color _kCardBg        = Color(0xFFFFFFFF);
const Color _kTextPrimary   = Color(0xFF2C2416);
const Color _kTextSecondary = Color(0xFF7A6A52);
const Color _kTextMuted     = Color(0xFFB09E87);
const Color _kDivider       = Color(0xFFF0E9DF);
const Color _kSuccess       = Color(0xFF4CAF50);
const Color _kSuccessPale   = Color(0xFFE8F5E9);
const Color _kError         = Color(0xFFE53935);
const Color _kErrorPale     = Color(0xFFFFEBEE);

// Letter tile accent colors — one per letter slot, cycling
const List<Color> _kTileColors = [
  Color(0xFF5C6BC0), // indigo
  Color(0xFF26A69A), // teal
  Color(0xFF7CB342), // green
  Color(0xFF8D6E63), // brown
  Color(0xFF42A5F5), // blue
  Color(0xFFAB47BC), // purple
  Color(0xFFFF7043), // deep orange
  Color(0xFF26C6DA), // cyan
  Color(0xFF66BB6A), // light green
  Color(0xFFEC407A), // pink
];

Color _tileColor(int index) => _kTileColors[index % _kTileColors.length];

// ─────────────────────────────────────────────
//  MAIN WIDGET
// ─────────────────────────────────────────────
class WordRearrangement extends StatefulWidget {
  const WordRearrangement({super.key});

  @override
  State<WordRearrangement> createState() => _WordRearrangementState();
}

class _WordRearrangementState extends State<WordRearrangement>
    with TickerProviderStateMixin {

  List<String> _words        = [];
  List<String> _correctWord  = [];
  List<String> _originalWords  = [];
  List<String> _shuffledWords  = [];

  int  _currentIndex = 0;
  bool _isLoading    = true;

  // Feedback state
  _FeedbackState _feedback = _FeedbackState.none;

  // Timer
  late DateTime _startTime;
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  // Animation controllers
  late final AnimationController _shakeCtrl;
  late final AnimationController _successCtrl;
  late final Animation<double>   _shakeAnim;
  late final Animation<double>   _successAnim;

  @override
  void initState() {
    super.initState();

    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticOut),
    );

    _successCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _successAnim = CurvedAnimation(parent: _successCtrl, curve: Curves.easeOut);

    fetchWords();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeCtrl.dispose();
    _successCtrl.dispose();
    super.dispose();
  }

  // ── FETCH ──
  Future<void> fetchWords() async {
    setState(() => _isLoading = true);
    try {
      final sh    = await SharedPreferences.getInstance();
      final url   = sh.getString('url') ?? '';
      final lid   = sh.getString('lid') ?? '';
      final level = sh.getString('level') ?? '1';

      final response = await http.post(
        Uri.parse('$url/view_word_list/'),
        body: {'lvl': level, 'lid': lid},
      );

      final data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        _originalWords.clear();
        _shuffledWords.clear();
        for (var item in data['data']) {
          _originalWords.add(item['word']);
          _shuffledWords.add(item['Rearrange_word']);
        }
        _loadPuzzle();
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  // ── LOAD PUZZLE ──
  void _loadPuzzle() {
    if (_currentIndex >= _originalWords.length) {
      Fluttertoast.showToast(msg: 'All puzzles completed 🎉');
      return;
    }

    _words       = _shuffledWords[_currentIndex].split('');
    _correctWord = _originalWords[_currentIndex].split('');
    _feedback    = _FeedbackState.none;
    _startTime   = DateTime.now();
    _elapsed     = Duration.zero;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed = DateTime.now().difference(_startTime));
    });

    _successCtrl.reset();
    setState(() {});
  }

  // ── FORMAT TIME ──
  String _formatTime(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── SAVE PROGRESS ──
  Future<void> _saveProgress(String result) async {
    final sh  = await SharedPreferences.getInstance();
    final url = sh.getString('url') ?? '';
    final lid = sh.getString('lid') ?? '';
    await http.post(
      Uri.parse('$url/save_anagram_progress/'),
      body: {'lid': lid, 'result': result, 'time': _formatTime(_elapsed)},
    );
  }

  // ── CHECK ANSWER ──
  void _checkAnswer() async {
    final userAnswer    = _words.join();
    final correctAnswer = _correctWord.join();

    if (userAnswer == correctAnswer) {
      _timer?.cancel();
      await _saveProgress('Solved');
      setState(() => _feedback = _FeedbackState.correct);
      _successCtrl.forward();

      await Future.delayed(const Duration(milliseconds: 1200));
      _currentIndex++;
      _loadPuzzle();
    } else {
      await _saveProgress('Failed');
      setState(() => _feedback = _FeedbackState.wrong);
      _shakeCtrl.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) setState(() => _feedback = _FeedbackState.none);
    }
  }

  // ── SHUFFLE ──
  void _shuffleLetters() {
    setState(() {
      _words.shuffle();
      _feedback = _FeedbackState.none;
    });
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kWarmWhite,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _kAmber))
          : _originalWords.isEmpty
          ? _buildEmpty()
          : _buildBody(),
    );
  }

  // ── APP BAR ──
  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(68),
      child: Container(
        decoration: const BoxDecoration(
          color: _kAmber,
          boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: const [
                      Text(
                        'Word Rearrangement',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 1),
                      Text(
                        'Rearrange the letters to form the correct word',
                        style: TextStyle(fontSize: 11, color: Color(0xCCFFFFFF)),
                      ),
                    ],
                  ),
                ),
                // Timer chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        _formatTime(_elapsed),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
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

  // ── EMPTY STATE ──
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72, height: 72,
            decoration: const BoxDecoration(color: _kSand, shape: BoxShape.circle),
            child: const Icon(Icons.text_fields_rounded, size: 32, color: _kTextMuted),
          ),
          const SizedBox(height: 16),
          const Text('No puzzles found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _kTextPrimary)),
          const SizedBox(height: 6),
          const Text('Check back later for new challenges.', style: TextStyle(fontSize: 13, color: _kTextMuted)),
        ],
      ),
    );
  }

  // ── MAIN BODY ──
  Widget _buildBody() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildProgressHeader(),
          const SizedBox(height: 24),
          _buildPuzzleCard(),
          const SizedBox(height: 20),
          _buildFeedbackBanner(),
          const SizedBox(height: 24),
          _buildActionRow(),
        ],
      ),
    );
  }

  // ── PROGRESS HEADER ──
  Widget _buildProgressHeader() {
    final total    = _originalWords.length;
    final progress = total > 0 ? _currentIndex / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Puzzle ${_currentIndex + 1} of $total',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _kTextSecondary),
            ),
            Text(
              '${(_currentIndex / total * 100).toStringAsFixed(0)}% done',
              style: const TextStyle(fontSize: 12, color: _kTextMuted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: _kSand,
            valueColor: const AlwaysStoppedAnimation<Color>(_kAmber),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  // ── PUZZLE CARD ──
  Widget _buildPuzzleCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _kCardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x10000000), blurRadius: 16, offset: Offset(0, 4)),
          BoxShadow(color: Color(0x05000000), blurRadius: 4,  offset: Offset(0, 1)),
        ],
        border: Border.all(color: const Color(0x0D2C2416)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        children: [
          // Instruction chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: _kAmberPale,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '✦  Drag letters to rearrange  ✦',
              style: TextStyle(fontSize: 12, color: _kAmber, fontWeight: FontWeight.w600, letterSpacing: 0.3),
            ),
          ),

          const SizedBox(height: 28),

          // Letter tiles — draggable
          AnimatedBuilder(
            animation: _shakeAnim,
            builder: (ctx, child) {
              final offset = _feedback == _FeedbackState.wrong
                  ? ((_shakeAnim.value * 12) * ((_shakeAnim.value * 6).toInt().isEven ? 1 : -1))
                  : 0.0;
              return Transform.translate(
                offset: Offset(offset, 0),
                child: child,
              );
            },
            child: Wrap(
              spacing: 8,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: List.generate(_words.length, (index) {
                return Draggable<int>(
                  data: index,
                  feedback: Material(
                    color: Colors.transparent,
                    child: _LetterTile(
                      letter: _words[index],
                      color: _tileColor(index),
                      isDragging: false,
                      isShadow: false,
                    ),
                  ),
                  childWhenDragging: _LetterTile(
                    letter: _words[index],
                    color: _tileColor(index).withOpacity(0.3),
                    isDragging: true,
                    isShadow: true,
                  ),
                  child: DragTarget<int>(
                    onAccept: (fromIndex) {
                      setState(() {
                        final temp         = _words[fromIndex];
                        _words[fromIndex]  = _words[index];
                        _words[index]      = temp;
                        _feedback          = _FeedbackState.none;
                      });
                    },
                    builder: (ctx, candidateData, rejectedData) {
                      final isHighlighted = candidateData.isNotEmpty;
                      return _LetterTile(
                        letter: _words[index],
                        color: isHighlighted
                            ? _tileColor(index).withOpacity(0.6)
                            : _tileColor(index),
                        isDragging: false,
                        isShadow: false,
                        scale: isHighlighted ? 1.1 : 1.0,
                      );
                    },
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 28),

          // Answer preview — underscores
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _words.map((l) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  children: [
                    Text(
                      l,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _kTextPrimary,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(width: 18, height: 2, color: _kAmberLight),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── FEEDBACK BANNER ──
  Widget _buildFeedbackBanner() {
    if (_feedback == _FeedbackState.none) return const SizedBox.shrink();

    final isCorrect = _feedback == _FeedbackState.correct;
    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: isCorrect ? _kSuccessPale : _kErrorPale,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: (isCorrect ? _kSuccess : _kError).withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: isCorrect ? _kSuccess : _kError,
              size: 22,
            ),
            const SizedBox(width: 10),
            Text(
              isCorrect ? 'Correct! Well done 🎉' : 'Not quite — try rearranging again!',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isCorrect ? _kSuccess : _kError,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── ACTION ROW ──
  Widget _buildActionRow() {
    return Row(
      children: [
        // Shuffle button
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _shuffleLetters,
            icon: const Icon(Icons.shuffle_rounded, size: 18),
            label: const Text('Shuffle'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _kTextSecondary,
              side: const BorderSide(color: _kDivider, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Check Answer button
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _checkAnswer,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Check Answer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _kAmber,
              foregroundColor: Colors.white,
              elevation: 0,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.2),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  FEEDBACK ENUM
// ─────────────────────────────────────────────
enum _FeedbackState { none, correct, wrong }

// ─────────────────────────────────────────────
//  LETTER TILE WIDGET
// ─────────────────────────────────────────────
class _LetterTile extends StatelessWidget {
  final String letter;
  final Color  color;
  final bool   isDragging;
  final bool   isShadow;
  final double scale;

  const _LetterTile({
    required this.letter,
    required this.color,
    required this.isDragging,
    required this.isShadow,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: scale,
      duration: const Duration(milliseconds: 150),
      child: Container(
        width: 48, height: 56,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isShadow
              ? []
              : [
            BoxShadow(
              color: color.withOpacity(0.35),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          letter.toUpperCase(),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: isShadow ? Colors.white.withOpacity(0.4) : Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}





//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:fluttertoast/fluttertoast.dart';
//
// void main() {
//   runApp(const WordAssemblyApp());
// }
//
// class WordAssemblyApp extends StatelessWidget {
//   const WordAssemblyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: WordRearrangement(),
//     );
//   }
// }
//
// class WordRearrangement extends StatefulWidget {
//   const WordRearrangement({super.key});
//
//   @override
//   State<WordRearrangement> createState() => _WordRearrangementState();
// }
//
// class _WordRearrangementState extends State<WordRearrangement> {
//
//   List<String> words = [];
//   List<String> correctWord = [];
//   List<String> originalWords = [];
//   List<String> shuffledWords = [];
//
//   int currentIndex = 0;
//   bool isLoading = true;
//
//   late DateTime startTime;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchWords();
//   }
//
//   // ==========================
//   // FETCH WORD LIST
//   // ==========================
//   Future<void> fetchWords() async {
//     setState(() => isLoading = true);
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url') ?? '';
//       String lid = sh.getString('lid') ?? '';
//       String level = sh.getString('level') ?? '1';
//
//       final response = await http.post(
//         Uri.parse('$url/view_word_list/'),
//         body: {'lvl': level, 'lid': lid},
//       );
//
//       final data = jsonDecode(response.body);
//
//       if (data['status'] == 'ok') {
//
//         originalWords.clear();
//         shuffledWords.clear();
//
//         for (var item in data['data']) {
//           originalWords.add(item['word']);
//           shuffledWords.add(item['Rearrange_word']);
//         }
//
//         _loadPuzzle();
//       }
//
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//     }
//
//     setState(() => isLoading = false);
//   }
//
//   // ==========================
//   // LOAD PUZZLE
//   // ==========================
//   void _loadPuzzle() {
//     if (currentIndex >= originalWords.length) {
//       Fluttertoast.showToast(msg: "All puzzles completed 🎉");
//       return;
//     }
//
//     String original = originalWords[currentIndex];
//     String shuffled = shuffledWords[currentIndex];
//
//     words = shuffled.split('');
//     correctWord = original.split('');
//     startTime = DateTime.now();
//
//     setState(() {});
//   }
//
//   // ==========================
//   // FORMAT TIME
//   // ==========================
//   String formatTime(Duration duration) {
//     String two(int n) => n.toString().padLeft(2, '0');
//     return "${two(duration.inMinutes)}:${two(duration.inSeconds.remainder(60))}";
//   }
//
//   // ==========================
//   // SAVE PROGRESS
//   // ==========================
//   Future<void> saveProgress(String result) async {
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String url = sh.getString('url') ?? '';
//     String lid = sh.getString('lid') ?? '';
//
//     Duration diff = DateTime.now().difference(startTime);
//     String timeTaken = formatTime(diff);
//
//     await http.post(
//       Uri.parse('$url/save_anagram_progress/'),
//       body: {
//         'lid': lid,
//         'result': result,
//         'time': timeTaken,
//       },
//     );
//   }
//
//   // ==========================
//   // CHECK ANSWER
//   // ==========================
//   void checkAnswer() async {
//
//     String userAnswer = words.join();
//     String correctAnswer = correctWord.join();
//
//     if (userAnswer == correctAnswer) {
//       await saveProgress("Solved");
//
//       Fluttertoast.showToast(msg: "Correct 🎉");
//
//       currentIndex++;
//       _loadPuzzle();
//     } else {
//       await saveProgress("Failed");
//
//       Fluttertoast.showToast(msg: "Try Again ❌");
//     }
//   }
//
//   // ==========================
//   // UI
//   // ==========================
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//       appBar: AppBar(title: const Text("Word Assembly")),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//
//             const SizedBox(height: 30),
//
//             // Wrap(
//             //   spacing: 10,
//             //   children: words.map((letter) {
//             //     return Draggable<String>(
//             //       data: letter,
//             //       feedback: Material(
//             //         child: _letterTile(letter, Colors.blue),
//             //       ),
//             //       childWhenDragging:
//             //       _letterTile(letter, Colors.grey),
//             //       child: DragTarget<String>(
//             //         onAccept: (data) {
//             //           setState(() {
//             //             int from = words.indexOf(data);
//             //             int to = words.indexOf(letter);
//             //             final temp = words[from];
//             //             words[from] = words[to];
//             //             words[to] = temp;
//             //           });
//             //         },
//             //         builder: (context, _, __) {
//             //           return _letterTile(letter, Colors.lightBlueAccent);
//             //         },
//             //       ),
//             //     );
//             //   }).toList(),
//             // ),
//
//
//             Wrap(
//               spacing: 10,
//               children: List.generate(words.length, (index) {
//                 return Draggable<int>(
//                   data: index,
//                   feedback: Material(
//                     color: Colors.transparent,
//                     child: _letterTile(words[index], Colors.blue),
//                   ),
//                   childWhenDragging:
//                   _letterTile(words[index], Colors.grey),
//                   child: DragTarget<int>(
//                     onAccept: (fromIndex) {
//                       setState(() {
//                         final temp = words[fromIndex];
//                         words[fromIndex] = words[index];
//                         words[index] = temp;
//                       });
//                     },
//                     builder: (context, _, __) {
//                       return _letterTile(
//                           words[index], Colors.lightBlueAccent);
//                     },
//                   ),
//                 );
//               }),
//             ),
//             const SizedBox(height: 40),
//
//             ElevatedButton(
//               onPressed: checkAnswer,
//               child: const Text("Check Answer"),
//             )
//
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _letterTile(String letter, Color color) {
//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: color,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Text(
//         letter,
//         style: const TextStyle(
//           fontSize: 22,
//           fontWeight: FontWeight.bold,
//           color: Colors.white,
//         ),
//       ),
//     );
//   }
// }