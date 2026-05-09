import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:aimental_wellness/Doctor/chatwithuser.dart';
import 'Doctorhome.dart';

class DoctorViewAcceptedBooking extends StatefulWidget {
  const DoctorViewAcceptedBooking({super.key, required this.title});
  final String title;

  @override
  State<DoctorViewAcceptedBooking> createState() => _DoctorViewAcceptedBookingState();
}

class _DoctorViewAcceptedBookingState extends State<DoctorViewAcceptedBooking> {
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> filteredUsers = [];
  bool isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchAcceptedBookings();
  }

  Future<void> fetchAcceptedBookings() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid').toString();

      var response = await http.post(Uri.parse('$urls/doctorviewacceptedbooking/'), body: {'lid': lid});
      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        List<Map<String, dynamic>> tempList = List<Map<String, dynamic>>.from(jsonData['data']);
        setState(() {
          users = tempList;
          filteredUsers = tempList;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error: $e");
    }
  }

  void _filterSearch(String query) {
    setState(() {
      filteredUsers = users
          .where((u) => u['name'].toString().toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4DB6AC);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DoctorHome()));
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: primaryColor,
          title: const Text("My Active Patients", style: TextStyle(color: Colors.white)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                onChanged: _filterSearch,
                decoration: InputDecoration(
                  hintText: "Search patient name...",
                  prefixIcon: const Icon(Icons.search, color: primaryColor),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: primaryColor))
            : filteredUsers.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: filteredUsers.length,
          itemBuilder: (context, index) {
            return _buildPatientCard(filteredUsers[index], primaryColor);
          },
        ),
      ),
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> user, Color primaryColor) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: primaryColor.withOpacity(0.1),
              child: Text(user['name'][0].toUpperCase(),
                  style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 20)),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("Session: ${user['scheduledate']}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  Text("Time: ${user['from_time']} - ${user['to_time']}",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              onPressed: () async {
                SharedPreferences sh = await SharedPreferences.getInstance();
                sh.setString('userid', user['userid'].toString());
                sh.setString('name', user['name'].toString());
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ChatWithUser(title: 'Chat')));
              },
              icon: Icon(Icons.chat_bubble_outline, color: primaryColor),
              tooltip: "Start Consultation",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text("No active sessions found", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}// import 'dart:convert';
//
// import 'package:aimental_wellness/Doctor/chatwithuser.dart';
// import 'package:aimental_wellness/Doctor/editschedule.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// import '../home.dart';
// import 'Doctorhome.dart';
//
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
//       home: DoctorViewAcceptedBooking(title: 'View Users'),
//     );
//   }
// }
//
// class DoctorViewAcceptedBooking extends StatefulWidget {
//   const DoctorViewAcceptedBooking({super.key, required this.title});
//   final String title;
//
//   @override
//   State<DoctorViewAcceptedBooking> createState() => _DoctorViewAcceptedBookingState();
// }
//
// class _DoctorViewAcceptedBookingState extends State<DoctorViewAcceptedBooking> {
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
//       String apiUrl = '$urls/doctorviewacceptedbooking/';
//
//       var response = await http.post(Uri.parse(apiUrl), body: {
//         'lid':lid
//       });
//       var jsonData = json.decode(response.body);
//
//       if (jsonData['status'] == 'ok') {
//         List<Map<String, dynamic>> tempList = [];
//         for (var item in jsonData['data']) {
//           tempList.add({
//             'id': item['id'].toString(),
//             'scheduledate': item['scheduledate'].toString(),
//             'name': item['name'].toString(),
//             'userid': item['userid'].toString(),
//             'Bookingdate': item['Bookingdate'].toString(),
//             'from_time': item['from_time'].toString(),
//             'to_time': item['to_time'].toString(),
//             'status': item['status'].toString(),
//           });
//         }
//         setState(() {
//           users = tempList;
//           filteredUsers = tempList
//               .where((user) =>
//               user['id']
//                   .toString()
//                   .toLowerCase()
//                   .contains(searchValue.toLowerCase()))
//               .toList();
//           nameSuggestions = users.map((e) => e['id'].toString()).toSet().toList();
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
//             MaterialPageRoute(builder: (context) => const DoctorHome()),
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
//
//                   title: Text(user['name'], style: TextStyle(fontWeight: FontWeight.bold)),
//                   subtitle: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text("scheduledate: ${user['scheduledate']}"),
//                       Text("Bookingdate: ${user['Bookingdate']}"),
//                       Text("from_time: ${user['from_time']}"),
//                       Text("to_time: ${user['to_time']}"),
//                       Text("status: ${user['status']}"),
//                       Text("userid: ${user['userid']}"),
//
//                       ElevatedButton(onPressed: () async {
//                         SharedPreferences sh=await SharedPreferences.getInstance();
//                         sh.setString('userid', user['userid'].toString());
//                         sh.setString('name', user['name'].toString());
//                         Navigator.push(context, MaterialPageRoute(builder: (context)=>ChatWithUser(title: '',)));
//
//                       }, child: Text('Chat'))
//
//
//
//
//                                          ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ));
//   }
// }
//
//
//
