import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Doctorhome.dart';
import 'package:aimental_wellness/Doctor/doctoreditprofile.dart';

class Doctorviewprofile extends StatefulWidget {
  const Doctorviewprofile({super.key, required this.title});
  final String title;

  @override
  State<Doctorviewprofile> createState() => _DoctorviewprofileState();
}

class _DoctorviewprofileState extends State<Doctorviewprofile> {
  bool isLoading = true;
  Map<String, String> doctorData = {};

  @override
  void initState() {
    super.initState();
    _fetchProfileData(); // Best practice: call in initState, not constructor
  }

  Future<void> _fetchProfileData() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url') ?? "";
    String lid = sh.getString('lid') ?? "";
    String imgBaseUrl = sh.getString('img_url') ?? "";

    try {
      final response = await http.post(
        Uri.parse('$url/doctorviewprofile/'),
        body: {'lid': lid},
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          setState(() {
            doctorData = {
              'name': data['name'],
              'dob': data['dob'],
              'gender': data['gender'],
              'email': data['email'],
              'phone': data['phone'],
              'pin': data['pin'],
              'photo': imgBaseUrl + data['photo'],
              'qualification': data['qualification'],
              'post': data['post'],
            };
            isLoading = false;
          });
        } else {
          Fluttertoast.showToast(msg: 'Profile not found');
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Custom "Wellness" Colors
    const primaryColor = Color(0xFF4DB6AC); // Soft Teal
    const accentColor = Color(0xFF00796B);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DoctorHome()));
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50], // Light background
        appBar: AppBar(
          elevation: 0,
          backgroundColor: primaryColor,
          title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          centerTitle: true,
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: primaryColor))
            : SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(primaryColor),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  children: [
                    _infoTile(Icons.email, "Email", doctorData['email']!),
                    _infoTile(Icons.phone, "Phone", doctorData['phone']!),
                    _infoTile(Icons.school, "Qualification", doctorData['qualification']!),
                    _infoTile(Icons.work, "Specialization", doctorData['post']!),
                    _infoTile(Icons.cake, "Date of Birth", doctorData['dob']!),
                    _infoTile(Icons.person_outline, "Gender", doctorData['gender']!),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const Editprofile(title: "Edit Profile")));
                        },
                        icon: const Icon(Icons.edit, color: Colors.white),
                        label: const Text("Edit Profile", style: TextStyle(fontSize: 16, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
      ),
    );
  }

  Widget _buildHeader(Color color) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 120,
          margin: const EdgeInsets.only(bottom: 60),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
          ),
        ),
        Positioned(
          top: 30,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: CircleAvatar(
              radius: 65,
              backgroundColor: Colors.grey[200],
              backgroundImage: NetworkImage(doctorData['photo']!),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          child: Text(
            doctorData['name']!,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
        )
      ],
    );
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, spreadRadius: 2)],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4DB6AC)),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }
}// import 'package:aimental_wellness/Doctor/doctoreditprofile.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:fluttertoast/fluttertoast.dart';
//
// import 'package:shared_preferences/shared_preferences.dart';
//
// import 'Doctorhome.dart';
//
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
//     return MaterialApp(
//       title: 'View Profile',
//       theme: ThemeData(
//
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//         useMaterial3: true,
//       ),
//       home: const Doctorviewprofile(title: 'View Profile'),
//     );
//   }
// }
//
// class Doctorviewprofile extends StatefulWidget {
//   const Doctorviewprofile({super.key, required this.title});
//
//   final String title;
//
//   @override
//   State<Doctorviewprofile> createState() => _DoctorviewprofileState();
// }
//
// class _DoctorviewprofileState extends State<Doctorviewprofile> {
//
//   _DoctorviewprofileState()
//   {
//     _send_data();
//   }
//   @override
//   Widget build(BuildContext context) {
//
//
//
//     return WillPopScope(
//       onWillPop: () async{
//         Navigator.push(context, MaterialPageRoute(builder: (context)=>DoctorHome()));
//         return false; },
//       child: Scaffold(
//         appBar: AppBar(
//           leading: BackButton( ),
//           backgroundColor: Theme.of(context).colorScheme.primary,
//           title: Text(widget.title),
//         ),
//         body: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: <Widget>[
//
//
//               CircleAvatar(backgroundImage: NetworkImage(photo_),radius: 50,),
//               Column(
//                 children: [
//                   // Image(image: NetworkImage(photo_),height: 200,width: 200,),
//                   Padding(
//                     padding: EdgeInsets.all(5),
//                     child: Text(name_),
//                   ),
//                   Padding(
//                     padding: EdgeInsets.all(5),
//                     child: Text(dob_),
//                   ),
//                   Padding(
//                     padding: EdgeInsets.all(5),
//                     child: Text(gender_),
//                   ),
//                   Padding(
//                     padding: EdgeInsets.all(5),
//                     child: Text(email_),
//                   ),
//                   Padding(
//                     padding: EdgeInsets.all(5),
//                     child: Text(phone_),
//                   ),
//                   Padding(
//                     padding: EdgeInsets.all(5),
//                     child: Text(pin_),
//                   ),
//                   // Padding(
//                   //   padding: EdgeInsets.all(5),
//                   //   child: Text(photo_),
//                   // ),
//                   Padding(
//                     padding: EdgeInsets.all(5),
//                     child: Text(qualification_),
//                   ),
//                   Padding(
//                     padding: EdgeInsets.all(5),
//                     child: Text(post_),
//                   ),
//
//
//                 ],
//               ),
//               ElevatedButton(
//                 onPressed: () {
//                   Navigator.push(context, MaterialPageRoute(
//                     builder: (context) => Editprofile(title: "Edit Profile"),));
//                 },
//                 child: Text("Edit Profile"),
//               ),
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//
//   String name_="";
//   String gender_="";
//   String email_="";
//   String dob_="";
//   String phone_="";
//   String pin_="";
//   String photo_="";
//   String qualification_="";
//   String post_="";
//
//   void _send_data() async{
//
//
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String url = sh.getString('url').toString();
//     String lid = sh.getString('lid').toString();
//     String img = sh.getString('img_url').toString();
//
//     final urls = Uri.parse('$url/doctorviewprofile/');
//     try {
//       final response = await http.post(urls, body: {
//         'lid':lid
//
//
//
//       });
//       if (response.statusCode == 200) {
//         String status = jsonDecode(response.body)['status'];
//         if (status=='ok') {
//           String name=jsonDecode(response.body)['name'];
//           String dob=jsonDecode(response.body)['dob'];
//           String gender=jsonDecode(response.body)['gender'];
//           String email=jsonDecode(response.body)['email'];
//           String phone=jsonDecode(response.body)['phone'];
//           String pin=jsonDecode(response.body)['pin'];
//           String photo=img+jsonDecode(response.body)['photo'];
//           String qualification=jsonDecode(response.body)['qualification'];
//           String post=jsonDecode(response.body)['post'];
//
//
//           setState(() {
//
//             name_= name;
//             dob_= dob;
//             gender_= gender;
//             email_= email;
//             phone_= phone;
//             pin_= pin;
//             photo_= photo;
//             qualification_= qualification;
//             post_= post;
//           });
//
//
//
//
//
//         }else {
//           Fluttertoast.showToast(msg: 'Not Found');
//         }
//       }
//       else {
//         Fluttertoast.showToast(msg: 'Network Error');
//       }
//     }
//     catch (e){
//       Fluttertoast.showToast(msg: e.toString());
//     }
//   }
// }
