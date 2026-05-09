import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'home.dart';
import 'viewreply.dart';

// ─────────────────────────────────────────────
//  ENTRY (standalone testing)
// ─────────────────────────────────────────────
void main() {
  runApp(const SentComplaintsApp());
}

class SentComplaintsApp extends StatelessWidget {
  const SentComplaintsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Support & Feedback',
      theme: ThemeData(
        fontFamily: 'DM Sans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4DB6AC),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const SentComplaints(title: 'Support & Feedback'),
    );
  }
}

// ─────────────────────────────────────────────
//  CONSTANTS
// ─────────────────────────────────────────────
const Color _kTeal          = Color(0xFF4DB6AC);
const Color _kTealDark      = Color(0xFF00897B);
const Color _kTealPale      = Color(0xFFE0F2F1);
const Color _kAmber         = Color(0xFFD4974A);
const Color _kAmberPale     = Color(0xFFFDF0DC);
const Color _kWarmWhite     = Color(0xFFFDFAF6);
const Color _kSand          = Color(0xFFF5EFE6);
const Color _kCardBg        = Color(0xFFFFFFFF);
const Color _kTextPrimary   = Color(0xFF1A2B2A);
const Color _kTextSecondary = Color(0xFF5A706E);
const Color _kTextMuted     = Color(0xFFABC4C2);
const Color _kDivider       = Color(0xFFEDF2F1);
const Color _kInputBg       = Color(0xFFF7FAFA);

// Category chips
const List<Map<String, dynamic>> _kCategories = [
  {'label': 'App Issue',    'icon': Icons.phone_android_rounded},
  {'label': 'Doctor',       'icon': Icons.medical_services_outlined},
  {'label': 'Billing',      'icon': Icons.receipt_outlined},
  {'label': 'Suggestion',   'icon': Icons.lightbulb_outline_rounded},
];

// ─────────────────────────────────────────────
//  MAIN WIDGET
// ─────────────────────────────────────────────
class SentComplaints extends StatefulWidget {
  const SentComplaints({super.key, required this.title});
  final String title;

  @override
  State<SentComplaints> createState() => _SentComplaintsState();
}

