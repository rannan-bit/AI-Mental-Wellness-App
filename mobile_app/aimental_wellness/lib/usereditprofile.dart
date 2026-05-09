import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'userviewprofile.dart';

class Editprofile extends StatefulWidget {
  const Editprofile({super.key, required this.title});
  final String title;

  @override
  State<Editprofile> createState() => _EditprofileState();
}

class _EditprofileState extends State<Editprofile> {
  // Controllers
  final namecontroller = TextEditingController();
  final emailcontroller = TextEditingController();
  final dobcontroller = TextEditingController();
  final phonecontroller = TextEditingController();
  final placecontroller = TextEditingController();
  final pincontroller = TextEditingController();
  final statecontroller = TextEditingController();
  final countrycontroller = TextEditingController();
  final citycontroller = TextEditingController();
  final bloodgroupcontroller = TextEditingController();

  String gender_ = '';
  String photo_ = '';
  File? _selectedImage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchCurrentData();
  }

  // --- UI Components ---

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
                _buildHeader(primaryColor),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    children: [
                      _buildSectionTitle("Identity Details"),
                      _buildModernField(namecontroller, "Full Name", Icons.person_outline),
                      _buildGenderDropdown(primaryColor),
                      _buildDateField(context),

                      const SizedBox(height: 20),
                      _buildSectionTitle("Connectivity"),
                      _buildModernField(emailcontroller, "Email Address", Icons.alternate_email, keyboard: TextInputType.emailAddress),
                      _buildModernField(phonecontroller, "Mobile Number", Icons.phone_iphone, keyboard: TextInputType.phone),
                      _buildModernField(bloodgroupcontroller, "Blood Group", Icons.water_drop_outlined),

                      const SizedBox(height: 20),
                      _buildSectionTitle("Living Address"),
                      _buildModernField(placecontroller, "Place/Locality", Icons.storefront),
                      _buildModernField(citycontroller, "City", Icons.location_city),
                      Row(
                        children: [
                          Expanded(child: _buildModernField(statecontroller, "State", Icons.map_outlined)),
                          const SizedBox(width: 10),
                          Expanded(child: _buildModernField(pincontroller, "PIN", Icons.pin_drop_outlined, keyboard: TextInputType.number)),
                        ],
                      ),
                      _buildModernField(countrycontroller, "Country", Icons.public),

                      const SizedBox(height: 30),
                      _buildUpdateButton(primaryColor),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isSaving)
            Container(color: Colors.black26, child: const Center(child: CircularProgressIndicator(color: primaryColor))),
        ],
      ),
    );
  }

  Widget _buildHeader(Color color) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  backgroundImage: _selectedImage != null
                      ? FileImage(_selectedImage!)
                      : (photo_.isNotEmpty ? NetworkImage(photo_) : null) as ImageProvider?,
                  child: (photo_.isEmpty && _selectedImage == null)
                      ? const Icon(Icons.person, size: 50, color: Colors.white)
                      : null,
                ),
              ),
              GestureDetector(
                onTap: _pickImage,
                child: const CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.edit, size: 18, color: Color(0xFF4DB6AC)),
                ),
              )
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black45, letterSpacing: 1.1)),
      ),
    );
  }

  Widget _buildModernField(TextEditingController controller, String label, IconData icon, {TextInputType keyboard = TextInputType.text}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF4DB6AC), size: 20),
          labelText: label,
          labelStyle: const TextStyle(fontSize: 14, color: Colors.black38),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown(Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: DropdownButtonFormField<String>(
        value: gender_.isNotEmpty ? gender_ : null,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.wc, color: Color(0xFF4DB6AC), size: 20),
          border: InputBorder.none,
          labelText: "Gender",
          labelStyle: TextStyle(fontSize: 14, color: Colors.black38),
        ),
        items: ["Male", "Female", "Other"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
        onChanged: (val) => setState(() => gender_ = val!),
      ),
    );
  }

  Widget _buildDateField(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        DateTime? d = await showDatePicker(context: context, firstDate: DateTime(1920), lastDate: DateTime.now(),
          builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFF4DB6AC))), child: child!),
        );
        if (d != null) setState(() => dobcontroller.text = "${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}");
      },
      child: AbsorbPointer(child: _buildModernField(dobcontroller, "Date of Birth", Icons.calendar_month_outlined)),
    );
  }

  Widget _buildUpdateButton(Color color) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(colors: [color, color.withOpacity(0.8)]),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
        onPressed: _sendData,
        child: const Text("COMMIT CHANGES", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
      ),
    );
  }

  // --- Logic Functions ---

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) setState(() => _selectedImage = File(pickedFile.path));
  }

  void _fetchCurrentData() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();
    String lid = sh.getString('lid').toString();
    String img = sh.getString('img_url').toString();

    try {
      final response = await http.post(Uri.parse('$url/userviewprofile/'), body: {'lid': lid});
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          setState(() {
            namecontroller.text = data['name'] ?? "";
            dobcontroller.text = data['dob'] ?? "";
            gender_ = data['gender'] ?? "";
            emailcontroller.text = data['email'] ?? "";
            phonecontroller.text = data['phone'] ?? "";
            placecontroller.text = data['place'] ?? "";
            statecontroller.text = data['state'] ?? "";
            pincontroller.text = data['pin'] ?? "";
            countrycontroller.text = data['country'] ?? "";
            citycontroller.text = data['city'] ?? "";
            bloodgroupcontroller.text = data['bloodgroup'] ?? "";
            photo_ = img + (data['photo'] ?? "");
          });
        }
      }
    } catch (e) { print(e); }
  }

  Future<void> _sendData() async {
    setState(() => _isSaving = true);
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();
    String lid = sh.getString('lid').toString();

    var request = http.MultipartRequest('POST', Uri.parse('$url/usereditprofile/'));
    request.fields.addAll({
      'name': namecontroller.text, 'email': emailcontroller.text, 'phone': phonecontroller.text,
      'gender': gender_, 'dob': dobcontroller.text, 'place': placecontroller.text,
      'pin': pincontroller.text, 'state': statecontroller.text, 'country': countrycontroller.text,
      'city': citycontroller.text, 'bloodgroup': bloodgroupcontroller.text, 'lid': lid,
    });

    if (_selectedImage != null) {
      request.files.add(await http.MultipartFile.fromPath('photo', _selectedImage!.path));
    }

    try {
      var response = await request.send();
      if (response.statusCode == 200) {
        Fluttertoast.showToast(msg: "Profile Optimized");
        Navigator.pop(context); // Go back to profile view
      }
    } catch (e) { Fluttertoast.showToast(msg: "Error occurred"); }
    finally { setState(() => _isSaving = false); }
  }
}// import 'dart:convert';
// import 'dart:io';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'home.dart';
// import 'userviewprofile.dart';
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
//       home: Editprofile(title: "Edit Profile"),
//     );
//   }
// }
//
// class Editprofile extends StatefulWidget {
//   const Editprofile({super.key, required this.title});
//   final String title;
//
//   @override
//   State<Editprofile> createState() => _EditprofileState();
// }
//
// class _EditprofileState extends State<Editprofile> {
//
//   TextEditingController namecontroller = TextEditingController();
//   TextEditingController emailcontroller = TextEditingController();
//   TextEditingController dobcontroller = TextEditingController();
//   TextEditingController phonecontroller = TextEditingController();
//   TextEditingController placecontroller = TextEditingController();
//   TextEditingController pincontroller = TextEditingController();
//   TextEditingController statecontroller = TextEditingController();
//   TextEditingController countrycontroller = TextEditingController();
//   TextEditingController citycontroller = TextEditingController();
//   TextEditingController bloodgroupcontroller = TextEditingController();
//
//   String gender_ = '';
//   String photo_ = '';
//   File? _selectedImage;
//
//   @override
//   void initState() {
//     super.initState();
//     _get_data();
//   }
//
//   Future<void> _chooseImage() async {
//     final pickedFile =
//     await ImagePicker().pickImage(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       setState(() {
//         _selectedImage = File(pickedFile.path);
//       });
//     } else {
//       Fluttertoast.showToast(msg: "No image selected");
//     }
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
//             /// 🔷 HEADER WITH IMAGE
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
//                   Stack(
//                     alignment: Alignment.bottomRight,
//                     children: [
//                       CircleAvatar(
//                         radius: 60,
//                         backgroundColor: Colors.white,
//                         backgroundImage: _selectedImage != null
//                             ? FileImage(_selectedImage!)
//                             : (photo_.isNotEmpty
//                             ? NetworkImage(photo_) as ImageProvider
//                             : null),
//                         child: photo_.isEmpty && _selectedImage == null
//                             ? const Icon(Icons.person,
//                             size: 60, color: Colors.grey)
//                             : null,
//                       ),
//                       CircleAvatar(
//                         backgroundColor: Colors.white,
//                         child: IconButton(
//                           icon: const Icon(Icons.camera_alt,
//                               color: Colors.deepPurple),
//                           onPressed: _chooseImage,
//                         ),
//                       )
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   const Text(
//                     "Update Your Profile",
//                     style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             /// 🔷 FORM CARD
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
//
//                       buildTextField(namecontroller, "Full Name"),
//                       buildGenderSelection(),
//                       buildTextField(emailcontroller, "Email"),
//                       buildDateField(),
//                       buildTextField(phonecontroller, "Phone"),
//                       buildTextField(placecontroller, "Place"),
//                       buildTextField(pincontroller, "PIN Code"),
//                       buildTextField(statecontroller, "State"),
//                       buildTextField(countrycontroller, "Country"),
//                       buildTextField(citycontroller, "City"),
//                       buildTextField(bloodgroupcontroller, "Blood Group"),
//
//                       const SizedBox(height: 20),
//
//                       ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.deepPurple,
//                           minimumSize:
//                           const Size(double.infinity, 50),
//                           shape: RoundedRectangleBorder(
//                               borderRadius:
//                               BorderRadius.circular(30)),
//                         ),
//                         onPressed: _sendData,
//                         child: const Text(
//                           "Update Profile",
//                           style: TextStyle(
//                               fontSize: 16, color: Colors.white),
//                         ),
//                       ),
//                     ],
//                   ),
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
//   Widget buildTextField(
//       TextEditingController controller, String label) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 15),
//       child: TextFormField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(20)),
//         ),
//       ),
//     );
//   }
//
//   Widget buildGenderSelection() {
//     return Column(
//       children: [
//         RadioListTile(
//           value: "Male",
//           groupValue: gender_,
//           onChanged: (value) {
//             setState(() => gender_ = "Male");
//           },
//           title: const Text("Male"),
//         ),
//         RadioListTile(
//           value: "Female",
//           groupValue: gender_,
//           onChanged: (value) {
//             setState(() => gender_ = "Female");
//           },
//           title: const Text("Female"),
//         ),
//         RadioListTile(
//           value: "Other",
//           groupValue: gender_,
//           onChanged: (value) {
//             setState(() => gender_ = "Other");
//           },
//           title: const Text("Other"),
//         ),
//       ],
//     );
//   }
//
//   Widget buildDateField() {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 15),
//       child: TextFormField(
//         controller: dobcontroller,
//         readOnly: true,
//         onTap: () async {
//           DateTime? d = await showDatePicker(
//             context: context,
//             firstDate: DateTime(1920),
//             lastDate: DateTime.now(),
//           );
//           if (d != null) {
//             dobcontroller.text =
//             '${d.year}-${d.month}-${d.day}';
//           }
//         },
//         decoration: InputDecoration(
//           labelText: "Date of Birth",
//           border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(20)),
//         ),
//       ),
//     );
//   }
//
//   /// 🔷 API GET PROFILE
//   void _get_data() async {
//     SharedPreferences sh =
//     await SharedPreferences.getInstance();
//     String url = sh.getString('url').toString();
//     String lid = sh.getString('lid').toString();
//     String img = sh.getString('img_url').toString();
//
//     final urls = Uri.parse('$url/userviewprofile/');
//     final response =
//     await http.post(urls, body: {'lid': lid});
//
//     if (response.statusCode == 200) {
//       var jsonData = jsonDecode(response.body);
//       if (jsonData['status'] == 'ok') {
//         setState(() {
//           namecontroller.text = jsonData['name'];
//           dobcontroller.text = jsonData['dob'];
//           gender_ = jsonData['gender'];
//           emailcontroller.text = jsonData['email'];
//           phonecontroller.text = jsonData['phone'];
//           placecontroller.text = jsonData['place'];
//           statecontroller.text = jsonData['state'];
//           pincontroller.text = jsonData['pin'];
//           countrycontroller.text = jsonData['country'];
//           citycontroller.text = jsonData['city'];
//           bloodgroupcontroller.text =
//           jsonData['bloodgroup'];
//           photo_ = img + jsonData['photo'];
//         });
//       }
//     }
//   }
//
//   /// 🔷 API UPDATE PROFILE
//   Future<void> _sendData() async {
//     SharedPreferences sh =
//     await SharedPreferences.getInstance();
//     String url = sh.getString('url').toString();
//     String lid = sh.getString('lid').toString();
//
//     final uri = Uri.parse('$url/usereditprofile/');
//     var request = http.MultipartRequest('POST', uri);
//
//     request.fields['name'] = namecontroller.text;
//     request.fields['email'] = emailcontroller.text;
//     request.fields['phone'] = phonecontroller.text;
//     request.fields['gender'] = gender_;
//     request.fields['dob'] = dobcontroller.text;
//     request.fields['place'] = placecontroller.text;
//     request.fields['pin'] = pincontroller.text;
//     request.fields['state'] = statecontroller.text;
//     request.fields['country'] = countrycontroller.text;
//     request.fields['city'] = citycontroller.text;
//     request.fields['bloodgroup'] =
//         bloodgroupcontroller.text;
//     request.fields['lid'] = lid;
//
//     if (_selectedImage != null) {
//       request.files.add(await http.MultipartFile.fromPath(
//           'photo', _selectedImage!.path));
//     }
//
//     var response = await request.send();
//     var respStr =
//     await response.stream.bytesToString();
//     var data = jsonDecode(respStr);
//
//     if (data['status'] == 'ok') {
//       Fluttertoast.showToast(
//           msg: "Profile Updated Successfully");
//       Navigator.push(
//           context,
//           MaterialPageRoute(
//               builder: (context) =>
//               const ViewProfilePage(title: "My Profile")));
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
// // import 'userviewprofile.dart';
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
// //       home: const Editprofile(title: 'Flutter Demo Home Page'),
// //     );
// //   }
// // }
// //
// // class Editprofile extends StatefulWidget {
// //   const Editprofile({super.key, required this.title});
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
// //   State<Editprofile> createState() => _EditprofileState();
// // }
// //
// // class _EditprofileState extends State<Editprofile> {
// //
// //   TextEditingController namecontroller = new TextEditingController();
// //   TextEditingController emailcontroller = new TextEditingController();
// //   TextEditingController dobcontroller = new TextEditingController();
// //   TextEditingController phonecontroller = new TextEditingController();
// //   TextEditingController placecontroller = new TextEditingController();
// //   TextEditingController pincontroller = new TextEditingController();
// //   TextEditingController statecontroller = new TextEditingController();
// //   TextEditingController countrycontroller = new TextEditingController();
// //   TextEditingController citycontroller = new TextEditingController();
// //   TextEditingController bloodgroupcontroller = new TextEditingController();
// //   TextEditingController photocontroller = new TextEditingController();
// //
// //
// //   _EditprofileState(){
// //     _get_data();
// //   }
// //
// //   String gender_='';
// //   String photo_='';
// //
// //   File? _selectedImage;
// //   Future<void> _chooseImage() async {
// //     final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
// //     if (pickedFile != null) {
// //       setState(() {
// //         _selectedImage = File(pickedFile.path);
// //       });
// //     }
// //     else {
// //       Fluttertoast.showToast(msg: "No image selected");
// //     }
// //   }
// //
// //
// //
// //   void _get_data() async{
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
// //             namecontroller.text= name;
// //             dobcontroller.text= dob;
// //             gender_= gender;
// //             emailcontroller.text= email;
// //             phonecontroller.text= phone;
// //             placecontroller.text= place;
// //             statecontroller.text= state;
// //             pincontroller.text= pin;
// //             countrycontroller.text= country;
// //             citycontroller.text= city;
// //             bloodgroupcontroller.text= bloodgroup;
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
// //
// //
// //
// //
// //
// //   Future<void> _sendData() async {
// //
// //     String uname = namecontroller.text;
// //     String uemail = emailcontroller.text;
// //     String udob = dobcontroller.text;
// //     String uphone = phonecontroller.text;
// //     String uplace = placecontroller.text;
// //     String upin = pincontroller.text;
// //     String ustate = statecontroller.text;
// //     String ucountry = countrycontroller.text;
// //     String ucity = citycontroller.text;
// //     String ubloodgroup = bloodgroupcontroller.text;
// //     String uphoto = photocontroller.text;
// //
// //
// //     SharedPreferences sh = await SharedPreferences.getInstance();
// //     String? url = sh.getString('url');
// //     String? lid = sh.getString('lid');
// //
// //     if (url == null) {
// //       Fluttertoast.showToast(msg: "Server URL not found.");
// //       return;
// //     }
// //
// //     final uri = Uri.parse('$url/usereditprofile/');
// //     var request = http.MultipartRequest('POST', uri);
// //     request.fields['name'] = uname;
// //     request.fields['email'] = uemail;
// //     request.fields['phone'] = uphone;
// //     request.fields['gender'] = gender_;
// //     request.fields['dob'] = udob;
// //     request.fields['place'] = uplace;
// //     request.fields['pin'] = upin;
// //     request.fields['state'] = ustate;
// //     request.fields['country'] = ucountry;
// //     request.fields['city'] = ucity;
// //     request.fields['bloodgroup'] = ubloodgroup;
// //     request.fields['photo'] = uphoto;
// //     request.fields['lid'] = lid.toString();
// //
// //
// //     if (_selectedImage != null) {
// //       request.files.add(await http.MultipartFile.fromPath('photo', _selectedImage!.path));
// //     }
// //
// //     try {
// //       var response = await request.send();
// //       var respStr = await response.stream.bytesToString();
// //       var data = jsonDecode(respStr);
// //
// //       if (response.statusCode == 200 && data['status'] == 'ok') {
// //         Fluttertoast.showToast(msg: "Submitted successfully.");
// //         Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewProfilePage(title: '',)));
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
// //     return WillPopScope(onWillPop: ()async{
// //       Navigator.push(context, MaterialPageRoute(builder: (context)=>BankingDashboard()));
// //       return false;
// //     },
// //       child: Scaffold(
// //         appBar: AppBar(
// //           // TRY THIS: Try changing the color here to a specific color (to
// //           // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
// //           // change color while the other colors stay the same.
// //           backgroundColor: Theme.of(context).colorScheme.inversePrimary,
// //           // Here we take the value from the Editprofile object that was created by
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
// //                 _selectedImage != null
// //                     ? Image.file(_selectedImage!, height: 150)
// //                     : CircleAvatar(backgroundImage: NetworkImage(photo_),radius: 50,),
// //                 const SizedBox(height: 10),
// //                 ElevatedButton(
// //                   onPressed: _chooseImage,
// //                   child: const Text("Choose Image"),
// //                 ),
// //                 TextFormField(controller: namecontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your name" ),),
// //                 SizedBox(height: 15,),
// //                 RadioListTile(value: "Male", groupValue: gender_, onChanged: (value) { setState(() {gender_="Male";}); },title: Text("Male"),),
// //                 RadioListTile(value: "Female", groupValue: gender_, onChanged: (value) { setState(() {gender_="Female";}); },title: Text("Female"),),
// //                 RadioListTile(value: "Other", groupValue: gender_, onChanged: (value) { setState(() {gender_="Other";}); },title: Text("Other"),),
// //
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: emailcontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your email" ),),
// //                 SizedBox(height: 15,),
// //                 TextFormField(
// //                   onTap: () async {
// //                     DateTime? d= await showDatePicker(context: context, firstDate: DateTime(1920), lastDate: DateTime.now());
// //                     String fd = '${d!.year}-${d.month}-${d.day}';
// //                     setState(() {
// //                       dobcontroller.text=fd;
// //                     });
// //                   },
// //                   controller: dobcontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your dob" ),),
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: phonecontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your phone number" ),),
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: placecontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your place" ),),
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: pincontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your pin code" ),),
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: statecontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your state" ),),
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: countrycontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your country" ),),
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: citycontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your city" ),),
// //                 SizedBox(height: 15,),
// //                 TextFormField(controller: bloodgroupcontroller,
// //                   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                       labelText:"Enter your bloodgroup" ),),
// //                 // SizedBox(height: 15,),
// //                 // TextFormField(controller: photocontroller,
// //                 //   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                 //       labelText:"Upload your photo" ),),
// //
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
