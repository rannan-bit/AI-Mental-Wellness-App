import 'dart:async';
import 'dart:typed_data';
import 'package:aimental_wellness/viewpuzzle.dart';
import 'package:flutter/material.dart';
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
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SolvePuzzlePage(
        imageUrl:
        'https://i.pinimg.com/474x/4a/5c/2f/4a5c2f2a828314d79432bb91afeb3ef3.jpg',
        lvl: 'medium',
      ),
    );
  }
}

class SolvePuzzlePage extends StatefulWidget {
  final String imageUrl;
  final String lvl;

  const SolvePuzzlePage(
      {super.key, required this.imageUrl, required this.lvl});

  @override
  State<SolvePuzzlePage> createState() => _SolvePuzzlePageState();
}

class _SolvePuzzlePageState extends State<SolvePuzzlePage> {
  late List<int> board;
  late List<Uint8List> puzzlePieces;

  int gridSize = 3;
  int emptyIndex = 0;

  Timer? _timer;
  DateTime? startTime;
  String elapsedTime = "00:00:00";
  bool isPuzzleStarted = false;
  bool showWinAnimation = false;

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
      elapsedTime = "00:00:00";
      isPuzzleStarted = false;
      showWinAnimation = false;
      puzzlePieces = [];
    });

    final pieces = await _cropImage(widget.imageUrl);
    int total = gridSize * gridSize;

    setState(() {
      puzzlePieces = pieces;

      board = List.generate(total, (i) => i);

      emptyIndex = total - 1;
      board[emptyIndex] = -1;

      board.shuffle();
      emptyIndex = board.indexOf(-1);
    });
  }

  Future<List<Uint8List>> _cropImage(String url) async {
    final response = await http.get(Uri.parse(url));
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

  bool _canMove(int index) {
    int row = index ~/ gridSize;
    int col = index % gridSize;

    int emptyRow = emptyIndex ~/ gridSize;
    int emptyCol = emptyIndex % gridSize;

    return (row == emptyRow && (col - emptyCol).abs() == 1) ||
        (col == emptyCol && (row - emptyRow).abs() == 1);
  }

  void _moveTile(int index) {
    if (!_canMove(index)) return;

    setState(() {
      if (!isPuzzleStarted) {
        startTime = DateTime.now();
        isPuzzleStarted = true;
        _startTimer();
      }

      board[emptyIndex] = board[index];
      board[index] = -1;
      emptyIndex = index;

      if (_isSolved()) {
        _timer?.cancel();
        showWinAnimation = true;
        Future.delayed(const Duration(milliseconds: 700), _showWinDialog);
      }
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final diff = DateTime.now().difference(startTime!);
      setState(() {
        elapsedTime = _formatTime(diff);
      });
    });
  }

  bool _isSolved() {
    for (int i = 0; i < board.length - 1; i++) {
      if (board[i] != i) return false;
    }
    return board.last == -1;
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

      if (url.isEmpty || lid.isEmpty) return;

      final uri = Uri.parse('$url/updateprogress/');

      await http.post(uri, body: {
        'lid': lid,
        'type': "puzzle",
        'res': result,
        'timetaken': elapsedTime,
        'progress': result == "pass"
            ? "Completed in $elapsedTime"
            : "Failed in $elapsedTime",
      });

    } catch (e) {
      print("Progress Save Error: $e");
    }
  }

  Future<void> _showWinDialog() async {
    await _saveProgress("pass");

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("🎉 Puzzle Solved!"),
        content: Text("Completed in $elapsedTime"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => viewpuzzle(title: "")));
            },
            child: const Text("Play Again"),
          )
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
      appBar: AppBar(
        title: Text("Sliding Puzzle - ${widget.lvl.toUpperCase()}"),
        centerTitle: true,
      ),
      body: puzzlePieces.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          if (isPuzzleStarted)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                "Time: $elapsedTime",
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          Expanded(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(8),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: gridSize * gridSize,
                  gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridSize,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4),
                  itemBuilder: (context, index) {
                    final pieceId = board[index];

                    if (pieceId == -1) {
                      return Container(
                        decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(12)),
                      );
                    }

                    return GestureDetector(
                      onTap: () => _moveTile(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: showWinAnimation
                                ? Colors.green
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            puzzlePieces[pieceId],
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _resetPuzzle,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}