import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'Doctorhome.dart';
import 'package:aimental_wellness/Doctor/editschedule.dart';

class ViewSchedule extends StatefulWidget {
  const ViewSchedule({super.key, required this.title});
  final String title;

  @override
  State<ViewSchedule> createState() => _ViewScheduleState();
}

class _ViewScheduleState extends State<ViewSchedule> {
  List<Map<String, dynamic>> schedules = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSchedules();
  }

  Future<void> fetchSchedules() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid').toString();

      var response = await http.post(Uri.parse('$urls/viewschedule/'), body: {'lid': lid});
      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        setState(() {
          schedules = List<Map<String, dynamic>>.from(jsonData['data']);
          isLoading = false;
        });
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error fetching schedules");
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteSchedule(String id) async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url') ?? '';

    try {
      final response = await http.post(
        Uri.parse('$url/deleteschedule/'),
        body: {'id': id},
      );
      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Schedule removed");
        fetchSchedules(); // Refresh list
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4DB6AC); // Wellness Teal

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
          title: const Text("My Availability", style: TextStyle(color: Colors.white)),
          centerTitle: true,
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: primaryColor))
            : schedules.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: schedules.length,
          itemBuilder: (context, index) {
            final item = schedules[index];
            return _buildScheduleCard(item);
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text("No schedules found", style: TextStyle(color: Colors.grey, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Column
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2F1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.event, color: Color(0xFF4DB6AC), size: 20),
                      const SizedBox(height: 4),
                      Text(item['date'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Details Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['place'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text("${item['from_time']} - ${item['to_time']}", style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      // const SizedBox(height: 8),
                      // _statusChip(item['statuss']),
                    ],
                  ),
                ),
                // Action Menu
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.grey),
                  onSelected: (val) {
                    if (val == 'edit') {
                      _navigateToEdit(item['id'].toString());
                    } else if (val == 'delete') {
                      _confirmDelete(item['id'].toString());
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text("Edit")),
                    const PopupMenuItem(value: 'delete', child: Text("Delete", style: TextStyle(color: Colors.red))),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    bool isAvailable = status.toLowerCase() == 'available' || status == 'ok';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAvailable ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: isAvailable ? Colors.green : Colors.orange, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _navigateToEdit(String id) async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    sh.setString('sid', id);
    Navigator.push(context, MaterialPageRoute(builder: (context) => const EditSchedule(title: 'Edit Schedule')));
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Schedule?"),
        content: const Text("Are you sure you want to remove this slot?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(onPressed: () {
            Navigator.pop(context);
            deleteSchedule(id);
          }, child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}// import 'dart:convert';
//
// import 'package:aimental_wellness/Doctor/editschedule.dart';
// import 'package:aimental_wellness/viewschedule.dart';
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
//       home: ViewSchedule(title: 'View Users'),
//     );
//   }
// }
//
// class ViewSchedule extends StatefulWidget {
//   const ViewSchedule({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ViewSchedule> createState() => _ViewScheduleState();
// }
//
// class _ViewScheduleState extends State<ViewSchedule> {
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
//       String apiUrl = '$urls/viewschedule/';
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
//             'date': item['date'].toString(),
//             'from_time': item['from_time'].toString(),
//             'to_time': item['to_time'].toString(),
//             'place': item['place'].toString(),
//             'statuss': item['statuss'].toString(),
//           });
//         }
//         setState(() {
//           users = tempList;
//           filteredUsers = tempList
//               .where((user) =>
//               user['place']
//                   .toString()
//                   .toLowerCase()
//                   .contains(searchValue.toLowerCase()))
//               .toList();
//           nameSuggestions = users.map((e) => e['place'].toString()).toSet().toList();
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
//                   title: Text(user['place'], style: TextStyle(fontWeight: FontWeight.bold)),
//                   subtitle: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text("date: ${user['date']}"),
//                       Text("from_time: ${user['from_time']}"),
//                       Text("to_time: ${user['to_time']}"),
//                       Text("statuss: ${user['statuss']}"),
//
//                       ElevatedButton(onPressed: () async {
//
//                         SharedPreferences sh = await SharedPreferences.getInstance();
//                         String? url = sh.getString('url');
//                         // String? lid = sh.getString('lid').toString();
//
//                         if (url == null) {
//                           Fluttertoast.showToast(msg: "Server URL not found.");
//                           return;
//                         }
//
//                         final uri = Uri.parse('$url/deleteschedule/');
//                         var request = http.MultipartRequest('POST', uri);
//                         request.fields['id'] = user['id'].toString();
//                         // request.fields['lid'] = lid;
//                         try {
//                           var response = await request.send();
//                           var respStr = await response.stream.bytesToString();
//                           var data = jsonDecode(respStr);
//
//                           if (response.statusCode == 200 && data['status'] == 'ok') {
//                             Fluttertoast.showToast(msg: "Deleted successfully.");
//                             Navigator.push(context, MaterialPageRoute(builder: (context)=>DoctorHome()));
//                           } else {
//                             Fluttertoast.showToast(msg: "Submission failed.");
//                           }
//                         } catch (e) {
//                           Fluttertoast.showToast(msg: "Error: $e");
//                         }
//
//
//                       }, child: Text('Delete')),
//                       ElevatedButton(onPressed: () async {
//                         SharedPreferences sh=await SharedPreferences.getInstance();
//                         sh.setString('sid', user['id'].toString());
//                         Navigator.push(context, MaterialPageRoute(builder: (context)=>EditSchedule(title: '',)));
//                       }, child: Text('Edit'))
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ));
//   }
// }
