import 'dart:convert';
import 'package:aimental_wellness/signup.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'Doctor/Doctorhome.dart';
import 'Doctor/doctorsignup.dart';
import 'home.dart';
import 'main.dart';


void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ForgettPassword(title: 'Login'),
  ));
}

class ForgettPassword extends StatefulWidget {
  const ForgettPassword({super.key, required this.title});
  final String title;

  @override
  State<ForgettPassword> createState() => _ForgettPasswordState();
}

class _ForgettPasswordState extends State<ForgettPassword> {
  final TextEditingController _emailtextController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MyHomePage(title: '',)),
          );
          return false; // Prevent default pop
        },
        child:Scaffold(
          backgroundColor: const Color(0xFFEFF3FF), // Light blue background
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Top Shape and Logo
                Stack(
                  children: [
                    Container(
                      height: 180,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0047AB),
                        borderRadius:
                        BorderRadius.only(bottomLeft: Radius.circular(80)),
                      ),
                    ),
                    const Positioned(
                      top: 100,
                      left: 20,
                      child: Text(
                        'Smart Billing',
                        style: TextStyle(
                            fontSize: 32,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Email id",
                          style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _emailtextController,
                        decoration: InputDecoration(
                          hintText: "Enter your email",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _send_data,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.orange,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Submit",
                              style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),



                      // Divider


                      // Facebook Button
                      // SizedBox(
                      //   width: double.infinity,
                      //   child: ElevatedButton.icon(
                      //     onPressed: () {},
                      //     icon: const Icon(Icons.facebook, color: Colors.white),
                      //     label: const Text("Log in with Facebook"),
                      //     style: ElevatedButton.styleFrom(
                      //         backgroundColor: const Color(0xFF1877F2),
                      //         padding: const EdgeInsets.symmetric(vertical: 14),
                      //         shape: RoundedRectangleBorder(
                      //             borderRadius: BorderRadius.circular(8))),
                      //   ),
                      // ),

                      // Register Prompt

                    ],
                  ),
                )
              ],
            ),
          ),
        ));
  }

  void _send_data() async {
    String uname = _emailtextController.text;

    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();

    final urls = Uri.parse('$url/app_ForgotPassword_post/');
    try {
      final response = await http.post(urls, body: {
        'email': uname,
      });
      if (response.statusCode == 200) {
        String status = jsonDecode(response.body)['status'].toString();
        String type = jsonDecode(response.body)['type'].toString();
        if (status == 'ok') {
          String lid = jsonDecode(response.body)['lid'].toString();
          sh.setString("lid", lid);
          if (type == 'user'){
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => WellnessHomeScreen()),
            );
          }
          else if(type=='doctor'){
            Navigator.push(context, MaterialPageRoute(builder: (context)=>DoctorHome()));
          }


        } else {
          Fluttertoast.showToast(msg: 'Not Found');
        }
      } else {
        Fluttertoast.showToast(msg: 'Network Error');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }
}
