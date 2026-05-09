import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────
//  ENTRY (for standalone testing)
// ─────────────────────────────────────────────
void main() {
  runApp(const MyChatApp());
}

class MyChatApp extends StatelessWidget {
  const MyChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chat with Doctor',
      theme: ThemeData(
        fontFamily: 'DM Sans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00BCD4),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const ChatWithDoctor(title: ''),
    );
  }
}

// ─────────────────────────────────────────────
//  CONSTANTS
// ─────────────────────────────────────────────
const Color _kCyan          = Color(0xFF26C6DA);
const Color _kCyanDark      = Color(0xFF00ACC1);
const Color _kCyanPale      = Color(0xFFE0F7FA);
const Color _kAmber         = Color(0xFFD4974A);
const Color _kWarmWhite     = Color(0xFFFDFAF6);
const Color _kSenderBubble  = Color(0xFFD4F1F9);
const Color _kReceiverBubble= Color(0xFFF2F2F2);
const Color _kTextPrimary   = Color(0xFF1A1A2E);
const Color _kTextSecondary = Color(0xFF6B7280);
const Color _kTextMuted     = Color(0xFFB0B8C1);
const Color _kDivider       = Color(0xFFEEEEEE);
const Color _kInputBg       = Color(0xFFF7F8FA);
const Color _kOnline        = Color(0xFF4CAF50);

// ─────────────────────────────────────────────
//  DATA MODEL
// ─────────────────────────────────────────────
class ChatMessage {
  final String content;
  final String type; // "sender" | "receiver"
  final DateTime time;

  ChatMessage({
    required this.content,
    required this.type,
    DateTime? time,
  }) : time = time ?? DateTime.now();
}

// ─────────────────────────────────────────────
//  CHAT PAGE
// ─────────────────────────────────────────────
class ChatWithDoctor extends StatefulWidget {
  const ChatWithDoctor({super.key, required this.title});
  final String title;

  @override
  State<ChatWithDoctor> createState() => _ChatWithDoctorState();
}

class _ChatWithDoctorState extends State<ChatWithDoctor> {
  final TextEditingController _messageCtrl = TextEditingController();
  final ScrollController _scrollCtrl       = ScrollController();

