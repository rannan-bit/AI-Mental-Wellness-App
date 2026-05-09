import 'dart:convert';
import 'dart:io';
import 'package:aimental_wellness/Doctor/doctorviewprofile.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';



void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Editprofile(title: 'Flutter Demo Home Page'),
    );
  }
}

class Editprofile extends StatefulWidget {
  const Editprofile({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<Editprofile> createState() => _EditprofileState();
}

class _EditprofileState extends State<Editprofile> {

  TextEditingController namecontroller = new TextEditingController();
  TextEditingController gendercontroller = new TextEditingController();
  TextEditingController emailcontroller = new TextEditingController();
  TextEditingController dobcontroller = new TextEditingController();
  TextEditingController phonecontroller = new TextEditingController();
  TextEditingController pincontroller = new TextEditingController();
  TextEditingController qualificationcontroller = new TextEditingController();
  TextEditingController postcontroller = new TextEditingController();
  TextEditingController passwordcontroller = new TextEditingController();
  TextEditingController photocontroller = new TextEditingController();


  _EditprofileState(){
    _get_data();
  }

  String gender_='';
  String photo_='';

  File? _selectedImage;
  Future<void> _chooseImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
    else {
      Fluttertoast.showToast(msg: "No image selected");
    }
  }



  void _get_data() async{

    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();
    String lid = sh.getString('lid').toString();
    String img = sh.getString('img_url').toString();

    final urls = Uri.parse('$url/doctorviewprofile/');
    try {
      final response = await http.post(urls, body: {
        'lid':lid


      });
      if (response.statusCode == 200) {
        String status = jsonDecode(response.body)['status'];
        if (status=='ok') {
          String name=jsonDecode(response.body)['name'];
          String dob=jsonDecode(response.body)['dob'];
          String gender=jsonDecode(response.body)['gender'];
          String email=jsonDecode(response.body)['email'];
          String phone=jsonDecode(response.body)['phone'];
          String qualification=jsonDecode(response.body)['qualification'];
          String post=jsonDecode(response.body)['post'];
          String pin=jsonDecode(response.body)['pin'];
          String photo=img+jsonDecode(response.body)['photo'];

          setState(() {
            namecontroller.text= name;
            dobcontroller.text= dob;
            gender_= gender;
            emailcontroller.text= email;
            phonecontroller.text= phone;
            qualificationcontroller.text= qualification;
            postcontroller.text= post;
            pincontroller.text= pin;
            photo_= photo;
          });





        }else {
          Fluttertoast.showToast(msg: 'Not Found');
        }
      }
      else {
        Fluttertoast.showToast(msg: 'Network Error');
      }
    }
    catch (e){
      Fluttertoast.showToast(msg: e.toString());
    }
  }





  Future<void> _sendData() async {

    String uname = namecontroller.text;
    String uemail = emailcontroller.text;
    String udob = dobcontroller.text;
    String uphone = phonecontroller.text;
    String ugender = gendercontroller.text;
    String upin = pincontroller.text;
    String uqualification = qualificationcontroller.text;
    String upost = postcontroller.text;
    String uphoto = photocontroller.text;


    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');
    String? lid = sh.getString('lid');

    if (url == null) {
      Fluttertoast.showToast(msg: "Server URL not found.");
      return;
    }

    final uri = Uri.parse('$url/doctoreditprofile/');
    var request = http.MultipartRequest('POST', uri);
    request.fields['name'] = uname;
    request.fields['email'] = uemail;
    request.fields['phone'] = uphone;
    request.fields['gender'] = ugender;
    request.fields['dob'] = udob;
    request.fields['qualification'] = uqualification;
    request.fields['pin'] = upin;
    request.fields['post'] = upost;
    request.fields['lid'] = lid.toString();


    if (_selectedImage != null) {
      request.files.add(await http.MultipartFile.fromPath('photo', _selectedImage!.path));
    }

    try {
      var response = await request.send();
      var respStr = await response.stream.bytesToString();
      var data = jsonDecode(respStr);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Submitted successfully.");
        Navigator.push(context, MaterialPageRoute(builder: (context)=>Doctorviewprofile(title: '',)));
      } else {
        Fluttertoast.showToast(msg: "Submission failed.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {

    return WillPopScope(onWillPop: ()async{
      Navigator.push(context, MaterialPageRoute(builder: (context)=>Doctorviewprofile(title: '',)));
      return false;
    },
      child: Scaffold(
        appBar: AppBar(
          // TRY THIS: Try changing the color here to a specific color (to
          // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
          // change color while the other colors stay the same.
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          // Here we take the value from the Editprofile object that was created by
          // the App.build method, and use it to set our appbar title.
          title: Text(widget.title),
        ),
        body: Center(
          // Center is a layout widget. It takes a single child and positions it
          // in the middle of the parent.
          child: SingleChildScrollView(
            child: Column(

              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _selectedImage != null
                    ? Image.file(_selectedImage!, height: 150)
                    : CircleAvatar(backgroundImage: NetworkImage(photo_),radius: 50,),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _chooseImage,
                  child: const Text("Choose Image"),
                ),
                TextFormField(controller: namecontroller,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                      labelText:"Enter your name" ),),
                SizedBox(height: 15,),
                RadioListTile(value: "Male", groupValue: gender_, onChanged: (value) { setState(() {gender_="Male";}); },title: Text("Male"),),
                RadioListTile(value: "Female", groupValue: gender_, onChanged: (value) { setState(() {gender_="Female";}); },title: Text("Female"),),
                RadioListTile(value: "Other", groupValue: gender_, onChanged: (value) { setState(() {gender_="Other";}); },title: Text("Other"),),

                SizedBox(height: 15,),
                TextFormField(controller: emailcontroller,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                      labelText:"Enter your email" ),),
                SizedBox(height: 15,),
                TextFormField(
                  onTap: () async {
                    DateTime? d= await showDatePicker(context: context, firstDate: DateTime(1920), lastDate: DateTime.now());
                    String fd = '${d!.year}-${d.month}-${d.day}';
                    setState(() {
                      dobcontroller.text=fd;
                    });
                  },
                  controller: dobcontroller,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                      labelText:"Enter your dob" ),),
                SizedBox(height: 15,),
                TextFormField(controller: phonecontroller,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                      labelText:"Enter your phone number" ),),
                SizedBox(height: 15,),
                TextFormField(controller: qualificationcontroller,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                      labelText:"Enter your qualification" ),),
                SizedBox(height: 15,),
                TextFormField(controller: pincontroller,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                      labelText:"Enter your pin code" ),),
                SizedBox(height: 15,),
                TextFormField(controller: postcontroller,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                      labelText:"Enter your post" ),),
                // SizedBox(height: 15,),
                // TextFormField(controller: photocontroller,
                //   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                //       labelText:"Upload your photo" ),),
                // SizedBox(height: 15,),
                // TextFormField(controller: gendercontroller,
                //   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                //       labelText:"Enter your gender" ),),


                // SizedBox(height: 15,),
                // TextFormField(controller: photocontroller,
                //   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                //       labelText:"Upload your photo" ),),

                SizedBox(height: 15,),
                ElevatedButton(onPressed: (){
                  _sendData();
                }, child: Text('Submit'))

              ],
            ),
          ),
        ),
        // This trailing comma makes auto-formatting nicer for build methods.
      ),
    );
  }
}
