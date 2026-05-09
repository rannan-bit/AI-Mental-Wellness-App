import 'dart:convert';

import 'package:aimental_wellness/home.dart';
import 'package:aimental_wellness/solvepuzzle.dart';
import 'package:aimental_wellness/solvepuzzle2.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


void main() {
  runApp(const ViewPuzzleApp());
}

class ViewPuzzleApp extends StatelessWidget {
  const ViewPuzzleApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mind Puzzles',
      theme: ThemeData(
        fontFamily: 'DM Sans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4974A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const viewpuzzle(title: 'Mind Puzzles'),
    );
  }
}

// ─────────────────────────────────────────────
//  CONSTANTS
// ─────────────────────────────────────────────
const Color _kAmber         = Color(0xFFD4974A);
const Color _kAmberLight    = Color(0xFFE8B166);
const Color _kAmberPale     = Color(0xFFFDF0DC);
const Color _kWarmWhite     = Color(0xFFFDFAF6);
const Color _kSand          = Color(0xFFF5EFE6);
const Color _kCardBg        = Color(0xFFFFFFFF);
const Color _kTextPrimary   = Color(0xFF2C2416);
const Color _kTextSecondary = Color(0xFF7A6A52);
const Color _kTextMuted     = Color(0xFFB09E87);
const Color _kDivider       = Color(0xFFF0E9DF);
const Color _kTealAccent    = Color(0xFF4DB6AC);
const Color _kTealPale      = Color(0xFFE0F2F1);

// ─────────────────────────────────────────────
//  MAIN PAGE
// ─────────────────────────────────────────────
class viewpuzzle extends StatefulWidget {
  const viewpuzzle({super.key, required this.title});
  final String title;

  @override
  State<viewpuzzle> createState() => _viewpuzzleState();
}

