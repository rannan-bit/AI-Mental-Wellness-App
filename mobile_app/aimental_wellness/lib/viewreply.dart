import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'home.dart';
import 'sentcomplaints.dart';

class ViewComplaints extends StatefulWidget {
  const ViewComplaints({super.key, required this.title});
  final String title;

  @override
  State<ViewComplaints> createState() => _ViewComplaintsState();
}

class _ViewComplaintsState extends State<ViewComplaints> {
  List<Map<String, dynamic>> complaints = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchComplaints();
  }

  Future<void> _fetchComplaints() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String url = sh.getString('url') ?? '';
      String lid = sh.getString('lid').toString();

      var response = await http.post(Uri.parse('$url/userviewcomplaint/'), body: {'lid': lid});
      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        List<Map<String, dynamic>> tempList = [];
        for (var item in jsonData['data']) {
          tempList.add({
            'id': item['id'],
            'date': item['date'],
            'complaint': item['complaint'],
            'reply': item['reply'],
            'status': item['status'],
          });
        }
        setState(() {
          complaints = tempList;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF4DB6AC);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const WellnessHomeScreen()));
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FB),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: primaryTeal,
          title: const Text("Support History", style: TextStyle(fontWeight: FontWeight.w600)),
          centerTitle: true,
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: primaryTeal))
            : complaints.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: complaints.length,
          itemBuilder: (context, index) => _buildComplaintTicket(complaints[index], primaryTeal),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: primaryTeal,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SentComplaints(title: 'New Complaint'))),
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text("New Complaint", style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildComplaintTicket(Map<String, dynamic> data, Color themeColor) {
    bool isReplied = data['status'].toString().toLowerCase() != "pending";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Top Bar with Status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              color: isReplied ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(data['date'], style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  Text(
                    data['status'].toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isReplied ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
            // Complaint and Reply Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("MY MESSAGE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 5),
                  Text(data['complaint'], style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  if (isReplied) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(),
                    ),
                    const Text("ADMIN RESPONSE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 5),
                    Text(
                      data['reply'],
                      style: const TextStyle(fontSize: 14, color: Colors.black, fontStyle: FontStyle.italic),
                    ),
                  ]
                ],
              ),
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
          Icon(Icons.mark_email_read_outlined, size: 70, color: Colors.grey[300]),
          const SizedBox(height: 15),
          const Text("No complaints found.", style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}


// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// import 'home.dart';
// import 'sentcomplaints.dart';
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
//       home: ViewComplaints(title: 'View Users'),
//     );
//   }
// }
//
// class ViewComplaints extends StatefulWidget {
//   const ViewComplaints({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ViewComplaints> createState() => _ViewComplaintsState();
// }
//
// class _ViewComplaintsState extends State<ViewComplaints> {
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
//       String lid = sh.getString('lid').toString();
//       String img = sh.getString('img_url') ?? '';
//       String apiUrl = '$urls/userviewcomplaint/';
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
//             'id': item['id'],
//             'date': item['date'],
//             'complaint': item['complaint'],
//             'reply': item['reply'],
//             'status': item['status'],
//           });
//         }
//         setState(() {
//           users = tempList;
//           filteredUsers = tempList
//               .where((user) =>
//               user['status']
//                   .toString()
//                   .toLowerCase()
//                   .contains(searchValue.toLowerCase()))
//               .toList();
//           nameSuggestions = users.map((e) => e['status'].toString()).toSet().toList();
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
//             MaterialPageRoute(builder: (context) => const BankingDashboard()),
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
//                       Text("Date: ${user['date']}"),
//                       Text("Complaint: ${user['complaint']}"),
//                       Text("Reply: ${user['reply']}"),
//                       Text("Status: ${user['status']}"),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//           floatingActionButton: FloatingActionButton(onPressed: (){
//             Navigator.push(context, MaterialPageRoute(builder: (context)=>SentComplaints(title: '',)));
//           },child: Icon(Icons.add),),
//         ));
//   }
// }
