import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';

class SentFeedback extends StatefulWidget {
  const SentFeedback({super.key, required this.title});
  final String title;

  @override
  State<SentFeedback> createState() => _SentFeedbackState();
}

class _SentFeedbackState extends State<SentFeedback> {
  final TextEditingController feedbackController = TextEditingController();
  bool _isSending = false;

  Future<void> _sendData() async {
    String feedbackText = feedbackController.text.trim();

    if (feedbackText.isEmpty) {
      Fluttertoast.showToast(msg: "Please share your thoughts first");
      return;
    }

    setState(() => _isSending = true);

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String url = sh.getString('url') ?? '';
      String lid = sh.getString('lid').toString();

      final uri = Uri.parse('$url/usersendfeedback/');
      final response = await http.post(uri, body: {
        'feedback': feedbackText,
        'lid': lid,
      });

      var data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Feedback sent. Thank you!");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const WellnessHomeScreen()),
        );
      } else {
        Fluttertoast.showToast(msg: "Failed to send feedback.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF4DB6AC);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryTeal,
        title: const Text("App Feedback", style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. CALMING HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 30),
              decoration: const BoxDecoration(
                color: primaryTeal,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const Icon(Icons.chat_bubble_outline_rounded, size: 50, color: Colors.white),
                  const SizedBox(height: 15),
                  const Text(
                    "Share Your Thoughts",
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tell us how we can make your wellness\njourney even better.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 2. TEXT INPUT AREA
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
                      ],
                    ),
                    child: TextField(
                      controller: feedbackController,
                      maxLines: 7,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        hintText: "Your message here...",
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.all(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // 3. CLEAN SUBMIT BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryTeal,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      onPressed: _isSending ? null : _sendData,
                      child: _isSending
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                          : const Text(
                        "SEND FEEDBACK",
                        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}// import 'dart:convert';
// import 'dart:io';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import 'home.dart';
// import 'login.dart';
// import 'viewreply.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(
//         // This is the theme of your application.
//         //
//         // TRY THIS: Try running your application with "flutter run". You'll see
//         // the application has a purple toolbar. Then, without quitting the app,
//         // try changing the seedColor in the colorScheme below to Colors.green
//         // and then invoke "hot reload" (save your changes or press the "hot
//         // reload" button in a Flutter-supported IDE, or press "r" if you used
//         // the command line to start the app).
//         //
//         // Notice that the counter didn't reset back to zero; the application
//         // state is not lost during the reload. To reset the state, use hot
//         // restart instead.
//         //
//         // This works for code too, not just values: Most code changes can be
//         // tested with just a hot reload.
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//         useMaterial3: true,
//       ),
//       home: const SentFeedback(title: 'Flutter Demo Home Page'),
//     );
//   }
// }
//
// class SentFeedback extends StatefulWidget {
//   const SentFeedback({super.key, required this.title});
//
//   // This widget is the home page of your application. It is stateful, meaning
//   // that it has a State object (defined below) that contains fields that affect
//   // how it looks.
//
//   // This class is the configuration for the state. It holds the values (in this
//   // case the title) provided by the parent (in this case the App widget) and
//   // used by the build method of the State. Fields in a Widget subclass are
//   // always marked "final".
//
//   final String title;
//
//   @override
//   State<SentFeedback> createState() => _SentFeedbackState();
// }
//
// class _SentFeedbackState extends State<SentFeedback> {
//
//   TextEditingController SentFeedbackcontroller = new TextEditingController();
//
//
//
//
//
//
//   Future<void> _sendData() async {
//
//     String uSentFeedback = SentFeedbackcontroller.text;
//
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//     String? lid = sh.getString('lid').toString();
//
//     if (url == null) {
//       Fluttertoast.showToast(msg: "Server URL not found.");
//       return;
//     }
//
//     final uri = Uri.parse('$url/usersendfeedback/');
//     var request = http.MultipartRequest('POST', uri);
//     request.fields['feedback'] = uSentFeedback;
//     request.fields['lid'] = lid;
//     try {
//       var response = await request.send();
//       var respStr = await response.stream.bytesToString();
//       var data = jsonDecode(respStr);
//
//       if (response.statusCode == 200 && data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: "Submitted successfully.");
//         Navigator.push(context, MaterialPageRoute(builder: (context)=>BankingDashboard()));
//       } else {
//         Fluttertoast.showToast(msg: "Submission failed.");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     return WillPopScope( onWillPop: ()async{
//       Navigator.push(context, MaterialPageRoute(builder: (context)=>BankingDashboard()));
//       return false;
//     },
//       child: Scaffold(
//         appBar: AppBar(
//
//           backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//           // Here we take the value from the SentFeedback object that was created by
//           // the App.build method, and use it to set our appbar title.
//           title: Text(widget.title),
//         ),
//         body: Center(
//           // Center is a layout widget. It takes a single child and positions it
//           // in the middle of the parent.
//           child: SingleChildScrollView(
//             child: Column(
//
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: <Widget>[
//
//                 TextFormField(controller: SentFeedbackcontroller,
//                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
//                       labelText:"Send your feedback" ),),
//                 SizedBox(height: 15,),
//
//
//                 ElevatedButton(onPressed: (){
//                   _sendData();
//                 }, child: Text('Submit'))
//
//               ],
//             ),
//           ),
//         ),
//         // This trailing comma makes auto-formatting nicer for build methods.
//       ),
//     );
//   }
// }
