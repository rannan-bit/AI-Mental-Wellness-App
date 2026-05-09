  import 'dart:convert';
  import 'package:flutter/material.dart';
  import 'package:shared_preferences/shared_preferences.dart';
  import 'package:http/http.dart' as http;
  import 'package:video_player/video_player.dart';

  import 'home.dart';

  // ─────────────────────────────────────────────
  //  ENTRY (for standalone testing)
  // ─────────────────────────────────────────────
  void main() {
    runApp(const WellnessExerciseApp());
  }

  class WellnessExerciseApp extends StatelessWidget {
    const WellnessExerciseApp({Key? key}) : super(key: key);

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Wellness Exercises',
        theme: ThemeData(
          fontFamily: 'DM Sans',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFD4974A),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        home: const ViewExercisePage(title: 'Exercises'),
      );
    }
  }

  // ─────────────────────────────────────────────
  //  EMOTION CONFIG
  // ─────────────────────────────────────────────
  class _EmotionStyle {
    final Color bg;
    final Color fg;
    _EmotionStyle(this.bg, this.fg);
  }

  final Map<String, _EmotionStyle> _emotionStyles = {
    'Stress':  _EmotionStyle(const Color(0xFFFFF0E8), const Color(0xFFC4622A)),
    'Anxiety': _EmotionStyle(const Color(0xFFF0EBF8), const Color(0xFF7C4BAD)),
    'Sadness': _EmotionStyle(const Color(0xFFE8F0FD), const Color(0xFF2E6DB4)),
    'Anger':   _EmotionStyle(const Color(0xFFFDE8E8), const Color(0xFFB43333)),
    'Fatigue': _EmotionStyle(const Color(0xFFE8F5EE), const Color(0xFF2A7A4F)),
  };

  _EmotionStyle _getEmotionStyle(String emotion) =>
      _emotionStyles[emotion] ?? _EmotionStyle(const Color(0xFFF5EFE6), const Color(0xFF7A6A52));

  // ─────────────────────────────────────────────
  //  CONSTANTS
  // ─────────────────────────────────────────────
  const Color _kAmber      = Color(0xFFD4974A);
  const Color _kAmberLight = Color(0xFFE8B166);
  const Color _kWarmWhite  = Color(0xFFFDFAF6);
  const Color _kSand       = Color(0xFFF5EFE6);
  const Color _kTextPrimary   = Color(0xFF2C2416);
  const Color _kTextSecondary = Color(0xFF7A6A52);
  const Color _kTextMuted     = Color(0xFFB09E87);
  const Color _kDarkBg     = Color(0xFF16120C);

  // ─────────────────────────────────────────────
  //  LIST PAGE
  // ─────────────────────────────────────────────
  class ViewExercisePage extends StatefulWidget {
    const ViewExercisePage({super.key, required this.title});
    final String title;

    @override
    State<ViewExercisePage> createState() => _ViewExercisePageState();
  }

  class _ViewExercisePageState extends State<ViewExercisePage> {
    List<Map<String, dynamic>> _exercises = [];
    bool _loading = true;

    @override
    void initState() {
      super.initState();
      _fetchExercises();
    }

    Future<void> _fetchExercises() async {
      try {
        final sh   = await SharedPreferences.getInstance();
        final urls = sh.getString('url') ?? '';
        final lid  = sh.getString('lid') ?? '';
        final img  = sh.getString('img_url') ?? '';

        final response = await http.post(
          Uri.parse('$urls/userviewexercise/'),
          body: {'lid': lid},
        );

        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 'ok') {
          final List<Map<String, dynamic>> temp = [];
          for (var item in jsonData['data']) {
            temp.add({
              'id':      item['id'],
              'file':    img + item['file'],
              'emotion': item['emotion'],
              'title':   item['title'],
            });
          }
          if (mounted) setState(() { _exercises = temp; _loading = false; });
        } else {
          if (mounted) setState(() => _loading = false);
        }
      } catch (e) {
        debugPrint('Error fetching exercises: $e');
        if (mounted) setState(() => _loading = false);
      }
    }

    void _openVideo(Map<String, dynamic> item) {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 320),
          pageBuilder: (_, __, ___) => VideoPlayerPage(
            videoUrl: item['file'],
            title:    item['title'],
            emotion:  item['emotion'],
          ),
          transitionsBuilder: (_, anim, __, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end:   Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
              child: child,
            );
          },
        ),
      );
    }

    @override
    Widget build(BuildContext context) {
      return WillPopScope(
        onWillPop: () async {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const WellnessHomeScreen()),
          );
          return false;
        },
        child: Scaffold(
          backgroundColor: _kWarmWhite,
          appBar: _buildAppBar(),
          body: _loading
              ? const Center(child: CircularProgressIndicator(color: _kAmber))
              : _exercises.isEmpty
              ? _buildEmpty()
              : _buildList(),
        ),
      );
    }

    PreferredSizeWidget _buildAppBar() {
      return PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: Container(
          decoration: const BoxDecoration(
            color: _kAmber,
            boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_exercises.length} guided sessions for you today',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xCCFFFFFF),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget _buildEmpty() {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.self_improvement_rounded, size: 64, color: _kTextMuted),
            const SizedBox(height: 16),
            Text('No exercises yet', style: TextStyle(color: _kTextMuted, fontSize: 16)),
          ],
        ),
      );
    }

    Widget _buildList() {
      return ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        itemCount: _exercises.length + 1,
        itemBuilder: (ctx, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'RECOMMENDED FOR YOU',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: _kTextMuted,
                ),
              ),
            );
          }
          final item = _exercises[i - 1];
          return _ExerciseCard(
            item: item,
            onTry: () => _openVideo(item),
          );
        },
      );
    }
  }

  // ─────────────────────────────────────────────
  //  EXERCISE CARD
  // ─────────────────────────────────────────────
  class _ExerciseCard extends StatefulWidget {
    final Map<String, dynamic> item;
    final VoidCallback onTry;

    const _ExerciseCard({required this.item, required this.onTry});

    @override
    State<_ExerciseCard> createState() => _ExerciseCardState();
  }

  class _ExerciseCardState extends State<_ExerciseCard>
      with SingleTickerProviderStateMixin {
    late final AnimationController _ctrl;
    late final Animation<double> _scale;

    @override
    void initState() {
      super.initState();
      _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
      _scale = Tween<double>(begin: 1.0, end: 0.97)
          .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    }

    @override
    void dispose() {
      _ctrl.dispose();
      super.dispose();
    }

    @override
    Widget build(BuildContext context) {
      final emotion = widget.item['emotion']?.toString() ?? '';
      final es      = _getEmotionStyle(emotion);

      return GestureDetector(
        onTapDown:    (_) => _ctrl.forward(),
        onTapUp:      (_) { _ctrl.reverse(); widget.onTry(); },
        onTapCancel:  ()  => _ctrl.reverse(),
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Color(0x12000000), blurRadius: 16, offset: Offset(0, 2)),
                BoxShadow(color: Color(0x06000000), blurRadius: 4,  offset: Offset(0, 1)),
              ],
              border: Border.all(color: const Color(0x0D2C2416)),
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CardIcon(emotion: emotion, style: es),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _kSand,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _durationFor(emotion),
                        style: const TextStyle(fontSize: 11, color: _kTextMuted, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Title
                Text(
                  widget.item['title']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _kTextPrimary,
                    height: 1.35,
                  ),
                ),

                const SizedBox(height: 8),

                // Emotion tag
                _EmotionTag(emotion: emotion, style: es),

                const SizedBox(height: 12),

                // Footer: desc + button
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _descFor(emotion),
                        style: const TextStyle(
                          fontSize: 13,
                          color: _kTextSecondary,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _TryButton(onPressed: widget.onTry),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    String _durationFor(String emotion) {
      const map = {
        'Stress': '8 min',  'Anxiety': '12 min',
        'Sadness': '15 min', 'Anger': '10 min', 'Fatigue': '20 min',
      };
      return map[emotion] ?? '10 min';
    }

    String _descFor(String emotion) {
      const map = {
        'Stress':  'Slow breath cycles to restore calm and clarity.',
        'Anxiety': 'Anchor yourself in the present through gentle awareness.',
        'Sadness': 'Reconnect with your body through soft movement.',
        'Anger':   'Release built-up tension through targeted stretching.',
        'Fatigue': 'Deeply restore your energy between wakefulness and rest.',
      };
      return map[emotion] ?? 'A guided wellness session for your emotional health.';
    }
  }

  // ─────────────────────────────────────────────
  //  CARD ICON
  // ─────────────────────────────────────────────
  class _CardIcon extends StatelessWidget {
    final String emotion;
    final _EmotionStyle style;
    const _CardIcon({required this.emotion, required this.style});

    String get _emoji {
      const map = {
        'Stress': '🌬️', 'Anxiety': '🧘', 'Sadness': '💧',
        'Anger': '🔥', 'Fatigue': '🌿',
      };
      return map[emotion] ?? '✨';
    }

    @override
    Widget build(BuildContext context) {
      return Container(
        width: 44, height: 44,
        decoration: BoxDecoration(color: style.bg, borderRadius: BorderRadius.circular(14)),
        alignment: Alignment.center,
        child: Text(_emoji, style: const TextStyle(fontSize: 22)),
      );
    }
  }

  // ─────────────────────────────────────────────
  //  EMOTION TAG
  // ─────────────────────────────────────────────
  class _EmotionTag extends StatelessWidget {
    final String emotion;
    final _EmotionStyle style;
    const _EmotionTag({required this.emotion, required this.style});

    @override
    Widget build(BuildContext context) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: style.bg, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 6, height: 6, decoration: BoxDecoration(color: style.fg, shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Text(emotion, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: style.fg)),
          ],
        ),
      );
    }
  }

  // ─────────────────────────────────────────────
  //  TRY BUTTON
  // ─────────────────────────────────────────────
  class _TryButton extends StatelessWidget {
    final VoidCallback onPressed;
    const _TryButton({required this.onPressed});

    @override
    Widget build(BuildContext context) {
      return ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _kAmber,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          shape: const StadiumBorder(),
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.2),
        ),
        child: const Text('Try'),
      );
    }
  }

  // ─────────────────────────────────────────────
  //  VIDEO PLAYER PAGE
  // ─────────────────────────────────────────────
  class VideoPlayerPage extends StatefulWidget {
    final String videoUrl;
    final String title;
    final String emotion;

    const VideoPlayerPage({
      super.key,
      required this.videoUrl,
      required this.title,
      required this.emotion,
    });

    @override
    State<VideoPlayerPage> createState() => _VideoPlayerPageState();
  }

  class _VideoPlayerPageState extends State<VideoPlayerPage> {
    late VideoPlayerController _controller;
    bool _initialized = false;
    bool _showControls = true;

    @override
    void initState() {
      super.initState();
      _controller = VideoPlayerController.network(widget.videoUrl)
        ..initialize().then((_) {
          if (mounted) setState(() => _initialized = true);
        })
        ..addListener(_videoListener);
    }

    void _videoListener() {
      if (mounted) setState(() {});
    }

    void _togglePlay() {
      setState(() {
        _controller.value.isPlaying ? _controller.pause() : _controller.play();
      });
    }

    void _toggleControls() {
      setState(() => _showControls = !_showControls);
    }

    @override
    void dispose() {
      _controller.removeListener(_videoListener);
      _controller.dispose();
      super.dispose();
    }

    String _formatDuration(Duration d) {
      final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
      final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$m:$s';
    }

    @override
    Widget build(BuildContext context) {
      final es = _getEmotionStyle(widget.emotion);

      return Scaffold(
        backgroundColor: _kDarkBg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Exercise Video',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── VIDEO PLAYER ──
              GestureDetector(
                onTap: _toggleControls,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 30, offset: const Offset(0, 12))],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: _initialized ? _controller.value.aspectRatio : 16 / 9,
                        child: _initialized
                            ? VideoPlayer(_controller)
                            : Container(
                          color: const Color(0xFF0D0A06),
                          child: const Center(
                            child: CircularProgressIndicator(color: _kAmber, strokeWidth: 2),
                          ),
                        ),
                      ),

                      // Progress bar
                      if (_initialized)
                        _buildProgressBar(),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── INFO PANEL ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _EmotionTag(emotion: widget.emotion, style: es),
                        const SizedBox(width: 10),
                        Text(
                          _initialized
                              ? _formatDuration(_controller.value.duration)
                              : '—',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.35),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Follow along with this guided session. Find a comfortable position and let the video lead you through each step.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.5),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),
            ],
          ),
        ),

        // ── FAB ──
        floatingActionButton: _initialized
            ? FloatingActionButton(
          onPressed: _togglePlay,
          backgroundColor: _kAmber,
          elevation: 8,
          shape: const CircleBorder(),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              _controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              key: ValueKey(_controller.value.isPlaying),
              color: Colors.white,
              size: 28,
            ),
          ),
        )
            : null,
      );
    }

    Widget _buildProgressBar() {
      final position = _controller.value.position;
      final duration = _controller.value.duration;
      final progress = duration.inMilliseconds > 0
          ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
          : 0.0;

      return Container(
        color: const Color(0xFF0D0A06),
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
        child: Column(
          children: [
            // Seekable slider
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: _kAmberLight,
                inactiveTrackColor: Colors.white.withOpacity(0.15),
                thumbColor: _kAmberLight,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                trackHeight: 3,
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              ),
              child: Slider(
                value: progress,
                onChanged: (v) {
                  final seekTo = Duration(milliseconds: (v * duration.inMilliseconds).toInt());
                  _controller.seekTo(seekTo);
                },
              ),
            ),

            // Time labels
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDuration(position),
                      style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.5))),
                  Text(_formatDuration(duration),
                      style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.5))),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  // //
  // //
  // // import 'dart:convert';
  // //
  // // import 'package:aimental_wellness/solvepuzzle.dart';
  // // import 'package:aimental_wellness/solvepuzzle2.dart';
  // // import 'package:flutter/material.dart';
  // // import 'package:shared_preferences/shared_preferences.dart';
  // // import 'package:http/http.dart' as http;
  // //
  // // import 'home.dart';
  // // import 'sentcomplaints.dart';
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
  // //       home: viewexercise(title: 'View Users'),
  // //     );
  // //   }
  // // }
  // //
  // // class viewexercise extends StatefulWidget {
  // //   const viewexercise({super.key, required this.title});
  // //   final String title;
  // //
  // //   @override
  // //   State<viewexercise> createState() => _viewexerciseState();
  // // }
  // //
  // // class _viewexerciseState extends State<viewexercise> {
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
  // //       String lid = sh.getString('lid').toString();
  // //       String img = sh.getString('img_url') ?? '';
  // //       String apiUrl = '$urls/userviewexercise/';
  // //
  // //       var response = await http.post(Uri.parse(apiUrl), body: {
  // //         'lid':lid
  // //       });
  // //       var jsonData = json.decode(response.body);
  // //
  // //       if (jsonData['status'] == 'ok') {
  // //         List<Map<String, dynamic>> tempList = [];
  // //         for (var item in jsonData['data']) {
  // //           tempList.add({
  // //             'id': item['id'],
  // //             'file': img + item['file'],
  // //             'emotion': item['emotion'],
  // //             'title': item['title'],
  // //           });
  // //         }
  // //         setState(() {
  // //           users = tempList;
  // //           filteredUsers = tempList
  // //               .where((user) =>
  // //               user['status']
  // //                   .toString()
  // //                   .toLowerCase()
  // //                   .contains(searchValue.toLowerCase()))
  // //               .toList();
  // //           nameSuggestions = users.map((e) => e['status'].toString()).toSet().toList();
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
  // //             MaterialPageRoute(builder: (context) => const WellnessHomeScreen()),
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
  // //                   subtitle: Column(
  // //                     crossAxisAlignment: CrossAxisAlignment.start,
  // //                     children: [
  // //                       Image.network(user['file'],height:100,width:100),
  // //                       Text("Title: ${user['title']}"),
  // //                       Text("Emotion: ${user['emotion']}"),
  // //
  // //                       ElevatedButton(onPressed: (){
  // //                         // Navigator.pushReplacement(
  // //                         //   context,
  // //                         //   MaterialPageRoute(builder: (context) => SolvePuzzlePage(imageUrl: user['file'], lvl: '',)),
  // //                         // );
  // //                         // Navigator.pushReplacement(
  // //                         //   context,
  // //                         //   MaterialPageRoute(builder: (context) => SolvePuzzle_Page(imageUrl: user['file'], lvl: '',)),
  // //                         // );
  // //                       }, child:Text('Try'))
  // //                     ],
  // //                   ),
  // //                 ),
  // //               );
  // //             },
  // //           ),
  // //         ));
  // //   }
  // // }
  //
  //
  // import 'dart:convert';
  // import 'package:flutter/material.dart';
  // import 'package:shared_preferences/shared_preferences.dart';
  // import 'package:http/http.dart' as http;
  // import 'package:video_player/video_player.dart';
  //
  // import 'home.dart';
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
  //       debugShowCheckedModeBanner: false,
  //       home: viewexercise(title: 'View Exercise'),
  //     );
  //   }
  // }
  //
  // class viewexercise extends StatefulWidget {
  //   const viewexercise({super.key, required this.title});
  //   final String title;
  //
  //   @override
  //   State<viewexercise> createState() => _viewexerciseState();
  // }
  //
  // class _viewexerciseState extends State<viewexercise> {
  //   List<Map<String, dynamic>> exercises = [];
  //
  //   @override
  //   void initState() {
  //     super.initState();
  //     viewUsers();
  //   }
  //
  //   Future<void> viewUsers() async {
  //     try {
  //       SharedPreferences sh = await SharedPreferences.getInstance();
  //       String urls = sh.getString('url') ?? '';
  //       String lid = sh.getString('lid').toString();
  //       String img = sh.getString('img_url') ?? '';
  //       String apiUrl = '$urls/userviewexercise/';
  //
  //       var response = await http.post(Uri.parse(apiUrl), body: {
  //         'lid': lid
  //       });
  //
  //       var jsonData = json.decode(response.body);
  //
  //       if (jsonData['status'] == 'ok') {
  //         List<Map<String, dynamic>> tempList = [];
  //
  //         for (var item in jsonData['data']) {
  //           tempList.add({
  //             'id': item['id'],
  //             'file': img + item['file'], // This should be VIDEO URL
  //             'emotion': item['emotion'],
  //             'title': item['title'],
  //           });
  //         }
  //
  //         setState(() {
  //           exercises = tempList;
  //         });
  //       }
  //     } catch (e) {
  //       print("Error fetching exercises: $e");
  //     }
  //   }
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     return WillPopScope(
  //       onWillPop: () async {
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => const WellnessHomeScreen()),
  //         );
  //         return false;
  //       },
  //       child: Scaffold(
  //         appBar: AppBar(
  //           backgroundColor: const Color.fromARGB(255, 232, 177, 61),
  //           title: const Text('Exercises'),
  //         ),
  //         body: ListView.builder(
  //           itemCount: exercises.length,
  //           itemBuilder: (context, index) {
  //             final item = exercises[index];
  //
  //             return Card(
  //               margin: const EdgeInsets.all(10),
  //               elevation: 5,
  //               child: Padding(
  //                 padding: const EdgeInsets.all(12),
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Text("Title: ${item['title']}",
  //                         style: const TextStyle(
  //                             fontSize: 16, fontWeight: FontWeight.bold)),
  //                     const SizedBox(height: 5),
  //                     Text("Emotion: ${item['emotion']}"),
  //                     const SizedBox(height: 10),
  //
  //                     ElevatedButton(
  //                       onPressed: () {
  //                         Navigator.push(
  //                           context,
  //                           MaterialPageRoute(
  //                             builder: (context) => VideoPlayerPage(
  //                               videoUrl: item['file'],
  //                             ),
  //                           ),
  //                         );
  //                       },
  //                       child: const Text("Try"),
  //                     )
  //                   ],
  //                 ),
  //               ),
  //             );
  //           },
  //         ),
  //       ),
  //     );
  //   }
  // }
  //
  // //////////////////////////////////////////////////////////
  // // VIDEO PLAYER PAGE
  // //////////////////////////////////////////////////////////
  //
  // class VideoPlayerPage extends StatefulWidget {
  //   final String videoUrl;
  //
  //   const VideoPlayerPage({super.key, required this.videoUrl});
  //
  //   @override
  //   State<VideoPlayerPage> createState() => _VideoPlayerPageState();
  // }
  //
  // class _VideoPlayerPageState extends State<VideoPlayerPage> {
  //   late VideoPlayerController _controller;
  //
  //   @override
  //   void initState() {
  //     super.initState();
  //
  //     _controller = VideoPlayerController.network(widget.videoUrl)
  //       ..initialize().then((_) {
  //         setState(() {});
  //       });
  //   }
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     return Scaffold(
  //       appBar: AppBar(
  //         title: const Text("Exercise Video"),
  //         backgroundColor: Colors.orange,
  //       ),
  //       body: Center(
  //         child: _controller.value.isInitialized
  //             ? AspectRatio(
  //           aspectRatio: _controller.value.aspectRatio,
  //           child: VideoPlayer(_controller),
  //         )
  //             : const CircularProgressIndicator(),
  //       ),
  //       floatingActionButton: FloatingActionButton(
  //         onPressed: () {
  //           setState(() {
  //             _controller.value.isPlaying
  //                 ? _controller.pause()
  //                 : _controller.play();
  //           });
  //         },
  //         child: Icon(
  //           _controller.value.isPlaying
  //               ? Icons.pause
  //               : Icons.play_arrow,
  //         ),
  //       ),
  //     );
  //   }
  //
  //   @override
  //   void dispose() {
  //     _controller.dispose();
  //     super.dispose();
  //   }
  // }