class _SentComplaintsState extends State<SentComplaints>
    with SingleTickerProviderStateMixin {

  final TextEditingController _textCtrl = TextEditingController();
  final FocusNode _focusNode            = FocusNode();

  bool   _isSending        = false;
  bool   _isFocused        = false;
  int    _selectedCategory = -1;
  int    _charCount        = 0;
  static const int _maxChars = 500;

  late final AnimationController _btnCtrl;
  late final Animation<double>   _btnScale;

  @override
  void initState() {
    super.initState();

    _btnCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _btnScale = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _btnCtrl, curve: Curves.easeOut));

    _focusNode.addListener(() => setState(() => _isFocused = _focusNode.hasFocus));
    _textCtrl.addListener(() => setState(() => _charCount = _textCtrl.text.length));
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _focusNode.dispose();
    _btnCtrl.dispose();
    super.dispose();
  }

  // ── SEND ──
  Future<void> _sendData() async {
    if (_textCtrl.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: 'Please describe your issue first');
      return;
    }

    _focusNode.unfocus();
    setState(() => _isSending = true);

    try {
      final sh  = await SharedPreferences.getInstance();
      final url = sh.getString('url') ?? '';
      final lid = sh.getString('lid') ?? '';

      final uri     = Uri.parse('$url/usersendcomplaint/');
      final request = http.MultipartRequest('POST', uri);
      request.fields['complaint'] = _textCtrl.text.trim();
      request.fields['lid']       = lid;
      if (_selectedCategory >= 0) {
        request.fields['category'] = _kCategories[_selectedCategory]['label'];
      }

      final response = await request.send();
      final respStr  = await response.stream.bytesToString();
      final data     = jsonDecode(respStr);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        if (!mounted) return;
        _showSuccessDialog();
      } else {
        Fluttertoast.showToast(msg: 'Could not send. Please try again.');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Connection error. Check your network.');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  // ── SUCCESS DIALOG ──
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: _kCardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72, height: 72,
                decoration: const BoxDecoration(color: _kTealPale, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, size: 36, color: _kTeal),
              ),
              const SizedBox(height: 20),
              const Text(
                'Sent Successfully!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _kTextPrimary),
              ),
              const SizedBox(height: 10),
              const Text(
                'Thank you for reaching out. Our team will review your message and respond shortly.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: _kTextSecondary, height: 1.5),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 280),
                        pageBuilder: (_, __, ___) => const ViewComplaints(title: 'My Complaints'),
                        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: const StadiumBorder(),
                    elevation: 0,
                    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('View My Complaints'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ViewComplaints(title: 'My Complaints')),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: _kWarmWhite,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildSliverHeader(),
            SliverToBoxAdapter(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  // ── SLIVER HEADER ──
  Widget _buildSliverHeader() {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: _kTeal,
      elevation: 0,
      leading: IconButton(
        icon: Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.20),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Colors.white),
        ),
        onPressed: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ViewComplaints(title: 'My Complaints')),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ViewComplaints(title: 'My Complaints')),
            ),
            icon: const Icon(Icons.history_rounded, size: 16, color: Colors.white),
            label: const Text('History', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          color: _kTeal,
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 48),
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.support_agent_rounded, size: 32, color: Colors.white),
                ),
                const SizedBox(height: 14),
                const Text(
                  'How can we help you?',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 6),
                // Padding(
                //   padding: const EdgeInsets.symmetric(horizontal: 40),
                //   child: Text(
                //     'Your feedback helps us improve your wellness experience.',
                //     textAlign: TextAlign.center,
                //     style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.8), height: 1.4),
                //   ),
                // ),
              ],
            ),
          ),
        ),
        title: const Text(
          'Support & Feedback',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        titlePadding: const EdgeInsets.only(left: 60, bottom: 16),
      ),
    );
  }

  // ── BODY ──
  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCategorySection(),
          const SizedBox(height: 24),
          _buildTextAreaSection(),
          const SizedBox(height: 28),
          _buildInfoTiles(),
          const SizedBox(height: 32),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  // ── CATEGORY CHIPS ──
  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CATEGORY',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: _kTextMuted,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_kCategories.length, (i) {
            final selected = _selectedCategory == i;
            return GestureDetector(
              onTap: () => setState(() =>
              _selectedCategory = selected ? -1 : i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? _kTeal : _kCardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? _kTeal : _kDivider,
                    width: 1.5,
                  ),
                  boxShadow: selected
                      ? [BoxShadow(color: _kTeal.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 3))]
                      : [const BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 1))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _kCategories[i]['icon'] as IconData,
                      size: 15,
                      color: selected ? Colors.white : _kTextSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _kCategories[i]['label'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : _kTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ── TEXT AREA ──
  Widget _buildTextAreaSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR MESSAGE',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: _kTextMuted,
          ),
        ),
        const SizedBox(height: 12),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: _kCardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isFocused ? _kTeal : _kDivider,
              width: _isFocused ? 1.8 : 1.2,
            ),
            boxShadow: _isFocused
                ? [BoxShadow(color: _kTeal.withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 4))]
                : [const BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Column(
            children: [
              TextField(
                controller: _textCtrl,
                focusNode: _focusNode,
                maxLines: 7,
                maxLength: _maxChars,
                buildCounter: (_,  {required currentLength, required isFocused, maxLength}) =>
                const SizedBox.shrink(),
                style: const TextStyle(
                  fontSize: 14,
                  color: _kTextPrimary,
                  height: 1.55,
                ),
                decoration: const InputDecoration(
                  hintText: "Tell us what's on your mind...",
                  hintStyle: TextStyle(color: _kTextMuted, fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(18),
                ),
              ),
              // Char counter bar
              Container(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '$_charCount / $_maxChars',
                      style: TextStyle(
                        fontSize: 11,
                        color: _charCount > _maxChars * 0.9 ? _kAmber : _kTextMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── INFO TILES ──
  Widget _buildInfoTiles() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kTealPale,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kTeal.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.schedule_rounded,
            text: 'We typically respond within 24–48 hours.',
          ),
          const SizedBox(height: 10),
          _InfoRow(
            icon: Icons.lock_outline_rounded,
            text: 'Your information is kept private and secure.',
          ),
          const SizedBox(height: 10),
          _InfoRow(
            icon: Icons.favorite_border_rounded,
            text: 'Every message helps us serve you better.',
          ),
        ],
      ),
    );
  }

  // ── SUBMIT BUTTON ──
  Widget _buildSubmitButton() {
    final hasContent = _textCtrl.text.trim().isNotEmpty;
    return ScaleTransition(
      scale: _btnScale,
      child: GestureDetector(
        onTapDown:   (_) => _btnCtrl.forward(),
        onTapUp:     (_) { _btnCtrl.reverse(); if (!_isSending) _sendData(); },
        onTapCancel: ()  => _btnCtrl.reverse(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 56,
          width: double.infinity,
          decoration: BoxDecoration(
            color: _isSending
                ? _kTeal.withOpacity(0.6)
                : hasContent ? _kTeal : _kTextMuted.withOpacity(0.5),
            borderRadius: BorderRadius.circular(28),
            boxShadow: hasContent && !_isSending
                ? [BoxShadow(color: _kTeal.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6))]
                : [],
          ),
          alignment: Alignment.center,
          child: _isSending
              ? const SizedBox(
            width: 22, height: 22,
            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
          )
              : const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.send_rounded, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Text(
                'Submit Complaint',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  INFO ROW HELPER
// ─────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: _kTealDark),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, color: _kTealDark, height: 1.4),
          ),
        ),
      ],
    );
  }
}