  List<ChatMessage> _messages = [];
  String _doctorName          = '';
  bool _isSending             = false;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _viewMessages();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => _viewMessages());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── FETCH MESSAGES ──
  Future<void> _viewMessages() async {
    try {
      final pref = await SharedPreferences.getInstance();
      final name = pref.getString('doctor') ?? '';
      final urls = pref.getString('url') ?? '';
      final lid  = pref.getString('lid') ?? '';
      final did  = pref.getString('doctorid') ?? '';

      final response = await http.post(
        Uri.parse('$urls/User_viewchat/'),
        body: {'from_id': lid, 'to_id': did},
      );

      final jsonData = json.decode(response.body);
      if (jsonData['status'] != null) {
        final arr = jsonData['data'] as List;
        final List<ChatMessage> temp = arr.map((item) {
          final isMe = lid == item['from'].toString();
          return ChatMessage(
            content: item['msg'],
            type: isMe ? 'sender' : 'receiver',
          );
        }).toList();

        if (mounted) {
          setState(() {
            _doctorName = name;
            _messages   = temp;
          });
          _scrollToBottom();
        }
      }
    } catch (e) {
      debugPrint('View messages error: $e');
    }
  }

  // ── SEND MESSAGE ──
  Future<void> _sendMessage() async {
    final text = _messageCtrl.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);

    // Optimistic UI
    setState(() {
      _messages.add(ChatMessage(content: text, type: 'sender'));
      _messageCtrl.clear();
    });
    _scrollToBottom();

    try {
      final pref = await SharedPreferences.getInstance();
      final urls = pref.getString('url') ?? '';
      final lid  = pref.getString('lid') ?? '';
      final did  = pref.getString('doctorid') ?? '';

      await http.post(
        Uri.parse('$urls/User_sendchat/'),
        body: {'message': text, 'from_id': lid, 'to_id': did},
      );
    } catch (e) {
      debugPrint('Send message error: $e');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── BUILD ──
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kWarmWhite,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildInputBar(),
        ],
      ),
    );
  }

  // ── APP BAR ──
  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: _kDivider)),
          boxShadow: [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                // Back button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: _kTextPrimary),
                  ),
                ),

                const SizedBox(width: 12),

                // Doctor avatar
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: _kCyanPale,
                      child: Text(
                        _doctorName.isNotEmpty ? _doctorName[0].toUpperCase() : 'D',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _kCyanDark,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        width: 10, height: 10,
                        decoration: BoxDecoration(
                          color: _kOnline,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 10),

                // Doctor info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _doctorName.isNotEmpty ? _doctorName : 'Doctor',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _kTextPrimary,
                          letterSpacing: -0.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Text(
                        'Online',
                        style: TextStyle(fontSize: 11, color: _kOnline, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),

                // More options
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.more_vert_rounded, size: 18, color: _kTextSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── MESSAGE LIST ──
  Widget _buildMessageList() {
    if (_messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(color: _kCyanPale, shape: BoxShape.circle),
              child: const Icon(Icons.chat_bubble_outline_rounded, size: 28, color: _kCyan),
            ),
            const SizedBox(height: 14),
            const Text('No messages yet', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _kTextPrimary)),
            const SizedBox(height: 6),
            const Text('Start the conversation below.', style: TextStyle(fontSize: 13, color: _kTextMuted)),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollCtrl,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      itemCount: _messages.length,
      itemBuilder: (ctx, i) {
        final msg       = _messages[i];
        final isSender  = msg.type == 'sender';
        final showAvatar = !isSender &&
            (i == 0 || _messages[i - 1].type == 'sender');

        return _MessageBubble(
          message: msg,
          isSender: isSender,
          showAvatar: showAvatar,
          doctorInitial: _doctorName.isNotEmpty ? _doctorName[0].toUpperCase() : 'D',
        );
      },
    );
  }

  // ── INPUT BAR ──
  Widget _buildInputBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _kDivider)),
        boxShadow: [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, -2))],
      ),
      padding: EdgeInsets.only(
        left: 14, right: 14,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Add button
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: _kCyanPale,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded, color: _kCyanDark, size: 20),
            ),
          ),

          const SizedBox(width: 10),

          // Text input
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 44, maxHeight: 120),
              decoration: BoxDecoration(
                color: _kInputBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _kDivider),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: TextField(
                controller: _messageCtrl,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 14, color: _kTextPrimary, height: 1.4),
                decoration: const InputDecoration(
                  hintText: 'Write message…',
                  hintStyle: TextStyle(color: _kTextMuted, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Send button
          GestureDetector(
            onTap: _sendMessage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: _isSending ? _kCyanDark.withOpacity(0.7) : _kCyan,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: _kCyan.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: _isSending
                  ? const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
                  : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  MESSAGE BUBBLE WIDGET
// ─────────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isSender;
  final bool showAvatar;
  final String doctorInitial;

  const _MessageBubble({
    required this.message,
    required this.isSender,
    required this.showAvatar,
    required this.doctorInitial,
  });

  String _formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 3,
        bottom: 3,
        left: isSender ? 48 : 0,
        right: isSender ? 0 : 48,
      ),
      child: Row(
        mainAxisAlignment: isSender ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Doctor avatar (receiver side)
          if (!isSender) ...[
            showAvatar
                ? CircleAvatar(
              radius: 14,
              backgroundColor: const Color(0xFFE0F7FA),
              child: Text(
                doctorInitial,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _kCyanDark,
                ),
              ),
            )
                : const SizedBox(width: 28),
            const SizedBox(width: 6),
          ],

          // Bubble
          Flexible(
            child: Column(
              crossAxisAlignment: isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSender ? _kSenderBubble : _kReceiverBubble,
                    borderRadius: BorderRadius.only(
                      topLeft:     const Radius.circular(20),
                      topRight:    const Radius.circular(20),
                      bottomLeft:  Radius.circular(isSender ? 20 : 4),
                      bottomRight: Radius.circular(isSender ? 4 : 20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    message.content,
                    style: const TextStyle(
                      fontSize: 14,
                      color: _kTextPrimary,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message.time),
                  style: const TextStyle(fontSize: 10, color: _kTextMuted),
                ),
              ],
            ),
          ),

          // Sender checkmark
          if (isSender) ...[
            const SizedBox(width: 4),
            const Icon(Icons.done_all_rounded, size: 14, color: _kCyan),
          ],
        ],
      ),
    );
  }
}

