import 'package:aimental_wellness/usereditprofile.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ViewProfilePage extends StatefulWidget {
  const ViewProfilePage({super.key, required this.title});
  final String title;

  @override
  State<ViewProfilePage> createState() => _ViewProfilePageState();
}

class _ViewProfilePageState extends State<ViewProfilePage> {
  // Data Variables
  String name_ = "", gender_ = "", email_ = "", dob_ = "", phone_ = "";
  String place_ = "", pin_ = "", state_ = "", country_ = "", city_ = "";
  String bloodgroup_ = "", photo_ = "";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  // --- API LOGIC ---
  void _fetchProfileData() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();
    String lid = sh.getString('lid').toString();
    String img = sh.getString('img_url').toString();

    final urls = Uri.parse('$url/userviewprofile/');

    try {
      final response = await http.post(urls, body: {'lid': lid});

      if (response.statusCode == 200) {
        var jsonData = jsonDecode(response.body);

        if (jsonData['status'] == 'ok') {
          setState(() {
            name_ = jsonData['name'] ?? "User";
            dob_ = jsonData['dob'] ?? "";
            gender_ = jsonData['gender'] ?? "";
            email_ = jsonData['email'] ?? "";
            phone_ = jsonData['phone'] ?? "";
            place_ = jsonData['place'] ?? "";
            state_ = jsonData['state'] ?? "";
            pin_ = jsonData['pin'] ?? "";
            country_ = jsonData['country'] ?? "";
            city_ = jsonData['city'] ?? "";
            bloodgroup_ = jsonData['bloodgroup'] ?? "";
            photo_ = img + (jsonData['photo'] ?? "");
            isLoading = false;
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Connection Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF4DB6AC);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F7),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryTeal))
          : CustomScrollView(
        slivers: [
          // 1. MODERN COLLAPSING HEADER
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: primaryTeal,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF4DB6AC), Color(0xFF00796B)],
                      ),
                    ),
                  ),
                  Positioned(top: -50, left: -50, child: _circle(200, Colors.white10)),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      _buildProfileImage(),
                      const SizedBox(height: 12),
                      Text(
                        name_.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 1.2),
                      ),
                      Text(email_, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2. BENTO-STYLE INFO GRID
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Personal Vitality",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(child: _infoCard("Blood Group", bloodgroup_, Icons.bloodtype, Colors.redAccent)),
                      const SizedBox(width: 12),
                      Expanded(child: _infoCard("Gender", gender_, Icons.face, Colors.blueAccent)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _locationBento(),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(child: _infoCard("Born", dob_, Icons.cake, Colors.orangeAccent)),
                      const SizedBox(width: 12),
                      Expanded(child: _infoCard("Phone", phone_, Icons.phone_android, Colors.green)),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // 3. EDIT BUTTON
                  ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const Editprofile(title: "Edit Profile"))),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primaryTeal,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(color: primaryTeal, width: 2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text("MODIFY PROFILE", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- UI WIDGETS ---

  Widget _circle(double size, Color color) {
    return Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));
  }

  Widget _buildProfileImage() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: CircleAvatar(
        radius: 55,
        backgroundColor: Colors.grey[200],
        backgroundImage: photo_.isNotEmpty ? NetworkImage(photo_) : null,
        child: photo_.isEmpty ? const Icon(Icons.person, size: 50, color: Colors.grey) : null,
      ),
    );
  }

  Widget _infoCard(String label, String value, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: Colors.black38, fontSize: 12, fontWeight: FontWeight.w600)),
          Text(value.isNotEmpty ? value : "—", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _locationBento() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2F1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.location_on, color: Color(0xFF4DB6AC))),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Home Address", style: TextStyle(color: Colors.black45, fontSize: 12)),
                Text("$place_, $city_, $state_", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text("$country_ - $pin_", style: const TextStyle(color: Colors.black54, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}// import 'package:aimental_wellness/usereditprofile.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// void main() {
//   runApp(const ViewProfile());
// }
//
// class ViewProfile extends StatelessWidget {
//   const ViewProfile({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: ViewProfilePage(title: 'My Profile'),
//     );
//   }
// }
//
// class ViewProfilePage extends StatefulWidget {
//   const ViewProfilePage({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ViewProfilePage> createState() => _ViewProfilePageState();
// }
//
// class _ViewProfilePageState extends State<ViewProfilePage> {
//
//   String name_ = "";
//   String gender_ = "";
//   String email_ = "";
//   String dob_ = "";
//   String phone_ = "";
//   String place_ = "";
//   String pin_ = "";
//   String state_ = "";
//   String country_ = "";
//   String city_ = "";
//   String bloodgroup_ = "";
//   String photo_ = "";
//
//   @override
//   void initState() {
//     super.initState();
//     _send_data();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F6FA),
//       appBar: AppBar(
//         backgroundColor: Colors.deepPurple,
//         title: Text(widget.title),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//
//             /// 🔷 PROFILE HEADER
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(20),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Colors.deepPurple, Colors.purpleAccent],
//                 ),
//                 borderRadius: BorderRadius.only(
//                   bottomLeft: Radius.circular(30),
//                   bottomRight: Radius.circular(30),
//                 ),
//               ),
//               child: Column(
//                 children: [
//                   CircleAvatar(
//                     radius: 60,
//                     backgroundColor: Colors.white,
//                     backgroundImage:
//                     photo_.isNotEmpty ? NetworkImage(photo_) : null,
//                     child: photo_.isEmpty
//                         ? const Icon(Icons.person,
//                         size: 60, color: Colors.grey)
//                         : null,
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     name_,
//                     style: const TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   Text(
//                     email_,
//                     style: const TextStyle(
//                       color: Colors.white70,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             /// 🔷 PROFILE DETAILS CARD
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 15),
//               child: Card(
//                 elevation: 5,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(20)),
//                 child: Padding(
//                   padding: const EdgeInsets.all(15),
//                   child: Column(
//                     children: [
//                       profileTile(Icons.cake, "Date of Birth", dob_),
//                       profileTile(Icons.person, "Gender", gender_),
//                       profileTile(Icons.phone, "Phone", phone_),
//                       profileTile(Icons.location_on, "Place", place_),
//                       profileTile(Icons.location_city, "City", city_),
//                       profileTile(Icons.map, "State", state_),
//                       profileTile(Icons.flag, "Country", country_),
//                       profileTile(Icons.pin_drop, "PIN Code", pin_),
//                       profileTile(Icons.bloodtype, "Blood Group", bloodgroup_),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 25),
//
//             /// 🔷 EDIT BUTTON
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 40),
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.deepPurple,
//                   minimumSize: const Size(double.infinity, 50),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                 ),
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) =>
//                           Editprofile(title: "Edit Profile"),
//                     ),
//                   );
//                 },
//                 child: const Text(
//                   "Edit Profile",
//                   style: TextStyle(fontSize: 16, color: Colors.white),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 30),
//           ],
//         ),
//       ),
//     );
//   }
//
//   /// 🔷 Profile Tile Widget
//   Widget profileTile(IconData icon, String title, String value) {
//     return ListTile(
//       leading: Icon(icon, color: Colors.deepPurple),
//       title: Text(title,
//           style: const TextStyle(fontWeight: FontWeight.w600)),
//       subtitle: Text(value.isNotEmpty ? value : "Not Available"),
//     );
//   }
//
//   /// 🔷 API CALL
//   void _send_data() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String url = sh.getString('url').toString();
//     String lid = sh.getString('lid').toString();
//     String img = sh.getString('img_url').toString();
//
//     final urls = Uri.parse('$url/userviewprofile/');
//
//     try {
//       final response = await http.post(urls, body: {'lid': lid});
//
//       if (response.statusCode == 200) {
//         var jsonData = jsonDecode(response.body);
//
//         if (jsonData['status'] == 'ok') {
//           setState(() {
//             name_ = jsonData['name'];
//             dob_ = jsonData['dob'];
//             gender_ = jsonData['gender'];
//             email_ = jsonData['email'];
//             phone_ = jsonData['phone'];
//             place_ = jsonData['place'];
//             state_ = jsonData['state'];
//             pin_ = jsonData['pin'];
//             country_ = jsonData['country'];
//             city_ = jsonData['city'];
//             bloodgroup_ = jsonData['bloodgroup'];
//             photo_ = img + jsonData['photo'];
//           });
//         } else {
//           Fluttertoast.showToast(msg: 'Profile Not Found');
//         }
//       } else {
//         Fluttertoast.showToast(msg: 'Network Error');
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: e.toString());
//     }
//   }
// }
// // import 'package:aimental_wellness/usereditprofile.dart';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;
// // import 'dart:convert';
// // import 'package:fluttertoast/fluttertoast.dart';
// //
// // import 'package:shared_preferences/shared_preferences.dart';
// //
// //
// // void main() {
// //   runApp(const ViewProfile());
// // }
// //
// // class ViewProfile extends StatelessWidget {
// //   const ViewProfile({super.key});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       title: 'View Profile',
// //       theme: ThemeData(
// //
// //         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
// //         useMaterial3: true,
// //       ),
// //       home: const ViewProfilePage(title: 'View Profile'),
// //     );
// //   }
// // }
// //
// // class ViewProfilePage extends StatefulWidget {
// //   const ViewProfilePage({super.key, required this.title});
// //
// //   final String title;
// //
// //   @override
// //   State<ViewProfilePage> createState() => _ViewProfilePageState();
// // }
// //
// // class _ViewProfilePageState extends State<ViewProfilePage> {
// //
// //   _ViewProfilePageState()
// //   {
// //     _send_data();
// //   }
// //   @override
// //   Widget build(BuildContext context) {
// //
// //
// //
// //     return WillPopScope(
// //       onWillPop: () async{ return true; },
// //       child: Scaffold(
// //         appBar: AppBar(
// //           leading: BackButton( ),
// //           backgroundColor: Theme.of(context).colorScheme.primary,
// //           title: Text(widget.title),
// //         ),
// //         body: SingleChildScrollView(
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: <Widget>[
// //
// //
// //               CircleAvatar(backgroundImage: NetworkImage(photo_),radius: 50,),
// //               Column(
// //                 children: [
// //                   // Image(image: NetworkImage(photo_),height: 200,width: 200,),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(name_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(dob_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(gender_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(email_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(phone_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(place_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(state_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(pin_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(country_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(city_),
// //                   ),
// //                   Padding(
// //                     padding: EdgeInsets.all(5),
// //                     child: Text(bloodgroup_),
// //                   ),
// //
// //
// //                 ],
// //               ),
// //               ElevatedButton(
// //                 onPressed: () {
// //                   Navigator.push(context, MaterialPageRoute(
// //                     builder: (context) => Editprofile(title: "Edit Profile"),));
// //                 },
// //                 child: Text("Edit Profile"),
// //               ),
// //
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //
// //   String name_="";
// //   String gender_="";
// //   String email_="";
// //   String dob_="";
// //   String phone_="";
// //   String place_="";
// //   String pin_="";
// //   String state_="";
// //   String country_="";
// //   String city_="";
// //   String bloodgroup_="";
// //   String photo_="";
// //
// //   void _send_data() async{
// //
// //
// //
// //     SharedPreferences sh = await SharedPreferences.getInstance();
// //     String url = sh.getString('url').toString();
// //     String lid = sh.getString('lid').toString();
// //     String img = sh.getString('img_url').toString();
// //
// //     final urls = Uri.parse('$url/userviewprofile/');
// //     try {
// //       final response = await http.post(urls, body: {
// //         'lid':lid
// //
// //
// //
// //       });
// //       if (response.statusCode == 200) {
// //         String status = jsonDecode(response.body)['status'];
// //         if (status=='ok') {
// //           String name=jsonDecode(response.body)['name'];
// //           String dob=jsonDecode(response.body)['dob'];
// //           String gender=jsonDecode(response.body)['gender'];
// //           String email=jsonDecode(response.body)['email'];
// //           String phone=jsonDecode(response.body)['phone'];
// //           String place=jsonDecode(response.body)['place'];
// //           String pin=jsonDecode(response.body)['pin'];
// //           String state=jsonDecode(response.body)['state'];
// //           String country=jsonDecode(response.body)['country'];
// //           String city=jsonDecode(response.body)['city'];
// //           String bloodgroup=jsonDecode(response.body)['bloodgroup'];
// //           String photo=img+jsonDecode(response.body)['photo'];
// //
// //           setState(() {
// //
// //             name_= name;
// //             dob_= dob;
// //             gender_= gender;
// //             email_= email;
// //             phone_= phone;
// //             place_= place;
// //             state_= state;
// //             pin_= pin;
// //             country_= country;
// //             city_= city;
// //             bloodgroup_= bloodgroup;
// //             photo_= photo;
// //           });
// //
// //
// //
// //
// //
// //         }else {
// //           Fluttertoast.showToast(msg: 'Not Found');
// //         }
// //       }
// //       else {
// //         Fluttertoast.showToast(msg: 'Network Error');
// //       }
// //     }
// //     catch (e){
// //       Fluttertoast.showToast(msg: e.toString());
// //     }
// //   }
// // }
