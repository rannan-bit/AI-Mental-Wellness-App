import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Doctorhome.dart';
import '../login.dart';

class DoctorChangepassword extends StatefulWidget {
  const DoctorChangepassword({super.key, required this.title});
  final String title;

  @override
  State<DoctorChangepassword> createState() => _DoctorChangepasswordState();
}

class _DoctorChangepasswordState extends State<DoctorChangepassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController currentpasswordcontroller = TextEditingController();
  final TextEditingController newpasswordcontroller = TextEditingController();
  final TextEditingController confirmpasswordcontroller = TextEditingController();

  bool _isObscureCurrent = true;
  bool _isObscureNew = true;
  bool _isObscureConfirm = true;
  bool _isLoading = false;

  Future<void> _sendData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url') ?? "";
    String lid = sh.getString('lid').toString();

    try {
      // Changed to a standard POST request for better security/efficiency with text data
      final response = await http.post(
        Uri.parse('$url/doctorDoctorChangepassword_post/'),
        body: {
          'currentpassword': currentpasswordcontroller.text,
          'newpassword': newpasswordcontroller.text,
          'uconfirmpassword': confirmpasswordcontroller.text,
          'lid': lid,
        },
      );

      var data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Password updated successfully.");
        // Redirect to login after password change is a security best practice
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MyLoginPage(title: 'Login')),
              (route) => false,
        );
      } else {
        Fluttertoast.showToast(msg: data['reason'] ?? "Update failed.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Connection Error: $e");
    } finally {
      setState(() => _isLoading = false);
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: primaryColor,
          title: const Text("Security Settings", style: TextStyle(color: Colors.white)),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Update Password",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Ensure your account stays secure by using a strong password.",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),

                _buildPasswordField(
                  controller: currentpasswordcontroller,
                  label: "Current Password",
                  isObscure: _isObscureCurrent,
                  onToggle: () => setState(() => _isObscureCurrent = !_isObscureCurrent),
                ),
                const SizedBox(height: 20),

                _buildPasswordField(
                  controller: newpasswordcontroller,
                  label: "New Password",
                  isObscure: _isObscureNew,
                  onToggle: () => setState(() => _isObscureNew = !_isObscureNew),
                  validator: (value) {
                    if (value == null || value.length < 6) return "Password must be at least 6 characters";
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildPasswordField(
                  controller: confirmpasswordcontroller,
                  label: "Confirm New Password",
                  isObscure: _isObscureConfirm,
                  onToggle: () => setState(() => _isObscureConfirm = !_isObscureConfirm),
                  validator: (value) {
                    if (value != newpasswordcontroller.text) return "Passwords do not match";
                    return null;
                  },
                ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Save Changes", style: TextStyle(fontSize: 18, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool isObscure,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isObscure,
      validator: validator ?? (value) => value!.isEmpty ? "Required field" : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF4DB6AC)),
        suffixIcon: IconButton(
          icon: Icon(isObscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
          onPressed: onToggle,
        ),
      ),
    );
  }
}// import 'dart:convert';
// import 'dart:io';
// import 'package:aimental_wellness/Doctor/Doctorhome.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../home.dart';
// import '../login.dart';
//
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(
//         // This is the theme of your application.
//         //
//         // TRY THIS: Try running your application with "flutter run". You'll see
//         // the application has a purple toolbar. Then, without quitting the app,
//         // try changing the seedColor in the colorScheme below to Colors.green
//         // and then invoke "hot reload" (save your changes or press the "hot
//         // reload" button in a Flutter-supported IDE, or press "r" if you used
//         // the command line to start the app).
//         //
//         // Notice that the counter didn't reset back to zero; the application
//         // state is not lost during the reload. To reset the state, use hot
//         // restart instead.
//         //
//         // This works for code too, not just values: Most code changes can be
//         // tested with just a hot reload.
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//         useMaterial3: true,
//       ),
//       home: const DoctorChangepassword(title: 'Flutter Demo Home Page'),
//     );
//   }
// }
//
// class DoctorChangepassword extends StatefulWidget {
//   const DoctorChangepassword({super.key, required this.title});
//
//   // This widget is the home page of your application. It is stateful, meaning
//   // that it has a State object (defined below) that contains fields that affect
//   // how it looks.
//
//   // This class is the configuration for the state. It holds the values (in this
//   // case the title) provided by the parent (in this case the App widget) and
//   // used by the build method of the State. Fields in a Widget subclass are
//   // always marked "final".
//
//   final String title;
//
//   @override
//   State<DoctorChangepassword> createState() => _DoctorChangepasswordState();
// }
//
// class _DoctorChangepasswordState extends State<DoctorChangepassword> {
//
//   TextEditingController currentpasswordcontroller = new TextEditingController();
//   TextEditingController newpasswordcontroller = new TextEditingController();
//   TextEditingController confirmpasswordcontroller = new TextEditingController();
//
//
//
//
//
//   Future<void> _sendData() async {
//
//     String ucurrentpassword = currentpasswordcontroller.text;
//     String unewpassword = newpasswordcontroller.text;
//     String uconfirmpassword = confirmpasswordcontroller.text;
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//     String? lid = sh.getString('lid').toString();
//
//     if (url == null) {
//       Fluttertoast.showToast(msg: "Server URL not found.");
//       return;
//     }
//
//     final uri = Uri.parse('$url/doctorDoctorChangepassword_post/');
//     var request = http.MultipartRequest('POST', uri);
//     request.fields['currentpassword'] = ucurrentpassword;
//     request.fields['newpassword'] = unewpassword;
//     request.fields['uconfirmpassword'] = uconfirmpassword;
//     request.fields['lid'] = lid;
//
//
//
//     try {
//       var response = await request.send();
//       var respStr = await response.stream.bytesToString();
//       var data = jsonDecode(respStr);
//
//       if (response.statusCode == 200 && data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: "Submitted successfully.");
//         Navigator.push(context, MaterialPageRoute(builder: (context)=>MyLoginPage(title: '',)));
//       } else {
//         Fluttertoast.showToast(msg: "Submission failed.");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     return WillPopScope( onWillPop: ()async{
//       Navigator.push(context, MaterialPageRoute(builder: (context)=>DoctorHome()));
//       return false;
//     },
//       child: Scaffold(
//         appBar: AppBar(
//
//           backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//           // Here we take the value from the DoctorChangepassword object that was created by
//           // the App.build method, and use it to set our appbar title.
//           title: Text(widget.title),
//         ),
//         body: Center(
//           // Center is a layout widget. It takes a single child and positions it
//           // in the middle of the parent.
//           child: SingleChildScrollView(
//             child: Column(
//
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: <Widget>[
//
//                 TextFormField(controller: currentpasswordcontroller,
//                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
//                       labelText:"Enter your current password" ),),
//                 SizedBox(height: 15,),
//
//                 SizedBox(height: 15,),
//                 TextFormField(controller: newpasswordcontroller,
//                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
//                       labelText:"Enter your new password" ),),
//                 SizedBox(height: 15,),
//                 TextFormField(controller: confirmpasswordcontroller,
//                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
//                       labelText:"Confirm your password" ),),
//                 SizedBox(height: 15,),
//                 ElevatedButton(onPressed: (){
//                   _sendData();
//                 }, child: Text('Submit'))
//
//               ],
//             ),
//           ),
//         ),
//         // This trailing comma makes auto-formatting nicer for build methods.
//       ),
//     );
//   }
// }
