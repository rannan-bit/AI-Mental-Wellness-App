
import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:aimental_wellness/viewpuzzle.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const ImagePuzzleApp());
}

class ImagePuzzleApp extends StatelessWidget {
  const ImagePuzzleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Image Puzzle',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D6EFD),
          brightness: Brightness.light,
          primary: const Color(0xFF0D6EFD),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        cardTheme: CardTheme(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          color: Colors.white,
        ),
      ),
      home: SolvePuzzle_Page(
        imageUrl: 'https://i.pinimg.com/474x/4a/5c/2f/4a5c2f2a828314d79432bb91afeb3ef3.jpg',
        lvl: 'easy',
      ),
    );
  }
}

class SolvePuzzle_Page extends StatefulWidget {
  final String imageUrl;
  final String lvl;

  const SolvePuzzle_Page({super.key, required this.imageUrl, required this.lvl});

  @override
  State<SolvePuzzle_Page> createState() => _SolvePuzzle_PageState();
}

class _SolvePuzzle_PageState extends State<SolvePuzzle_Page> {
  late List<int> currentPositions; // piece ID at each grid slot (-1 = empty)
  late List<Uint8List> puzzlePieces = [];
  late List<int> shuffledPieceOrder; // shuffled indices for bottom tray display
  late DateTime startTime;
  Timer? _timer;
  String elapsedTime = '00:00:00';
  bool isPuzzleStarted = false;
  bool showWinAnimation = false;
  int gridSize = 3;

  @override
  void initState() {
    super.initState();
    _setGridSize();
    _resetPuzzle();
  }

  void _setGridSize() {
    switch (widget.lvl.toLowerCase()) {
      case 'easy':
        gridSize = 2;
        break;
      case 'medium':
        gridSize = 3;
        break;
      case 'hard':
        gridSize = 4;
        break;
      default:
        gridSize = 3;
    }
  }

  Future<void> _resetPuzzle() async {
    _timer?.cancel();
    setState(() {
      isPuzzleStarted = false;
      elapsedTime = '00:00:00';
      showWinAnimation = false;
      puzzlePieces.clear();
      shuffledPieceOrder = [];
    });

    int total = gridSize * gridSize;
    currentPositions = List.generate(total, (_) => -1); // empty grid

    try {
      final pieces = await _cropImage(widget.imageUrl);
      if (pieces.length == total) {
        setState(() {
          puzzlePieces = pieces;
          shuffledPieceOrder = List.generate(total, (i) => i)..shuffle();
        });
      } else {
        Fluttertoast.showToast(msg: "Failed to load puzzle pieces");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error loading image: $e");
    }
  }

  Future<List<Uint8List>> _cropImage(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) throw Exception('Failed to load image');

    final image = img.decodeImage(response.bodyBytes)!;
    final pw = image.width ~/ gridSize;
    final ph = image.height ~/ gridSize;

    List<Uint8List> pieces = [];
    for (int y = 0; y < gridSize; y++) {
      for (int x = 0; x < gridSize; x++) {
        final piece = img.copyCrop(
          image,
          x: x * pw,
          y: y * ph,
          width: pw,
          height: ph,
        );
        pieces.add(Uint8List.fromList(img.encodePng(piece)));
      }
    }
    return pieces;
  }

  void _placePiece(int pieceIndex, int targetGridIndex) {
    if (pieceIndex != targetGridIndex) {
      Fluttertoast.showToast(
        msg: "Wrong position!",
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: Colors.orange[800],
      );
      return;
    }

    setState(() {
      if (!isPuzzleStarted) {
        startTime = DateTime.now();
        isPuzzleStarted = true;
        _startTimer();
      }

      currentPositions[targetGridIndex] = pieceIndex;

      // Remove from shuffled order (but since we check contains, it's hidden)
      if (_isSolved()) {
        _timer?.cancel();
        setState(() => showWinAnimation = true);
        Future.delayed(const Duration(milliseconds: 1400), _showWinDialog);
      }
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final diff = DateTime.now().difference(startTime);
      setState(() {
        elapsedTime = _formatTime(diff);
      });
    });
  }

