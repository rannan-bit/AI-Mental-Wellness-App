import 'package:flutter/material.dart';

class PuzzleGame extends StatefulWidget {
  const PuzzleGame({Key? key}) : super(key: key);

  @override
  State<PuzzleGame> createState() => _PuzzleGameState();
}

class _PuzzleGameState extends State<PuzzleGame> {

  int gridSize = 3;

  List<int> pieces = [];
  List<int?> placed = [];

  @override
  void initState() {
    super.initState();

    int total = gridSize * gridSize;

    pieces = List.generate(total, (index) => index);
    pieces.shuffle();

    placed = List.generate(total, (index) => null);
  }

  bool isComplete() {
    for (int i = 0; i < placed.length; i++) {
      if (placed[i] != i) {
        return false;
      }
    }
    return true;
  }

  Widget buildTarget(int index) {
    return DragTarget<int>(
      onAccept: (data) {
        setState(() {
          placed[index] = data;
        });

        if (isComplete()) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("🎉 Completed"),
              content: const Text("Great! You solved the puzzle."),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK"),
                )
              ],
            ),
          );
        }
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black26),
          ),
          child: placed[index] != null
              ? buildPieceImage(placed[index]!)
              : Container(color: Colors.grey[300]),
        );
      },
    );
  }

  Widget buildPieceImage(int index) {

    int row = index ~/ gridSize;
    int col = index % gridSize;

    return ClipRect(
      child: Align(
        alignment: Alignment(
          -1 + (2 * col + 1) / gridSize,
          -1 + (2 * row + 1) / gridSize,
        ),
        widthFactor: 1 / gridSize,
        heightFactor: 1 / gridSize,
        child: Image.asset(
          "assets/images/puzzle.jpg",
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget buildDraggablePiece(int index) {
    return Draggable<int>(
      data: index,
      feedback: SizedBox(
        width: 100,
        height: 100,
        child: buildPieceImage(index),
      ),
      childWhenDragging: Container(
        width: 90,
        height: 90,
        color: Colors.grey[300],
      ),
      child: SizedBox(
        width: 90,
        height: 90,
        child: buildPieceImage(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Relax Puzzle 🧩"),
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          GridView.builder(
            shrinkWrap: true,
            itemCount: gridSize * gridSize,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: gridSize,
            ),
            itemBuilder: (context, index) {
              return buildTarget(index);
            },
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: pieces.map((p) => buildDraggablePiece(p)).toList(),
          ),

        ],
      ),
    );
  }
}