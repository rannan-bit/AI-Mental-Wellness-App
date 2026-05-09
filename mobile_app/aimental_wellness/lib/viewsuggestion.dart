import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class EmotionSuggestionsPage extends StatefulWidget {
  const EmotionSuggestionsPage({Key? key}) : super(key: key);

  @override
  State<EmotionSuggestionsPage> createState() =>
      _EmotionSuggestionsPageState();
}

class _EmotionSuggestionsPageState extends State<EmotionSuggestionsPage> {

  String currentMood = "";
  List<dynamic> suggestions = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    fetchSuggestions();
  }

  Future<void> fetchSuggestions() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      String? lid = sh.getString('lid');

      if (url == null || lid == null) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        return;
      }

      var response = await http.post(
        Uri.parse('$url/emotion_based_suggestions/'),
        body: {'lid': lid},
      );

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);

        if (jsonData['status'] == 'ok') {
          setState(() {
            currentMood = jsonData['dominant_mood']?.toString() ?? "";
            suggestions = jsonData['data'] ?? [];
            isLoading = false;
          });
        } else {
          setState(() {
            hasError = true;
            isLoading = false;
          });
        }
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }

    } catch (e) {
      print("Error: $e");
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> openLink(String link) async {
    final Uri uri = Uri.parse(link);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open link")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Mood Suggestions"),
        backgroundColor: const Color(0xFF7C83FD),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hasError
          ? const Center(
        child: Text(
          "Unable to fetch suggestions.",
          style: TextStyle(fontSize: 16),
        ),
      )
          : Column(
        children: [

          const SizedBox(height: 20),

          // Mood Card
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    "Your Current Mood",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    currentMood.isEmpty
                        ? "Not Available"
                        : currentMood.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Recommended For You",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: suggestions.isEmpty
                ? const Center(
              child: Text("No suggestions available"),
            )
                : ListView.builder(
              itemCount: suggestions.length,
              itemBuilder: (context, index) {

                final item = suggestions[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurple,
                      child: Icon(
                        item['type'] == 'song'
                            ? Icons.music_note
                            : Icons.movie,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      item['name'] ?? "",
                      style: const TextStyle(
                          fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(item['type'] ?? ""),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      if (item['link'] != null) {
                        openLink(item['link']);
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}