  bool _isSolved() {
    for (int i = 0; i < currentPositions.length; i++) {
      if (currentPositions[i] != i) return false;
    }
    return true;
  }

  String _formatTime(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}";
  }

  Future<void> _saveProgress(String result) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String url = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String pid = sh.getString('pid') ?? '';

      if (url.isEmpty || lid.isEmpty || pid.isEmpty) return;

      Duration time = isPuzzleStarted ? DateTime.now().difference(startTime) : Duration.zero;
      String timeStr = _formatTime(time);

      final uri = Uri.parse('$url/updateprogress/');
      await http.post(uri, body: {
        'lid': lid,
        'pid': pid,
        'type': "puzzle",
        'res': result,
        'progress': result == "pass" ? 'Completed in $timeStr' : 'Failed after $timeStr',
      });
    } catch (e) {
      // silent fail
    }
  }

  Future<void> _showWinDialog() async {
    await _saveProgress("pass");

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.celebration_rounded, color: Color(0xFF10B981), size: 32),
            SizedBox(width: 12),
            Text("Puzzle Solved!"),
          ],
        ),
        content: Text('You completed it in $elapsedTime 🎉'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.push(context, MaterialPageRoute(builder: (context)=>viewpuzzle(title: '',)));
              // Navigator.pop(context);
              // await _resetPuzzle();
            },
            child: const Text("Play Again"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (isPuzzleStarted) {
      _saveProgress("fail");
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('Image Puzzle – ${widget.lvl.toUpperCase()}'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0D6EFD),
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.network(widget.imageUrl, fit: BoxFit.contain),
                    ),
                  ),
                );
              },
              child: CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFF0D6EFD).withOpacity(0.15),
                backgroundImage: NetworkImage(widget.imageUrl),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            if (isPuzzleStarted)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D6EFD).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        "Time: $elapsedTime",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0D6EFD),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 5),

            Expanded(
              child: Center(
                child: puzzlePieces.isEmpty
                    ? const CircularProgressIndicator(strokeWidth: 2.5)
                    : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Puzzle Grid
                    Container(
                      constraints: const BoxConstraints(maxWidth: 420),
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(4),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: gridSize,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 4,
                        ),
                        itemCount: gridSize * gridSize,
                        itemBuilder: (context, index) {
                          final pieceId = currentPositions[index];

                          if (pieceId == -1) {
                            return DragTarget<int>(
                              builder: (context, candidateData, rejectedData) {
                                bool isTarget = candidateData.isNotEmpty;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  decoration: BoxDecoration(
                                    color: isTarget
                                        ? const Color(0xFF0D6EFD).withOpacity(0.15)
                                        : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isTarget
                                          ? const Color(0xFF0D6EFD)
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "${index + 1}",
                                      style: TextStyle(
                                        fontSize: 32,
                                        color: Colors.grey[500],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              onWillAcceptWithDetails: (details) {
                                return details.data == index; // only correct piece
                              },
                              onAcceptWithDetails: (details) {
                                _placePiece(details.data, index);
                              },
                            );
                          }

                          return Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: showWinAnimation
                                    ? const Color(0xFF10B981)
                                    : Colors.transparent,
                                width: showWinAnimation ? 3 : 0,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(
                                puzzlePieces[pieceId],
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Shuffled available pieces (bottom tray)
                    if (!showWinAnimation)
                      Container(
                        constraints: const BoxConstraints(maxWidth: 420),
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: shuffledPieceOrder.map((pieceId) {
                            // Hide if already placed
                            if (currentPositions.contains(pieceId)) {
                              return const SizedBox.shrink();
                            }
                            return Draggable<int>(
                              data: pieceId,
                              feedback: Material(
                                elevation: 10,
                                borderRadius: BorderRadius.circular(16),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.memory(
                                    puzzlePieces[pieceId],
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.45,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.memory(
                                    puzzlePieces[pieceId],
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.memory(
                                  puzzlePieces[pieceId],
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0D6EFD),
        foregroundColor: Colors.white,
        onPressed: _resetPuzzle,
        child: const Icon(Icons.refresh_rounded),
      ),
    );
  }
}


//
// import 'dart:async';
// import 'dart:typed_data';
// import 'package:aimental_wellness/viewpuzzle.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:image/image.dart' as img;
// import 'package:shared_preferences/shared_preferences.dart';
//
// void main() {
//   runApp(const ImagePuzzleApp());
// }
//
// class ImagePuzzleApp extends StatelessWidget {
//   const ImagePuzzleApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: SolvePuzzle_Page(
//         imageUrl:
//         'https://i.pinimg.com/474x/4a/5c/2f/4a5c2f2a828314d79432bb91afeb3ef3.jpg',
//         lvl: 'easy',
//       ),
//     );
//   }
// }
//
// class SolvePuzzle_Page extends StatefulWidget {
//   final String imageUrl;
//   final String lvl;
//
//   const SolvePuzzle_Page(
//       {super.key, required this.imageUrl, required this.lvl});
//
//   @override
//   State<SolvePuzzle_Page> createState() => _SolvePuzzle_PageState();
// }
//
// class _SolvePuzzle_PageState extends State<SolvePuzzle_Page> {
//   late List<int> board;
//   late List<Uint8List> puzzlePieces;
//
//   int gridSize = 3;
//   int emptyIndex = 0;
//
//   Timer? _timer;
//   DateTime? startTime;
//   String elapsedTime = "00:00:00";
//   bool isPuzzleStarted = false;
//   bool showWinAnimation = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _setGridSize();
//     _resetPuzzle();
//   }
//
//   void _setGridSize() {
//     switch (widget.lvl.toLowerCase()) {
//       case 'easy':
//         gridSize = 2;
//         break;
//       case 'medium':
//         gridSize = 3;
//         break;
//       case 'hard':
//         gridSize = 4;
//         break;
//       default:
//         gridSize = 3;
//     }
//   }
//
//   Future<void> _resetPuzzle() async {
//     _timer?.cancel();
//
//     setState(() {
//       elapsedTime = "00:00:00";
//       isPuzzleStarted = false;
//       showWinAnimation = false;
//       puzzlePieces = [];
//     });
//
//     final pieces = await _cropImage(widget.imageUrl);
//     int total = gridSize * gridSize;
//
//     setState(() {
//       puzzlePieces = pieces;
//
//       board = List.generate(total, (i) => i);
//       emptyIndex = total - 1;
//       board[emptyIndex] = -1;
//
//       board.shuffle();
//       emptyIndex = board.indexOf(-1);
//     });
//   }
//
//   Future<List<Uint8List>> _cropImage(String url) async {
//     final response = await http.get(Uri.parse(url));
//     final image = img.decodeImage(response.bodyBytes)!;
//
//     final pw = image.width ~/ gridSize;
//     final ph = image.height ~/ gridSize;
//
//     List<Uint8List> pieces = [];
//
//     for (int y = 0; y < gridSize; y++) {
//       for (int x = 0; x < gridSize; x++) {
//         final piece = img.copyCrop(
//           image,
//           x: x * pw,
//           y: y * ph,
//           width: pw,
//           height: ph,
//         );
//         pieces.add(Uint8List.fromList(img.encodePng(piece)));
//       }
//     }
//
//     return pieces;
//   }
//
//   bool _canMove(int index) {
//     int row = index ~/ gridSize;
//     int col = index % gridSize;
//
//     int emptyRow = emptyIndex ~/ gridSize;
//     int emptyCol = emptyIndex % gridSize;
//
//     return (row == emptyRow && (col - emptyCol).abs() == 1) ||
//         (col == emptyCol && (row - emptyRow).abs() == 1);
//   }
//
//   void _moveTile(int index) {
//     if (!_canMove(index)) return;
//
//     setState(() {
//       if (!isPuzzleStarted) {
//         startTime = DateTime.now();
//         isPuzzleStarted = true;
//         _startTimer();
//       }
//
//       board[emptyIndex] = board[index];
//       board[index] = -1;
//       emptyIndex = index;
//
//       if (_isSolved()) {
//         _timer?.cancel();
//         showWinAnimation = true;
//         Future.delayed(const Duration(milliseconds: 800), _showWinDialog);
//       }
//     });
//   }
//
//   void _startTimer() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (_) {
//       final diff = DateTime.now().difference(startTime!);
//       setState(() {
//         elapsedTime = _formatTime(diff);
//       });
//     });
//   }
//
//   bool _isSolved() {
//     for (int i = 0; i < board.length - 1; i++) {
//       if (board[i] != i) return false;
//     }
//     return board.last == -1;
//   }
//
//   String _formatTime(Duration d) {
//     String two(int n) => n.toString().padLeft(2, '0');
//     return "${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}";
//   }
//
//   Future<void> _saveProgress(String result) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url') ?? '';
//       String lid = sh.getString('lid') ?? '';
//
//       if (url.isEmpty || lid.isEmpty) return;
//
//       await http.post(Uri.parse('$url/updateprogress/'), body: {
//         'lid': lid,
//         'type': "puzzle",
//         'res': result,
//         'progress': "$result in $elapsedTime",
//         'timetaken': elapsedTime
//       });
//     } catch (e) {}
//   }
//
//   Future<void> _showWinDialog() async {
//     await _saveProgress("pass");
//
//     if (!mounted) return;
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => AlertDialog(
//         title: const Text("🎉 Puzzle Solved!"),
//         content: Text("Completed in $elapsedTime"),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.push(context,
//                   MaterialPageRoute(builder: (_) => viewpuzzle(title: "")));
//             },
//             child: const Text("Play Again"),
//           )
//         ],
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     if (isPuzzleStarted) {
//       _saveProgress("fail");
//     }
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Sliding Puzzle - ${widget.lvl.toUpperCase()}"),
//         centerTitle: true,
//       ),
//       body: puzzlePieces.isEmpty
//           ? const Center(child: CircularProgressIndicator())
//           : Column(
//         children: [
//           if (isPuzzleStarted)
//             Padding(
//               padding: const EdgeInsets.all(12),
//               child: Text(
//                 "Time: $elapsedTime",
//                 style: const TextStyle(
//                     fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//             ),
//           Expanded(
//             child: Center(
//               child: Container(
//                 constraints: const BoxConstraints(maxWidth: 420),
//                 padding: const EdgeInsets.all(8),
//                 child: GridView.builder(
//                   physics: const NeverScrollableScrollPhysics(),
//                   itemCount: gridSize * gridSize,
//                   gridDelegate:
//                   SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: gridSize,
//                       crossAxisSpacing: 4,
//                       mainAxisSpacing: 4),
//                   itemBuilder: (context, index) {
//                     final pieceId = board[index];
//
//                     if (pieceId == -1) {
//                       return Container(
//                         decoration: BoxDecoration(
//                             color: Colors.grey[300],
//                             borderRadius: BorderRadius.circular(12)),
//                       );
//                     }
//
//                     return GestureDetector(
//                       onTap: () => _moveTile(index),
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 200),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: showWinAnimation
//                                 ? Colors.green
//                                 : Colors.transparent,
//                             width: 3,
//                           ),
//                         ),
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(12),
//                           child: Image.memory(
//                             puzzlePieces[pieceId],
//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _resetPuzzle,
//         child: const Icon(Icons.refresh),
//       ),
//     );
//   }
// }