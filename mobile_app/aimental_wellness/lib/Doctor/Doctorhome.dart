import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aimental_wellness/Doctor/addschedule.dart';
import 'package:aimental_wellness/Doctor/doctorviewacceptedbooking.dart';
import 'package:aimental_wellness/Doctor/doctorviewbooking.dart';
import 'package:aimental_wellness/Doctor/doctorviewprofile.dart';
import 'package:aimental_wellness/Doctor/viewschedule.dart';
import 'package:aimental_wellness/Doctor/doctorchangepassword.dart';
import '../login.dart';

class DoctorHome extends StatefulWidget {
  const DoctorHome({super.key});

  @override
  State<DoctorHome> createState() => _DoctorHomeState();
}

class _DoctorHomeState extends State<DoctorHome> {
  String doctorName = "Doctor";

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  _loadName() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String? lid = sh.getString('lid');
    String? url = sh.getString('url');

    if (lid != null && url != null) {
      try {
        final response = await http.post(
          Uri.parse('$url/doctorviewprofile_post/'),
          body: {'lid': lid},
        );

        if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          print("DEBUG DATA: $data"); // This will show in your terminal/console

          if (data['status'] == 'ok') {
            setState(() {
              // Be careful: Ensure the key is 'name' or 'doctorname'
              // check your Django return value!
              doctorName = data['name'].toString();
            });
          } else {
            print("Server returned status: ${data['status']}");
          }
        }
      } catch (e) {
        print("Network Error: $e");
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4DB6AC); // Our Wellness Teal

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () => _showLogoutDialog(context),
          ),
          const SizedBox(width: 10),
        ],
      ),
      drawer: _buildDrawer(context, primaryColor),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(),
            const SizedBox(height: 25),
            // _buildStatSummary(primaryColor),
            const SizedBox(height: 30),
            const Text(
              'Patient Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  _ActionCard(
                    title: 'New Requests',
                    subtitle: 'Pending bookings',
                    color: Colors.orangeAccent,
                    icon: Icons.pending_actions_rounded,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DoctorViewBooking(title: 'Bookings'))),
                  ),
                  _ActionCard(
                    title: 'Active Patients',
                    subtitle: 'Chat & Sessions',
                    color: primaryColor,
                    icon: Icons.chat_bubble_outline_rounded,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DoctorViewAcceptedBooking(title: 'Active Sessions'))),
                  ),
                  _ActionCard(
                    title: 'Add Slot',
                    subtitle: 'Set availability',
                    color: Colors.blueAccent,
                    icon: Icons.more_time_rounded,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddSchedule(title: 'Add Schedule'))),
                  ),
                  _ActionCard(
                    title: 'My Schedule',
                    subtitle: 'Manage slots',
                    color: Colors.indigoAccent,
                    icon: Icons.calendar_view_day_rounded,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ViewSchedule(title: 'Schedules'))),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Row(
      children: [
        const CircleAvatar(
          radius: 28,
          backgroundColor: Color(0xFF4DB6AC),
          child: Icon(Icons.person, color: Colors.white, size: 30),
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, Dr. $doctorName',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('Have a peaceful day helping others.',
                style: TextStyle(color: Colors.black54, fontSize: 14)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatSummary(Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem("Today", "5 Sessions"),
          Container(width: 1, height: 40, color: Colors.white24),
          _statItem("Requests", "3 Pending"),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context, Color color) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: color, // This is where the background color goes
            ),
            accountName: Text("Dr. $doctorName"),
            accountEmail: const Text("Verified Mental Wellness Expert"),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.medical_services, color: Color(0xFF4DB6AC)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text("My Profile"),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const Doctorviewprofile(title: 'Profile'))),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text("Password"),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DoctorChangepassword(title: 'Change Password'))),
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () => _showLogoutDialog(context),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to exit?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const MyLoginPage(title: '')), (r) => false), child: const Text("Logout", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionCard({required this.title, required this.subtitle, required this.color, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.1), radius: 25, child: Icon(icon, color: color, size: 28)),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.black38, fontSize: 11), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}// import 'package:aimental_wellness/Doctor/addschedule.dart';
// import 'package:aimental_wellness/Doctor/doctorviewacceptedbooking.dart';
// import 'package:aimental_wellness/sentfeedback.dart';
// import 'package:flutter/material.dart';
//
// import '../login.dart';
// import 'doctorchangepassword.dart';
// import 'doctorviewbooking.dart';
// import 'doctorviewprofile.dart';
// import 'viewschedule.dart';
//
//
//
//
// void main() {
//   runApp(const MaterialApp(
//     debugShowCheckedModeBanner: false,
//     home: DoctorHome(),
//   ));
// }
//
// class DoctorHome extends StatefulWidget {
//   const DoctorHome({super.key});
//
//   @override
//   State<DoctorHome> createState() => _DoctorHomeState();
// }
//
// class _DoctorHomeState extends State<DoctorHome> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       // drawer: const Drawer(
//       //   child: DrawerContent(),
//       // ),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         iconTheme: const IconThemeData(color: Colors.black87),
//         // actions: const [
//         //   Icon(Icons.notifications_none),
//         //   SizedBox(width: 16),
//         // ],
//       ),
//       backgroundColor: const Color(0xFFF5F6FA),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 CircleAvatar(
//                   backgroundImage: AssetImage('assets/user.jpg'),
//                   radius: 25,
//                 ),
//                 SizedBox(width: 12),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Hello Doctor,',
//                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                     Text(
//                       'What do you want to do today?',
//                       style: TextStyle(color: Colors.black54),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 30),
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: const [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(''),
//                       SizedBox(height: 6),
//                       Text(
//                         '',
//                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                       ),
//                     ],
//                   ),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(''),
//                       SizedBox(height: 6),
//                       Text(
//                         '',
//                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 25),
//             const Text(
//               'Quick Actions',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 15),
//             Expanded(
//               child: GridView.count(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 15,
//                 mainAxisSpacing: 15,
//                 children: [
//                   ActionCard(
//                     title: 'Profile',
//                     color: Colors.pinkAccent,
//                     icon: Icons.verified_user,
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => Doctorviewprofile(title: '')),
//                       );
//                     },
//                   ),
//                   ActionCard(
//                     title: 'Change Password',
//                     color: Colors.deepPurple,
//                     icon: Icons.table_view_outlined,
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => DoctorChangepassword(title: '')),
//                       );
//                     },
//                   ), ActionCard(
//                     title: 'Addschedule',
//                     color: Colors.deepPurple,
//                     icon: Icons.table_view_outlined,
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => AddSchedule(title: '')),
//                       );
//                     },
//                   ),ActionCard(
//                     title: 'viewschedule',
//                     color: Colors.deepPurple,
//                     icon: Icons.table_view_outlined,
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => ViewSchedule(title: '')),
//                       );
//                     },
//                   ),ActionCard(
//                     title: 'viewbooking',
//                     color: Colors.deepPurple,
//                     icon: Icons.table_view_outlined,
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => DoctorViewBooking(title: '')),
//                       );
//                     },
//                   ),ActionCard(
//                     title: 'view accepted booking',
//                     color: Colors.deepPurple,
//                     icon: Icons.table_view_outlined,
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => DoctorViewAcceptedBooking(title: '')),
//                       );
//                     },
//                   ),
//
//                   ActionCard(
//                     title: 'logout',
//                     color: Colors.deepPurple,
//                     icon: Icons.table_view_outlined,
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => MyLoginPage(title: '')),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class ActionCard extends StatelessWidget {
//   final String title;
//   final Color color;
//   final IconData icon;
//   final VoidCallback? onTap; // ADD this
//
//   const ActionCard({
//     super.key,
//     required this.title,
//     required this.color,
//     required this.icon,
//     this.onTap, // ADD this
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap, // USE this
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             CircleAvatar(
//               backgroundColor: color,
//               child: Icon(icon, color: Colors.white),
//             ),
//             const SizedBox(height: 10),
//             Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