class _viewpuzzleState extends State<viewpuzzle> {
  List<Map<String, dynamic>> _puzzles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchPuzzles();
  }

  Future<void> _fetchPuzzles() async {
    try {
      final sh   = await SharedPreferences.getInstance();
      final urls = sh.getString('url') ?? '';
      final lid  = sh.getString('lid') ?? '';
      final img  = sh.getString('img_url') ?? '';

      final response = await http.post(
        Uri.parse('$urls/userviewpuzzle/'),
        body: {'lid': lid},
      );

      final jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        final List<Map<String, dynamic>> temp = [];
        for (var item in jsonData['data']) {
          temp.add({
            'id':    item['id'].toString(),
            'file':  img + item['file'].toString(),
            'title': item['title'].toString(),
          });
        }
        if (mounted) setState(() { _puzzles = temp; _loading = false; });
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint('Error fetching puzzles: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openPuzzle(Map<String, dynamic> puzzle) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Choose Puzzle Type"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              ListTile(
                leading: const Icon(Icons.extension),
                title: const Text("Drag Puzzle"),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SolvePuzzle_Page(
                        imageUrl: puzzle['file'],
                        lvl: '',
                      ),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(Icons.grid_view),
                title: const Text("Sliding Puzzle"),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SolvePuzzlePage(
                        imageUrl: puzzle['file'],
                        lvl: '',
                      ),
                    ),
                  );
                },
              ),

            ],
          ),
        );
      },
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
            : _puzzles.isEmpty
            ? _buildEmpty()
            : _buildGrid(),
      ),
    );
  }

  // ── APP BAR ──
  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(72),
      child: Container(
        decoration: const BoxDecoration(
          color: _kAmber,
          boxShadow: [
            BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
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
                const SizedBox(height: 1),
                Text(
                  '${_puzzles.length} puzzle${_puzzles.length == 1 ? '' : 's'} available',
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

  // ── EMPTY STATE ──
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72, height: 72,
            decoration: const BoxDecoration(color: _kSand, shape: BoxShape.circle),
            child: const Icon(Icons.extension_outlined, size: 32, color: _kTextMuted),
          ),
          const SizedBox(height: 16),
          const Text(
            'No puzzles yet',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _kTextPrimary),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your puzzle activities will appear here.',
            style: TextStyle(fontSize: 13, color: _kTextMuted),
          ),
        ],
      ),
    );
  }

  // ── GRID / LIST ──
  Widget _buildGrid() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Section header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'AVAILABLE PUZZLES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: _kTextMuted,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _kAmberPale,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_puzzles.length} total',
                    style: const TextStyle(fontSize: 11, color: _kAmber, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Puzzle grid — 2 columns
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _PuzzleCard(
                puzzle: _puzzles[i],
                index: i,
                onSolve: () => _openPuzzle(_puzzles[i]),
              ),
              childCount: _puzzles.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  PUZZLE CARD
// ─────────────────────────────────────────────
class _PuzzleCard extends StatefulWidget {
  final Map<String, dynamic> puzzle;
  final int index;
  final VoidCallback onSolve;

  const _PuzzleCard({
    required this.puzzle,
    required this.index,
    required this.onSolve,
  });

  @override
  State<_PuzzleCard> createState() => _PuzzleCardState();
}

class _PuzzleCardState extends State<_PuzzleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
    _scale = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // Subtle color variety per card index
  Color get _accentColor {
    const colors = [
      Color(0xFFD4974A), // amber
      Color(0xFF4DB6AC), // teal
      Color(0xFF7986CB), // indigo
      Color(0xFF81C784), // green
      Color(0xFFFF8A65), // deep orange
      Color(0xFF4FC3F7), // light blue
    ];
    return colors[widget.index % colors.length];
  }

  Color get _accentPale {
    return _accentColor.withOpacity(0.12);
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown:   (_) => _ctrl.forward(),
        onTapUp:     (_) { _ctrl.reverse(); widget.onSolve(); },
        onTapCancel: ()  => _ctrl.reverse(),
        child: Container(
          decoration: BoxDecoration(
            color: _kCardBg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: Color(0x10000000), blurRadius: 14, offset: Offset(0, 3)),
              BoxShadow(color: Color(0x05000000), blurRadius: 3,  offset: Offset(0, 1)),
            ],
            border: Border.all(color: const Color(0x0D2C2416)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image area
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Puzzle image
                      Image.network(
                        widget.puzzle['file'],
                        fit: BoxFit.cover,
                        loadingBuilder: (ctx, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            color: _kSand,
                            child: Center(
                              child: CircularProgressIndicator(
                                value: progress.expectedTotalBytes != null
                                    ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                                    : null,
                                color: _kAmber,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => Container(
                          color: _kSand,
                          child: const Icon(Icons.broken_image_outlined, size: 36, color: _kTextMuted),
                        ),
                      ),

                      // Gradient overlay at bottom of image
                      Positioned(
                        bottom: 0, left: 0, right: 0,
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.18),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Puzzle piece badge top-right
                      Positioned(
                        top: 8, right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.85),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.extension_rounded, size: 14, color: _accentColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Info + button area
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.puzzle['title'],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _kTextPrimary,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),

                    // Solve button — full width
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: widget.onSolve,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accentColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                        child: const Text('Solve'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
//       home: viewpuzzle(title: 'View Users'),
//     );
//   }
// }
//
// class viewpuzzle extends StatefulWidget {
//   const viewpuzzle({super.key, required this.title});
//   final String title;
//
//   @override
//   State<viewpuzzle> createState() => _viewpuzzleState();
// }
//
// class _viewpuzzleState extends State<viewpuzzle> {
//   List<Map<String, dynamic>> users = [];
//   List<Map<String, dynamic>> filteredUsers = [];
//   List<String> nameSuggestions = [];
//
//   @override
//   void initState() {
//     super.initState();
//     viewUsers("");
//   }
//
//   Future<void> viewUsers(String searchValue) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String urls = sh.getString('url') ?? '';
//       String lid = sh.getString('lid').toString();
//       String img = sh.getString('img_url') ?? '';
//       String apiUrl = '$urls/userviewpuzzle/';
//
//       var response = await http.post(Uri.parse(apiUrl), body: {
//         'lid':lid
//       });
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         List<Map<String, dynamic>> tempList = [];
//         for (var item in jsonData['data']) {
//           tempList.add({
//             'id': item['id'],
//             'file': img + item['file'],
//             'title': item['title'],
//           });
//         }
//         setState(() {
//           users = tempList;
//           filteredUsers = tempList
//               .where((user) =>
//               user['status']
//                   .toString()
//                   .toLowerCase()
//                   .contains(searchValue.toLowerCase()))
//               .toList();
//           nameSuggestions = users.map((e) => e['status'].toString()).toSet().toList();
//         });
//       }
//     } catch (e) {
//       print("Error fetching users: $e");
//     }
//   }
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
//           body: ListView.builder(
//             shrinkWrap: true,
//             physics: BouncingScrollPhysics(),
//             itemCount: filteredUsers.length,
//             itemBuilder: (context, index) {
//               final user = filteredUsers[index];
//               return Card(
//                 margin: const EdgeInsets.all(10),
//                 elevation: 5,
//                 child: ListTile(
//                   // leading: CircleAvatar(
//                   //   backgroundImage: NetworkImage(user['photo']),
//                   //   radius: 30,
//                   // ),
//                   subtitle: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Image.network(user['file'],height:100,width:100),
//                       Text("Title: ${user['title']}"),
//
//                       ElevatedButton(onPressed: (){
//                         // Navigator.pushReplacement(
//                         //   context,
//                         //   MaterialPageRoute(builder: (context) => SolvePuzzlePage(imageUrl: user['file'], lvl: '',)),
//                         // );
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(builder: (context) => SolvePuzzle_Page(imageUrl: user['file'], lvl: '',)),
//                         );
//                       }, child:Text('Solve'))
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ));
//   }
// }
