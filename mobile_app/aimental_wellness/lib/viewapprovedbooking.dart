import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'chatwithdoctor.dart';
import 'home.dart';

// ─────────────────────────────────────────────
//  ENTRY (for standalone testing)
// ─────────────────────────────────────────────
void main() {
  runApp(const ViewBookingApp());
}

class ViewBookingApp extends StatelessWidget {
  const ViewBookingApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Approved Bookings',
      theme: ThemeData(
        fontFamily: 'DM Sans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4974A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const ViewBookingApprooved(title: 'Approved Bookings'),
    );
  }
}

// ─────────────────────────────────────────────
//  CONSTANTS
// ─────────────────────────────────────────────
const Color _kAmber         = Color(0xFFD4974A);
const Color _kAmberDark     = Color(0xFFC4882F);
const Color _kWarmWhite     = Color(0xFFFDFAF6);
const Color _kSand          = Color(0xFFF5EFE6);
const Color _kCardBg        = Color(0xFFFFFFFF);
const Color _kTextPrimary   = Color(0xFF2C2416);
const Color _kTextSecondary = Color(0xFF7A6A52);
const Color _kTextMuted     = Color(0xFFB09E87);
const Color _kDivider       = Color(0xFFF0E9DF);

// Status color helper
Color _statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'approved':  return const Color(0xFF2A7A4F);
    case 'pending':   return const Color(0xFFC4882F);
    case 'cancelled': return const Color(0xFFB43333);
    default:          return const Color(0xFF5A7A9A);
  }
}

Color _statusBg(String status) {
  switch (status.toLowerCase()) {
    case 'approved':  return const Color(0xFFE8F5EE);
    case 'pending':   return const Color(0xFFFFF0DC);
    case 'cancelled': return const Color(0xFFFDE8E8);
    default:          return const Color(0xFFE8F0FD);
  }
}

// ─────────────────────────────────────────────
//  MAIN PAGE
// ─────────────────────────────────────────────
class ViewBookingApprooved extends StatefulWidget {
  const ViewBookingApprooved({super.key, required this.title});
  final String title;

  @override
  State<ViewBookingApprooved> createState() => _ViewBookingApproovedState();
}

class _ViewBookingApproovedState extends State<ViewBookingApprooved> {
  List<Map<String, dynamic>> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    try {
      final sh   = await SharedPreferences.getInstance();
      final urls = sh.getString('url') ?? '';
      final lid  = sh.getString('lid') ?? '';

      final response = await http.post(
        Uri.parse('$urls/userviewapproovedbooking/'),
        body: {'lid': lid},
      );

      final jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        final List<Map<String, dynamic>> temp = [];
        for (var item in jsonData['data']) {
          temp.add({
            'id':       item['id'].toString(),
            'doctorid': item['doctorid'].toString(),
            'date':     item['date'].toString(),
            'schedule': item['schedule'].toString(),
            'status':   item['status'].toString(),
            'doctor':   item['doctor'].toString(),
          });
        }
        if (mounted) setState(() { _bookings = temp; _loading = false; });
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint('Error fetching bookings: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openChat(Map<String, dynamic> booking) async {
    final sh = await SharedPreferences.getInstance();
    await sh.setString('doctorid', booking['doctorid']);
    await sh.setString('doctor',   booking['doctor']);

    if (!mounted) return;
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => ChatWithDoctor(title: booking['doctor']),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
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
            : _bookings.isEmpty
            ? _buildEmpty()
            : _buildList(),
      ),
    );
  }

  // ── APP BAR ──
  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(68),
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
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '${_bookings.length} confirmed session${_bookings.length == 1 ? '' : 's'}',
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
            decoration: BoxDecoration(color: _kSand, shape: BoxShape.circle),
            child: const Icon(Icons.calendar_today_outlined, size: 32, color: _kTextMuted),
          ),
          const SizedBox(height: 16),
          const Text(
            'No approved bookings',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _kTextPrimary),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your confirmed sessions will appear here.',
            style: TextStyle(fontSize: 13, color: _kTextMuted),
          ),
        ],
      ),
    );
  }

  // ── LIST ──
  Widget _buildList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      itemCount: _bookings.length + 1,
      itemBuilder: (ctx, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 14),
            child: Text(
              'YOUR SESSIONS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: _kTextMuted,
              ),
            ),
          );
        }
        return _BookingCard(
          booking: _bookings[i - 1],
          onChat: () => _openChat(_bookings[i - 1]),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  BOOKING CARD
// ─────────────────────────────────────────────
class _BookingCard extends StatefulWidget {
  final Map<String, dynamic> booking;
  final VoidCallback onChat;

  const _BookingCard({required this.booking, required this.onChat});

  @override
  State<_BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<_BookingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
    _scale = Tween<double>(begin: 1.0, end: 0.975)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b      = widget.booking;
    final status = b['status'];

    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown:   (_) => _ctrl.forward(),
        onTapUp:     (_) => _ctrl.reverse(),
        onTapCancel: ()  => _ctrl.reverse(),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: _kCardBg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: Color(0x10000000), blurRadius: 16, offset: Offset(0, 3)),
              BoxShadow(color: Color(0x06000000), blurRadius: 4,  offset: Offset(0, 1)),
            ],
            border: Border.all(color: const Color(0x0D2C2416)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Card header: doctor avatar + name + status badge ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    // Doctor avatar
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: _kSand,
                        shape: BoxShape.circle,
                        border: Border.all(color: _kDivider, width: 1.5),
                      ),
                      child: const Icon(Icons.person_outline_rounded, size: 22, color: _kTextMuted),
                    ),
                    const SizedBox(width: 12),

                    // Doctor name + "Doctor" label
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b['doctor'],
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _kTextPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'ID: ${b['doctorid']}',
                            style: const TextStyle(fontSize: 11, color: _kTextMuted),
                          ),
                        ],
                      ),
                    ),

                    // Status badge
                    _StatusBadge(status: status),
                  ],
                ),
              ),

              // ── Divider ──
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Divider(height: 1, color: _kDivider),
              ),

              // ── Info rows ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.calendar_month_outlined,
                      label: 'Date',
                      value: b['date'],
                    ),
                    const SizedBox(height: 10),
                    _InfoRow(
                      icon: Icons.access_time_rounded,
                      label: 'Schedule',
                      value: b['schedule'],
                    ),
                  ],
                ),
              ),

              // ── Chat button ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: widget.onChat,
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                    label: const Text('Chat with Doctor'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kAmber,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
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
//  STATUS BADGE
// ─────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _statusBg(status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(
              color: _statusColor(status),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _statusColor(status),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  INFO ROW
// ─────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: _kSand,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: _kAmber),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: _kTextMuted, fontWeight: FontWeight.w500, letterSpacing: 0.3),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 13, color: _kTextPrimary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }
}

