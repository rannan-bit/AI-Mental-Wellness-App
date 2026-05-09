import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';
import 'login.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key, required this.title});
  final String title;

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final currentpasswordcontroller = TextEditingController();
  final newpasswordcontroller = TextEditingController();
  final confirmpasswordcontroller = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4DB6AC);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // 1. MODERN HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  decoration: const BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.shield_outlined, size: 50, color: Colors.white),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        "Update Security",
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        "Keep your wellness data private",
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // 2. PASSWORD FORM
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Column(
                    children: [
                      _buildModernField(
                        currentpasswordcontroller,
                        "Current Password",
                        Icons.lock_open_outlined,
                        _obscureCurrent,
                            () => setState(() => _obscureCurrent = !_obscureCurrent),
                      ),
                      const SizedBox(height: 15),
                      _buildModernField(
                        newpasswordcontroller,
                        "New Password",
                        Icons.lock_outline,
                        _obscureNew,
                            () => setState(() => _obscureNew = !_obscureNew),
                      ),
                      const SizedBox(height: 15),
                      _buildModernField(
                        confirmpasswordcontroller,
                        "Confirm New Password",
                        Icons.verified_user_outlined,
                        _obscureConfirm,
                            () => setState(() => _obscureConfirm = !_obscureConfirm),
                      ),

                      const SizedBox(height: 40),

                      // 3. SUBMIT BUTTON
                      _buildSubmitButton(primaryColor),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black12,
              child: const Center(child: CircularProgressIndicator(color: primaryColor)),
            ),
        ],
      ),
    );
  }

  Widget _buildModernField(TextEditingController controller, String label, IconData icon, bool obscure, VoidCallback toggle) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF4DB6AC), size: 20),
          suffixIcon: IconButton(
            icon: Icon(obscure ? Icons.visibility : Icons.visibility_off, color: Colors.grey, size: 20),
            onPressed: toggle,
          ),
          labelText: label,
          labelStyle: const TextStyle(fontSize: 14, color: Colors.black38),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(Color color) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(colors: [color, color.withOpacity(0.8)]),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        onPressed: _validateAndSubmit,
        child: const Text("SAVE PASSWORD", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
      ),
    );
  }

  void _validateAndSubmit() {
    if (currentpasswordcontroller.text.isEmpty ||
        newpasswordcontroller.text.isEmpty ||
        confirmpasswordcontroller.text.isEmpty) {
      Fluttertoast.showToast(msg: "Please fill all fields");
      return;
    }

    if (newpasswordcontroller.text != confirmpasswordcontroller.text) {
      Fluttertoast.showToast(msg: "Passwords do not match");
      return;
    }
    _sendData();
  }

  Future<void> _sendData() async {
    setState(() => _isLoading = true);
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();
    String lid = sh.getString('lid').toString();

    try {
      final uri = Uri.parse('$url/userchangepassword_post/');
      var request = http.MultipartRequest('POST', uri);

      request.fields['currentpassword'] = currentpasswordcontroller.text;
      request.fields['newpassword'] = newpasswordcontroller.text;
      request.fields['uconfirmpassword'] = confirmpasswordcontroller.text;
      request.fields['lid'] = lid;

      var response = await request.send();
      var respStr = await response.stream.bytesToString();
      var data = jsonDecode(respStr);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Success! Please login again.");
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MyLoginPage(title: "Login")),
              (route) => false,
        );
      } else {
        Fluttertoast.showToast(msg: "Invalid current password");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }
}// import 'dart:convert';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'home.dart';
// import 'login.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: ChangePassword(title: "Change Password"),
//     );
//   }
// }
//
// class ChangePassword extends StatefulWidget {
//   const ChangePassword({super.key, required this.title});
//   final String title;
//
//   @override
//   State<ChangePassword> createState() => _ChangePasswordState();
// }
//
// class _ChangePasswordState extends State<ChangePassword> {
//
//   TextEditingController currentpasswordcontroller = TextEditingController();
//   TextEditingController newpasswordcontroller = TextEditingController();
//   TextEditingController confirmpasswordcontroller = TextEditingController();
//
//   bool _obscureCurrent = true;
//   bool _obscureNew = true;
//   bool _obscureConfirm = true;
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.push(context,
//             MaterialPageRoute(builder: (context) => BankingDashboard()));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF4F6FA),
//         appBar: AppBar(
//           backgroundColor: Colors.deepPurple,
//           title: Text(widget.title),
//           centerTitle: true,
//         ),
//         body: SingleChildScrollView(
//           child: Column(
//             children: [
//
//               /// 🔷 HEADER
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(20),
//                 decoration: const BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [Colors.deepPurple, Colors.purpleAccent],
//                   ),
//                   borderRadius: BorderRadius.only(
//                     bottomLeft: Radius.circular(30),
//                     bottomRight: Radius.circular(30),
//                   ),
//                 ),
//                 child: const Column(
//                   children: [
//                     Icon(Icons.lock, size: 60, color: Colors.white),
//                     SizedBox(height: 10),
//                     Text(
//                       "Secure Your Account",
//                       style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 30),
//
//               /// 🔷 FORM CARD
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20),
//                 child: Card(
//                   elevation: 5,
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20)),
//                   child: Padding(
//                     padding: const EdgeInsets.all(20),
//                     child: Column(
//                       children: [
//
//                         buildPasswordField(
//                             currentpasswordcontroller,
//                             "Current Password",
//                             _obscureCurrent,
//                                 () => setState(() =>
//                             _obscureCurrent = !_obscureCurrent)),
//
//                         const SizedBox(height: 15),
//
//                         buildPasswordField(
//                             newpasswordcontroller,
//                             "New Password",
//                             _obscureNew,
//                                 () => setState(
//                                     () => _obscureNew = !_obscureNew)),
//
//                         const SizedBox(height: 15),
//
//                         buildPasswordField(
//                             confirmpasswordcontroller,
//                             "Confirm Password",
//                             _obscureConfirm,
//                                 () => setState(() =>
//                             _obscureConfirm =
//                             !_obscureConfirm)),
//
//                         const SizedBox(height: 25),
//
//                         ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.deepPurple,
//                             minimumSize:
//                             const Size(double.infinity, 50),
//                             shape: RoundedRectangleBorder(
//                                 borderRadius:
//                                 BorderRadius.circular(30)),
//                           ),
//                           onPressed: _validateAndSubmit,
//                           child: const Text(
//                             "Update Password",
//                             style: TextStyle(
//                                 fontSize: 16,
//                                 color: Colors.white),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// 🔷 Password Field Widget
//   Widget buildPasswordField(
//       TextEditingController controller,
//       String label,
//       bool obscure,
//       VoidCallback toggle) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscure,
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(20)),
//         suffixIcon: IconButton(
//           icon: Icon(
//             obscure ? Icons.visibility : Icons.visibility_off,
//           ),
//           onPressed: toggle,
//         ),
//       ),
//     );
//   }
//
//   /// 🔷 Validation Before Sending
//   void _validateAndSubmit() {
//
//     if (currentpasswordcontroller.text.isEmpty ||
//         newpasswordcontroller.text.isEmpty ||
//         confirmpasswordcontroller.text.isEmpty) {
//       Fluttertoast.showToast(msg: "All fields are required");
//       return;
//     }
//
//     if (newpasswordcontroller.text !=
//         confirmpasswordcontroller.text) {
//       Fluttertoast.showToast(
//           msg: "New password and confirm password do not match");
//       return;
//     }
//
//     _sendData();
//   }
//
//   /// 🔷 API CALL
//   Future<void> _sendData() async {
//
//     SharedPreferences sh =
//     await SharedPreferences.getInstance();
//     String url = sh.getString('url').toString();
//     String lid = sh.getString('lid').toString();
//
//     final uri =
//     Uri.parse('$url/userchangepassword_post/');
//     var request = http.MultipartRequest('POST', uri);
//
//     request.fields['currentpassword'] =
//         currentpasswordcontroller.text;
//     request.fields['newpassword'] =
//         newpasswordcontroller.text;
//     request.fields['uconfirmpassword'] =
//         confirmpasswordcontroller.text;
//     request.fields['lid'] = lid;
//
//     var response = await request.send();
//     var respStr =
//     await response.stream.bytesToString();
//     var data = jsonDecode(respStr);
//
//     if (response.statusCode == 200 &&
//         data['status'] == 'ok') {
//       Fluttertoast.showToast(
//           msg: "Password Updated Successfully");
//       Navigator.push(
//           context,
//           MaterialPageRoute(
//               builder: (context) =>
//               const MyLoginPage(title: "")));
//     } else {
//       Fluttertoast.showToast(
//           msg: "Update Failed");
//     }
//   }
// }
// // import 'dart:convert';
// // import 'dart:io';
// // import 'package:fluttertoast/fluttertoast.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:flutter/material.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// //
// // import 'home.dart';
// // import 'login.dart';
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
// //       home: const ChangePassword(title: 'Flutter Demo Home Page'),
// //     );
// //   }
// // }
// //
// // class ChangePassword extends StatefulWidget {
// //   const ChangePassword({super.key, required this.title});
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
// //   State<ChangePassword> createState() => _ChangePasswordState();
// // }
// //
// // class _ChangePasswordState extends State<ChangePassword> {
// //
// //   TextEditingController currentpasswordcontroller = new TextEditingController();
// //   TextEditingController newpasswordcontroller = new TextEditingController();
// //   TextEditingController confirmpasswordcontroller = new TextEditingController();
// //
// //
// //
// //
// //
// //   Future<void> _sendData() async {
// //
// //     String ucurrentpassword = currentpasswordcontroller.text;
// //     String unewpassword = newpasswordcontroller.text;
// //     String uconfirmpassword = confirmpasswordcontroller.text;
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
// //     final uri = Uri.parse('$url/userchangepassword_post/');
// //     var request = http.MultipartRequest('POST', uri);
// //     request.fields['currentpassword'] = ucurrentpassword;
// //     request.fields['newpassword'] = unewpassword;
// //     request.fields['uconfirmpassword'] = uconfirmpassword;
// //     request.fields['lid'] = lid;
// //
// //
// //
// //     try {
// //       var response = await request.send();
// //       var respStr = await response.stream.bytesToString();
// //       var data = jsonDecode(respStr);
// //
// //       if (response.statusCode == 200 && data['status'] == 'ok') {
// //         Fluttertoast.showToast(msg: "Submitted successfully.");
// //         Navigator.push(context, MaterialPageRoute(builder: (context)=>MyLoginPage(title: '',)));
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
// //       Navigator.push(context, MaterialPageRoute(builder: (context)=>BankingDashboard()));
// //       return false;
// //     },
// //       child: Scaffold(
// //         appBar: AppBar(
// //
// //           backgroundColor: Theme.of(context).colorScheme.inversePrimary,
// //           // Here we take the value from the ChangePassword object that was created by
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
// //                 TextFormField(controller: currentpasswordcontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your current password" ),),
// //                 SizedBox(height: 15,),
// //
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: newpasswordcontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your new password" ),),
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: confirmpasswordcontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Confirm your password" ),),
// //                 SizedBox(height: 15,),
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
