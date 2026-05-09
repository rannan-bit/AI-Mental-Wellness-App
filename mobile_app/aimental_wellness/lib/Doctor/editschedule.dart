import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:intl/intl.dart';
import 'package:aimental_wellness/Doctor/viewschedule.dart';

class EditSchedule extends StatefulWidget {
  const EditSchedule({super.key, required this.title});
  final String title;

  @override
  State<EditSchedule> createState() => _EditScheduleState();
}

class _EditScheduleState extends State<EditSchedule> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController datecontroller = TextEditingController();
  TextEditingController from_timecontroller = TextEditingController();
  TextEditingController to_timecontroller = TextEditingController();
  TextEditingController placecontroller = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    getdata(); // Fetch existing data when screen loads
  }

  // /// 📅 Date Picker
  // Future<void> _selectDate(BuildContext context) async {
  //   DateTime? pickedDate = await showDatePicker(
  //     context: context,
  //     initialDate: DateTime.now(),
  //     firstDate: DateTime.now(), // Prevent picking past dates
  //     lastDate: DateTime(2100),
  //   );
  //
  //   if (pickedDate != null) {
  //     setState(() {
  //       datecontroller.text = DateFormat('yyyy-MM-dd').format(pickedDate);
  //     });
  //   }
  // }
  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        // Manual formatting: yyyy-mm-dd
        String year = pickedDate.year.toString();
        String month = pickedDate.month.toString().padLeft(2, '0');
        String day = pickedDate.day.toString().padLeft(2, '0');

        datecontroller.text = "$year-$month-$day";
      });
    }
  }

  /// ⏰ Time Picker
  Future<void> _selectTime(BuildContext context, TextEditingController controller) async {
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      setState(() {
        final localizations = MaterialLocalizations.of(context);
        controller.text = localizations.formatTimeOfDay(pickedTime, alwaysUse24HourFormat: true);
      });
    }
  }

  Future<void> getdata() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url') ?? "";
    String id = sh.getString('sid') ?? "";

    try {
      final response = await http.post(Uri.parse('$url/editschedule_get/'), body: {'id': id});
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          setState(() {
            datecontroller.text = data['date'];
            from_timecontroller.text = data['from_time'];
            to_timecontroller.text = data['to_time'];
            placecontroller.text = data['place'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error loading data");
    }
  }

  Future<void> _sendData() async {
    if (!_formKey.currentState!.validate()) return;

    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url') ?? "";
    String id = sh.getString('sid') ?? "";

    try {
      final response = await http.post(
        Uri.parse('$url/doctoreditschedule/'),
        body: {
          'date': datecontroller.text,
          'from_time': from_timecontroller.text,
          'to_time': to_timecontroller.text,
          'place': placecontroller.text,
          'id': id,
        },
      );

      var data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Schedule updated successfully");
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ViewSchedule(title: 'View Schedule')));
      } else {
        Fluttertoast.showToast(msg: "Update failed");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4DB6AC);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        title: const Text("Edit Appointment Slot", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Modify Details", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),

              _buildDecoratedField(
                controller: datecontroller,
                label: "Appointment Date",
                icon: Icons.calendar_today,
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _buildDecoratedField(
                      controller: from_timecontroller,
                      label: "From",
                      icon: Icons.access_time,
                      onTap: () => _selectTime(context, from_timecontroller),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildDecoratedField(
                      controller: to_timecontroller,
                      label: "To",
                      icon: Icons.access_time_filled,
                      onTap: () => _selectTime(context, to_timecontroller),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _buildDecoratedField(
                controller: placecontroller,
                label: "Location / Link",
                icon: Icons.place,
                isReadOnly: false,
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _sendData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text("Update Schedule", style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDecoratedField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    VoidCallback? onTap,
    bool isReadOnly = true,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: isReadOnly,
      onTap: onTap,
      validator: (val) => val!.isEmpty ? "Required" : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF4DB6AC)),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }
}// import 'dart:convert';
// import 'package:aimental_wellness/Doctor/viewschedule.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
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
//     return MaterialApp(
//       title: 'Add Schedule',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//         useMaterial3: true,
//       ),
//       home: const EditSchedule(title: 'Add Schedule'),
//     );
//   }
// }
//
// class EditSchedule extends StatefulWidget {
//   const EditSchedule({super.key, required this.title});
//   final String title;
//
//   @override
//   State<EditSchedule> createState() => _EditScheduleState();
// }
//
// class _EditScheduleState extends State<EditSchedule> {
//   TextEditingController datecontroller = TextEditingController();
//   TextEditingController from_timecontroller = TextEditingController();
//   TextEditingController to_timecontroller = TextEditingController();
//   TextEditingController placecontroller = TextEditingController();
//
//   /// 📅 Date Picker
//   Future<void> _selectDate(BuildContext context) async {
//     DateTime? pickedDate = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2100),
//     );
//
//     if (pickedDate != null) {
//       setState(() {
//         datecontroller.text =
//         "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
//       });
//     }
//   }
//
//   /// ⏰ Time Picker
//   Future<void> _selectTime(
//       BuildContext context, TextEditingController controller) async {
//     TimeOfDay? pickedTime = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.now(),
//     );
//
//     if (pickedTime != null) {
//       setState(() {
//         controller.text = pickedTime.format(context);
//       });
//     }
//   }
//
//   /// 📡 Send Data to Server
//   Future<void> _sendData() async {
//     String udate = datecontroller.text;
//     String ufrom_time = from_timecontroller.text;
//     String uto_time = to_timecontroller.text;
//     String uplace = placecontroller.text;
//
//     if (udate.isEmpty ||
//         ufrom_time.isEmpty ||
//         uto_time.isEmpty ||
//         uplace.isEmpty) {
//       Fluttertoast.showToast(msg: "Please fill all fields");
//       return;
//     }
//
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//     String? id = sh.getString('sid');
//
//     if (url == null || id == null) {
//       Fluttertoast.showToast(msg: "Server data missing");
//       return;
//     }
//
//     final uri = Uri.parse('$url/doctoreditschedule/');
//     var request = http.MultipartRequest('POST', uri);
//
//     request.fields['date'] = udate;
//     request.fields['from_time'] = ufrom_time;
//     request.fields['to_time'] = uto_time;
//     request.fields['place'] = uplace;
//     request.fields['id'] = id;
//
//     try {
//       var response = await request.send();
//       var respStr = await response.stream.bytesToString();
//       var data = jsonDecode(respStr);
//
//       if (response.statusCode == 200 && data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: "Submitted successfully");
//        Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewSchedule(title: '',)));
//       } else {
//         Fluttertoast.showToast(msg: "Submission failed");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//     }
//   }
//
//   @override
//   _EditScheduleState(){
//     getdata();
//   }
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async => true,
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//           title: Text(widget.title),
//         ),
//         body: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(place_),
//                 /// 📅 Date
//                 TextFormField(
//                   controller: datecontroller,
//                   readOnly: true,
//                   onTap: () => _selectDate(context),
//                   decoration: InputDecoration(
//                     labelText: "Select Date",
//                     border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(20)),
//                     suffixIcon: const Icon(Icons.calendar_today),
//                   ),
//                 ),
//
//
//                 TextFormField(
//                   controller: from_timecontroller,
//                   keyboardType: TextInputType.datetime,
//                   decoration: InputDecoration(
//                     labelText: "From Time (HH:MM)",
//                     hintText: "e.g. 22:30",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 15),
//
//                 TextFormField(
//                   controller: to_timecontroller,
//                   keyboardType: TextInputType.datetime,
//                   decoration: InputDecoration(
//                     labelText: "From Time (HH:MM)",
//                     hintText: "e.g. 22:30",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                 ),
//
//                 // const SizedBox(height: 15),
//
//                 // /// ⏰ From Time
//                 // TextFormField(
//                 //   controller: from_timecontroller,
//                 //   readOnly: true,
//                 //   onTap: () =>
//                 //       _selectTime(context, from_timecontroller),
//                 //   decoration: InputDecoration(
//                 //     labelText: "From Time",
//                 //     border: OutlineInputBorder(
//                 //         borderRadius: BorderRadius.circular(20)),
//                 //     suffixIcon: const Icon(Icons.access_time),
//                 //   ),
//                 // ),
//                 // const SizedBox(height: 15),
//                 //
//                 // /// ⏰ To Time
//                 // TextFormField(
//                 //   controller: to_timecontroller,
//                 //   readOnly: true,
//                 //   onTap: () =>
//                 //       _selectTime(context, to_timecontroller),
//                 //   decoration: InputDecoration(
//                 //     labelText: "To Time",
//                 //     border: OutlineInputBorder(
//                 //         borderRadius: BorderRadius.circular(20)),
//                 //     suffixIcon: const Icon(Icons.access_time),
//                 //   ),
//                 // ),
//                 const SizedBox(height: 15),
//
//                 /// 📍 Place
//                 TextFormField(
//                   controller: placecontroller,
//                   decoration: InputDecoration(
//                     labelText: "Place",
//                     border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(20)),
//                   ),
//                 ),
//                 const SizedBox(height: 25),
//
//                 /// ✅ Submit
//                 ElevatedButton(
//                   onPressed: _sendData,
//                   child: const Text("Submit"),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//
//   String place_='';
//   Future<void> getdata() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     String? url = sh.getString('url');
//     String? id = sh.getString('sid');
//
//     final urls=Uri.parse('$url/editschedule_get/');
//     final response=await http.post(urls,body: {'id':id});
//     if(response.statusCode==200){
//       String status=jsonDecode(response.body)['status'];
//       if(status=='ok'){
//         String date=jsonDecode(response.body)['date'];
//         String from_time=jsonDecode(response.body)['from_time'];
//         String to_time=jsonDecode(response.body)['to_time'];
//         String place=jsonDecode(response.body)['place'];
//
//         setState(() {
//           datecontroller.text=date;
//           from_timecontroller.text=from_time;
//           to_timecontroller.text=to_time;
//           placecontroller.text=place;
//           place_=place;
//         });
//       }
//     }
//   }
// }