// import 'dart:convert';
//
// import 'package:aimental_wellness/chatwithdoctor.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// import 'home.dart';
// import 'userviewschedule.dart';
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
//       home: ViewBookingApprooved(title: 'View Users'),
//     );
//   }
// }
//
// class ViewBookingApprooved extends StatefulWidget {
//   const ViewBookingApprooved({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ViewBookingApprooved> createState() => _ViewBookingApproovedState();
// }
//
// class _ViewBookingApproovedState extends State<ViewBookingApprooved> {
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
//       String img = sh.getString('img_url') ?? '';
//       String lid = sh.getString('lid').toString();
//       String apiUrl = '$urls/userviewapproovedbooking/';
//
//       var response = await http.post(Uri.parse(apiUrl), body: {'lid':lid});
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         List<Map<String, dynamic>> tempList = [];
//         for (var item in jsonData['data']) {
//           tempList.add({
//             'id': item['id'].toString(),
//             'doctorid': item['doctorid'].toString(),
//             'date': item['date'].toString(),
//             'schedule': item['schedule'].toString(),
//             'status': item['status'].toString(),
//             'doctor': item['doctor'].toString(),
//           });
//         }
//         setState(() {
//           users = tempList;
//           filteredUsers = tempList
//               .where((user) =>
//               user['schedule']
//                   .toString()
//                   .toLowerCase()
//                   .contains(searchValue.toLowerCase()))
//               .toList();
//           nameSuggestions = users.map((e) => e['schedule'].toString()).toSet().toList();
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
//                   title: Text(user['status'], style: TextStyle(fontWeight: FontWeight.bold)),
//                   subtitle: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Text("id: ${user['id']}"),
//                       Text("doctorid: ${user['doctorid']}"),
//                       Text("date: ${user['date']}"),
//                       Text("status: ${user['status']}"),
//                       Text("doctor: ${user['doctor']}"),
//                       ElevatedButton(onPressed: () async {
//
//                         SharedPreferences sh=await SharedPreferences.getInstance();
//                         sh.setString('doctorid', user['doctorid'].toString());
//                         sh.setString('doctor', user['doctor'].toString());
//                         Navigator.push(context, MaterialPageRoute(builder: (context)=>ChatWithDoctor(title: '',)));
//
//                       }, child: Text('Chat'))
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ));
//   }
// }