// import 'dart:convert';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'home.dart';
// import 'viewreply.dart';
//
// class SentComplaints extends StatefulWidget {
//   const SentComplaints({super.key, required this.title});
//   final String title;
//
//   @override
//   State<SentComplaints> createState() => _SentComplaintsState();
// }
//
// class _SentComplaintsState extends State<SentComplaints> {
//   final TextEditingController sentcomplaintscontroller = TextEditingController();
//   bool _isSending = false;
//
//   Future<void> _sendData() async {
//     if (sentcomplaintscontroller.text.trim().isEmpty) {
//       Fluttertoast.showToast(msg: "Please type your complaint first");
//       return;
//     }
//
//     setState(() => _isSending = true);
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url') ?? '';
//       String lid = sh.getString('lid').toString();
//
//       final uri = Uri.parse('$url/usersendcomplaint/');
//       var request = http.MultipartRequest('POST', uri);
//       request.fields['complaint'] = sentcomplaintscontroller.text;
//       request.fields['lid'] = lid;
//
//       var response = await request.send();
//       var respStr = await response.stream.bytesToString();
//       var data = jsonDecode(respStr);
//
//       if (response.statusCode == 200 && data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: "Sent successfully. We will look into it.");
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const ViewComplaints(title: 'My Complaints')),
//         );
//       } else {
//         Fluttertoast.showToast(msg: "Could not send complaint.");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Connection Error: $e");
//     } finally {
//       setState(() => _isSending = false);
//     }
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
//         title: const Text("Support & Feedback", style: TextStyle(fontWeight: FontWeight.w600)),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new, size: 20),
//           onPressed: () => Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const ViewComplaints(title: 'My Complaints')),
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             // Header Section
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
//               decoration: const BoxDecoration(
//                 color: primaryTeal,
//                 borderRadius: BorderRadius.only(
//                   bottomLeft: Radius.circular(30),
//                   bottomRight: Radius.circular(30),
//                 ),
//               ),
//               child: Column(
//                 children: [
//                   const Icon(Icons.support_agent_rounded, size: 50, color: Colors.white),
//                   const SizedBox(height: 15),
//                   const Text(
//                     "How can we help you?",
//                     style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 5),
//                   Text(
//                     "Your feedback helps us improve your wellness experience.",
//                     textAlign: TextAlign.center,
//                     style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 30),
//
//             // Complaint Input Area
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Column(
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(20),
//                       boxShadow: [
//                         BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
//                       ],
//                     ),
//                     child: TextField(
//                       controller: sentcomplaintscontroller,
//                       maxLines: 8,
//                       decoration: InputDecoration(
//                         hintText: "Tell us what's on your mind...",
//                         hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(20),
//                           borderSide: BorderSide.none,
//                         ),
//                         contentPadding: const EdgeInsets.all(20),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 30),
//
//                   // Submit Button
//                   SizedBox(
//                     width: double.infinity,
//                     height: 55,
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: primaryTeal,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                         elevation: 0,
//                       ),
//                       onPressed: _isSending ? null : _sendData,
//                       child: _isSending
//                           ? const CircularProgressIndicator(color: Colors.white)
//                           : const Text(
//                         "SUBMIT COMPLAINT",
//                         style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1),
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 20),
//                   TextButton.icon(
//                     onPressed: () => Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => const ViewComplaints(title: 'My Complaints')),
//                     ),
//                     icon: const Icon(Icons.history, size: 18, color: primaryTeal),
//                     label: const Text("View Previous Responses", style: TextStyle(color: primaryTeal)),
//                   )
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }// import 'dart:convert';
// // import 'dart:io';
// // import 'package:fluttertoast/fluttertoast.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:flutter/material.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// //
// // import 'home.dart';
// // import 'login.dart';
// // import 'viewreply.dart';
// //
// // void main() {
// //   runApp(const MyApp());
// // }
// //
// // class MyApp extends StatelessWidget {
// //   const MyApp({super.key});
// //
// //   // This widget is the root of your application.
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       title: 'Flutter Demo',
// //       theme: ThemeData(
// //         // This is the theme of your application.
// //         //
// //         // TRY THIS: Try running your application with "flutter run". You'll see
// //         // the application has a purple toolbar. Then, without quitting the app,
// //         // try changing the seedColor in the colorScheme below to Colors.green
// //         // and then invoke "hot reload" (save your changes or press the "hot
// //         // reload" button in a Flutter-supported IDE, or press "r" if you used
// //         // the command line to start the app).
// //         //
// //         // Notice that the counter didn't reset back to zero; the application
// //         // state is not lost during the reload. To reset the state, use hot
// //         // restart instead.
// //         //
// //         // This works for code too, not just values: Most code changes can be
// //         // tested with just a hot reload.
// //         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
// //         useMaterial3: true,
// //       ),
// //       home: const SentComplaints(title: 'Flutter Demo Home Page'),
// //     );
// //   }
// // }
// //
// // class SentComplaints extends StatefulWidget {
// //   const SentComplaints({super.key, required this.title});
// //
// //   // This widget is the home page of your application. It is stateful, meaning
// //   // that it has a State object (defined below) that contains fields that affect
// //   // how it looks.
// //
// //   // This class is the configuration for the state. It holds the values (in this
// //   // case the title) provided by the parent (in this case the App widget) and
// //   // used by the build method of the State. Fields in a Widget subclass are
// //   // always marked "final".
// //
// //   final String title;
// //
// //   @override
// //   State<SentComplaints> createState() => _SentComplaintsState();
// // }
// //
// // class _SentComplaintsState extends State<SentComplaints> {
// //
// //   TextEditingController sentcomplaintscontroller = new TextEditingController();
// //
// //
// //
// //
// //
// //
// //   Future<void> _sendData() async {
// //
// //     String usentcomplaints = sentcomplaintscontroller.text;
// //
// //
// //     SharedPreferences sh = await SharedPreferences.getInstance();
// //     String? url = sh.getString('url');
// //     String? lid = sh.getString('lid').toString();
// //
// //     if (url == null) {
// //       Fluttertoast.showToast(msg: "Server URL not found.");
// //       return;
// //     }
// //
// //     final uri = Uri.parse('$url/usersendcomplaint/');
// //     var request = http.MultipartRequest('POST', uri);
// //     request.fields['complaint'] = usentcomplaints;
// //     request.fields['lid'] = lid;
// //     try {
// //       var response = await request.send();
// //       var respStr = await response.stream.bytesToString();
// //       var data = jsonDecode(respStr);
// //
// //       if (response.statusCode == 200 && data['status'] == 'ok') {
// //         Fluttertoast.showToast(msg: "Submitted successfully.");
// //         Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewComplaints(title: '',)));
// //       } else {
// //         Fluttertoast.showToast(msg: "Submission failed.");
// //       }
// //     } catch (e) {
// //       Fluttertoast.showToast(msg: "Error: $e");
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //
// //     return WillPopScope( onWillPop: ()async{
// //       Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewComplaints(title: '',)));
// //       return false;
// //     },
// //       child: Scaffold(
// //         appBar: AppBar(
// //
// //           backgroundColor: Theme.of(context).colorScheme.inversePrimary,
// //           // Here we take the value from the SentComplaints object that was created by
// //           // the App.build method, and use it to set our appbar title.
// //           title: Text(widget.title),
// //         ),
// //         body: Center(
// //           // Center is a layout widget. It takes a single child and positions it
// //           // in the middle of the parent.
// //           child: SingleChildScrollView(
// //             child: Column(
// //
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: <Widget>[
// //
// //                 TextFormField(controller: sentcomplaintscontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Type your complaints..." ),),
// //                 SizedBox(height: 15,),
// //
// //
// //                 ElevatedButton(onPressed: (){
// //                   _sendData();
// //                 }, child: Text('Submit'))
// //
// //               ],
// //             ),
// //           ),
// //         ),
// //         // This trailing comma makes auto-formatting nicer for build methods.
// //       ),
// //     );
// //   }
// // }
