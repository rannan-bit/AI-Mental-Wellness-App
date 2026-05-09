import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'Doctorhome.dart';

class DoctorViewBooking extends StatefulWidget {
  const DoctorViewBooking({super.key, required this.title});
  final String title;

  @override
  State<DoctorViewBooking> createState() => _DoctorViewBookingState();
}

class _DoctorViewBookingState extends State<DoctorViewBooking> {
  List<Map<String, dynamic>> filteredBookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookings("");
  }

  Future<void> fetchBookings(String searchValue) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid').toString();

      var response = await http.post(Uri.parse('$urls/doctorviewbooking/'), body: {'lid': lid});
      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        setState(() {
          filteredBookings = List<Map<String, dynamic>>.from(jsonData['data']);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Fluttertoast.showToast(msg: "Error fetching bookings");
    }
  }

  Future<void> updateRequestStatus(String id, String action) async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url') ?? '';
    String endpoint = action == 'accept' ? 'doctoracceptrequest' : 'doctorrejectrequest';

    try {
      final response = await http.post(Uri.parse('$url/$endpoint/'), body: {'id': id});
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          Fluttertoast.showToast(msg: action == 'accept' ? 'Accepted successfully' : 'Request rejected');
          fetchBookings(""); // Refresh list
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error updating status");
    }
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
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          elevation: 0,
          backgroundColor: primaryColor,
          title: const Text("Patient Bookings", style: TextStyle(color: Colors.white)),
          centerTitle: true,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: primaryColor))
            : filteredBookings.isEmpty
            ? const Center(child: Text("No bookings found"))
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: filteredBookings.length,
          itemBuilder: (context, index) {
            final booking = filteredBookings[index];
            return _buildBookingCard(booking, primaryColor);
          },
        ),
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking, Color primaryColor) {
    bool isPending = booking['status'].toString().toLowerCase() == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(booking['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
                _buildStatusBadge(booking['status']),
              ],
            ),
            const Divider(height: 20),
            _infoRow(Icons.calendar_today_outlined, "Scheduled:", booking['scheduledate']),
            _infoRow(Icons.access_time, "Time Window:", "${booking['from_time']} - ${booking['to_time']}"),
            _infoRow(Icons.history, "Booked on:", booking['Bookingdate']),
            const SizedBox(height: 16),

            if (isPending)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => updateRequestStatus(booking['id'].toString(), 'reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text("Reject"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => updateRequestStatus(booking['id'].toString(), 'accept'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text("Accept", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(width: 5),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.blue;
    if (status.toLowerCase() == 'accepted') color = Colors.green;
    if (status.toLowerCase() == 'rejected') color = Colors.red;
    if (status.toLowerCase() == 'pending') color = Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}// import 'dart:convert';
//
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
//       home: DoctorViewBooking(title: 'View Users'),
//     );
//   }
// }
//
// class DoctorViewBooking extends StatefulWidget {
//   const DoctorViewBooking({super.key, required this.title});
//   final String title;
//
//   @override
//   State<DoctorViewBooking> createState() => _DoctorViewBookingState();
// }
//
// class _DoctorViewBookingState extends State<DoctorViewBooking> {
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
//       String apiUrl = '$urls/doctorviewbooking/';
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
//
//
//                       user['status']=='pending'? Column(
//                           children: [
//                             ElevatedButton(onPressed: () async {
//                               SharedPreferences sh = await SharedPreferences.getInstance();
//                               String url = sh.getString('url') ?? '';
//                               final urls=Uri.parse('$url/doctoracceptrequest/');
//                               final response=await http.post(urls,body: {
//                                 'id':user['id'].toString(),
//                               });
//                               if(response.statusCode==200){
//                                 String status=jsonDecode(response.body)['status'];
//                                 if(status=='ok'){
//                                   Fluttertoast.showToast(msg: 'accepeted succesfully');
//                                   viewUsers("");
//
//                                 }
//                               }
//                             }, child: Text('accept')),
//                             ElevatedButton(onPressed: () async {
//                               SharedPreferences sh = await SharedPreferences.getInstance();
//                               String url = sh.getString('url') ?? '';
//                               final urls=Uri.parse('$url/doctorrejectrequest/');
//                               final response=await http.post(urls,body: {
//                                 'id':user['id'].toString(),
//                               });
//                               if(response.statusCode==200){
//                                 String status=jsonDecode(response.body)['status'];
//                                 if(status=='ok'){
//                                   Fluttertoast.showToast(msg: 'rejected ');
//                                   viewUsers("");
//
//                                 }
//                               }
//
//                             }, child: Text('reject'))
//                           ],
//                       ):Text(user['status'],style: TextStyle(color: Colors.red),)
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
