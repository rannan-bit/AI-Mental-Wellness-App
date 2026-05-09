import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Games App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const GamesView(),
    );
  }
}

////////////////////////////////////////////////////////////
/// GAMES VIEW PAGE
////////////////////////////////////////////////////////////

class GamesView extends StatelessWidget {
  const GamesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🎮 Play Games"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            gameCard(
              context,
              title: "Puzzle Game",
              icon: Icons.extension,
              color: Colors.blue,
              page: const PuzzleGame(),
            ),
            const SizedBox(height: 30),
            gameCard(
              context,
              title: "Anagram Game",
              icon: Icons.text_fields,
              color: Colors.green,
              page: const AnagramGame(),
            ),
          ],
        ),
      ),
    );
  }

  Widget gameCard(BuildContext context,
      {required String title,
      required IconData icon,
      required Color color,
      required Widget page}) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => page));
      },
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: 2),
          color: color.withOpacity(0.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(width: 20),
            Text(
              title,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color),
            )
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// PUZZLE GAME (Number Puzzle)
////////////////////////////////////////////////////////////

class PuzzleGame extends StatefulWidget {
  const PuzzleGame({super.key});

  @override
  State<PuzzleGame> createState() => _PuzzleGameState();
}

class _PuzzleGameState extends State<PuzzleGame> {
  List<int> numbers = List.generate(8, (index) => index + 1);
  int score = 0;

  @override
  void initState() {
    super.initState();
    numbers.shuffle();
  }

  void shufflePuzzle() {
    setState(() {
      numbers.shuffle();
      score = 0;
    });
  }

  void checkOrder() {
    bool correct = true;
    for (int i = 0; i < numbers.length; i++) {
      if (numbers[i] != i + 1) {
        correct = false;
        break;
      }
    }

    if (correct) {
      setState(() {
        score += 10;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🎉 Puzzle Solved! +10 points")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🧩 Puzzle Game"),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text("Score: $score",
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: numbers.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                return Draggable<int>(
                  data: numbers[index],
                  feedback: tile(numbers[index]),
                  childWhenDragging: Container(),
                  child: DragTarget<int>(
                    onAccept: (received) {
                      setState(() {
                        int oldIndex = numbers.indexOf(received);
                        int temp = numbers[index];
                        numbers[index] = received;
                        numbers[oldIndex] = temp;
                        checkOrder();
                      });
                    },
                    builder: (context, candidateData, rejectedData) {
                      return tile(numbers[index]);
                    },
                  ),
                );
              },
            ),
          ),
          ElevatedButton(
            onPressed: shufflePuzzle,
            child: const Text("Shuffle"),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget tile(int number) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        number.toString(),
        style: const TextStyle(
            fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// ANAGRAM GAME
////////////////////////////////////////////////////////////

class AnagramGame extends StatefulWidget {
  const AnagramGame({super.key});

  @override
  State<AnagramGame> createState() => _AnagramGameState();
}

class _AnagramGameState extends State<AnagramGame> {
  final List<String> words = ["FLUTTER", "COMPUTER", "PUZZLE", "MOBILE"];
  String currentWord = "";
  String shuffledWord = "";
  int score = 0;

  final TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    newWord();
  }

  void newWord() {
    final random = Random();
    currentWord = words[random.nextInt(words.length)];
    List<String> letters = currentWord.split('');
    letters.shuffle();
    shuffledWord = letters.join();
    controller.clear();
    setState(() {});
  }

  void checkAnswer() {
    if (controller.text.toUpperCase() == currentWord) {
      setState(() {
        score += 5;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Correct! +5 points")),
      );

      newWord();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Try Again")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🔤 Anagram Game"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Score: $score",
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            Text(
              shuffledWord,
              style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: "Enter correct word",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: checkAnswer,
              child: const Text("Submit"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: newWord,
              child: const Text("Next Word"),
            ),
          ],
        ),
      ),
    );
  }
}