// import 'dart:async';
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// void main() {
//   runApp(const MyChatApp());
// }
//
// class MyChatApp extends StatelessWidget {
//   const MyChatApp({super.key});
//
//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//       ),
//       home: const ChatWithDoctor(title: 'Flutter Demo Home Page'),
//     );
//   }
// }
//
// class ChatWithDoctor extends StatefulWidget {
//   const ChatWithDoctor({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<ChatWithDoctor> createState() => _ChatWithDoctorState();
// }
//
// class ChatMessage {
//   String messageContent;
//   String messageType;
//
//   ChatMessage({required this.messageContent, required this.messageType});
// }
//
// class _ChatWithDoctorState extends State<ChatWithDoctor> {
//   int _counter = 0;
//   String name = "";
//
//   _ChatWithDoctorState() {
//     Timer.periodic(Duration(seconds: 2), (_) {
//       view_message();
//     });
//   }
//
//   List<ChatMessage> messages = [];
//
//
//   TextEditingController te_message = TextEditingController();
//
//   List<String> from_id_ = <String>[];
//   List<String> to_id_ = <String>[];
//   List<String> message_ = <String>[];
//   List<String> date_ = <String>[];
//   // List<String> time_ = <String>[];
//
//   Future<void> view_message() async {
//     final pref = await SharedPreferences.getInstance();
//     name = pref.getString("doctor").toString();
//
//     setState(() {
//       name = name;
//     });
//
//     List<String> from_id = <String>[];
//     List<String> to_id = <String>[];
//     List<String> message = <String>[];
//     List<String> date = <String>[];
//     // List<String> time = <String>[];
//
//     try {
//       final pref = await SharedPreferences.getInstance();
//       String urls = pref.getString('url').toString();
//       String url = '$urls/User_viewchat/';
//
//       var data = await http.post(Uri.parse(url), body: {
//         'from_id': pref.getString("lid").toString(),
//         'to_id': pref.getString("doctorid").toString()
//       });
//       var jsondata = json.decode(data.body);
//       String status = jsondata['status'];
//       print(status);
//
//       var arr = jsondata["data"];
//       print(arr);
//
//
//       messages.clear();
//
//
//       for (int i = 0; i < arr.length; i++) {
//         from_id.add(arr[i]['from'].toString());
//         to_id.add(arr[i]['to'].toString());
//         message.add(arr[i]['msg']);
//         date.add(arr[i]['date'].toString());
//         // time.add(arr[i]['date'].toString());
//
//         if (pref.getString("lid").toString() == arr[i]['from'].toString()) {
//           messages.add(ChatMessage(
//               messageContent: arr[i]['msg'], messageType: "sender"));
//         } else {
//           messages.add(ChatMessage(
//               messageContent: arr[i]['msg'], messageType: "receiver"));
//         }
//       }
//
//       // messages.add(ChatMessage(messageContent: "....", messageType: "sender"));
//
//       setState(() {
//         from_id_ = from_id;
//         to_id_ = to_id;
//         message_ = message;
//         date_ = date;
//         // time_ = time;
//
//         messages = messages;
//       });
//
//       print(status);
//     } catch (e) {
//       print("Error ------------------- " + e.toString());
//       //there is error during converting file image to base64 encoding.
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         backgroundColor: Colors.white,
//         elevation: 0.0,
//         leadingWidth: 0.0,
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             CircleAvatar(
//               backgroundColor: Colors.grey.shade300,
//               radius: 20.0,
//               child: IconButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                 },
//                 splashRadius: 1.0,
//                 icon: Icon(
//                   Icons.arrow_back_ios_new,
//                   size: 24.0,
//                 ),
//               ),
//             ),
//             Text(
//               name,
//             ),
//             SizedBox(
//               width: 40.0,
//             ),
//           ],
//         ),
//       ),
//       body: Stack(
//         children: <Widget>[
//           ListView.builder(
//             itemCount: messages.length,
//             shrinkWrap: true,
//             padding: EdgeInsets.only(top: 10, bottom: 50),
//             physics: ScrollPhysics(),
//             itemBuilder: (context, index) {
//               return Container(
//                 padding:
//                 EdgeInsets.only(left: 14, right: 14, top: 10, bottom: 10),
//                 child: Align(
//                   alignment: (messages[index].messageType == "receiver"
//                       ? Alignment.topLeft
//                       : Alignment.topRight),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(20),
//                       color: (messages[index].messageType == "receiver"
//                           ? Colors.grey.shade200
//                           : Colors.blue[200]),
//                     ),
//                     padding: EdgeInsets.all(16),
//                     child: Text(
//                       messages[index].messageContent,
//                       style: TextStyle(fontSize: 15),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//           Align(
//             alignment: Alignment.bottomLeft,
//             child: Container(
//               padding: EdgeInsets.only(left: 10, bottom: 10, top: 10),
//               height: 60,
//               width: double.infinity,
//               color: Colors.white,
//               child: Row(
//                 children: <Widget>[
//                   GestureDetector(
//                     onTap: () {},
//                     child: Container(
//                       height: 30,
//                       width: 30,
//                       decoration: BoxDecoration(
//                         color: Colors.cyan,
//                         borderRadius: BorderRadius.circular(30),
//                       ),
//                       child: Icon(
//                         Icons.add,
//                         color: Colors.white,
//                         size: 20,
//                       ),
//                     ),
//                   ),
//                   SizedBox(
//                     width: 15,
//                   ),
//                   Expanded(
//                     child: TextField(
//                       controller: te_message,
//                       decoration: InputDecoration(
//                           hintText: "Write message...",
//                           hintStyle: TextStyle(color: Colors.black54),
//                           border: InputBorder.none),
//                     ),
//                   ),
//                   SizedBox(
//                     width: 15,
//                   ),
//                   FloatingActionButton(
//                     onPressed: () async {
//                       String fid = "";
//                       String toid = "";
//                       String message = te_message.text.toString();
//
//                       /////
//                       try {
//                         final pref = await SharedPreferences.getInstance();
//                         String ip = pref.getString("url").toString();
//
//                         String url = ip + "/User_sendchat/";
//
//                         var data = await http.post(Uri.parse(url), body: {
//                           'message': message,
//                           'from_id': pref.getString("lid").toString(),
//                           'to_id': pref.getString("doctorid").toString()
//                         });
//                         var jsondata = json.decode(data.body);
//                         String status = jsondata['status'];
//
//                         te_message.text = "";
//
//                         var arr = jsondata["data"];
//
//                         setState(() {});
//
//                         print("");
//                       } catch (e) {
//                         print("Error ------------------- " + e.toString());
//                         //there is error during converting file image to base64 encoding.
//                       }
//                     },
//                     child: Icon(
//                       Icons.send,
//                       color: Colors.white,
//                       size: 18,
//                     ),
//                     backgroundColor: Colors.cyan,
//                     elevation: 0,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
