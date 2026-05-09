import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'home.dart';
import 'userviewschedule.dart';

void main() {
  runApp(const ViewHouseApp());
}

class ViewHouseApp extends StatelessWidget {
  const ViewHouseApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Viewdiary(title: 'View Users'),
    );
  }
}

class Viewdiary extends StatefulWidget {
  const Viewdiary({super.key, required this.title});
  final String title;

  @override
  State<Viewdiary> createState() => _ViewdiaryState();
}

class _ViewdiaryState extends State<Viewdiary> {
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> filteredUsers = [];
  List<String> nameSuggestions = [];

  @override
  void initState() {
    super.initState();
    viewUsers("");
  }

  Future<void> viewUsers(String searchValue) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String img = sh.getString('img_url') ?? '';
      String lid = sh.getString('lid').toString();
      String apiUrl = '$urls/viewdiary/';

      var response = await http.post(Uri.parse(apiUrl), body: {'lid':lid});
      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        List<Map<String, dynamic>> tempList = [];
        for (var item in jsonData['data']) {
          tempList.add({
            'id': item['id'].toString(),
            'date': item['date'].toString(),
            'diary': item['diary'].toString(),
          });
        }
        setState(() {
          users = tempList;
          filteredUsers = tempList
              .where((user) =>
              user['diary']
                  .toString()
                  .toLowerCase()
                  .contains(searchValue.toLowerCase()))
              .toList();
          nameSuggestions = users.map((e) => e['diary'].toString()).toSet().toList();
        });
      }
    } catch (e) {
      print("Error fetching users: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const WellnessHomeScreen()),
          );
          return false; // Prevent default pop
        },
        child:Scaffold(
          appBar: AppBar(
            backgroundColor: Color.fromARGB(255, 232, 177, 61),
            title: Text('Search by name'),
          ),
          body: ListView.builder(
            shrinkWrap: true,
            physics: BouncingScrollPhysics(),
            itemCount: filteredUsers.length,
            itemBuilder: (context, index) {
              final user = filteredUsers[index];
              return Card(
                margin: const EdgeInsets.all(10),
                elevation: 5,
                child: ListTile(
                  // leading: CircleAvatar(
                  //   backgroundImage: NetworkImage(user['photo']),
                  //   radius: 30,
                  // ),
                  // title: Text(user['status'], style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text("id: ${user['id']}"),
                      Text("date: ${user['date']}"),
                      Text("diary: ${user['diary']}"),
                      // ElevatedButton(onPressed: () async {
                      //
                      //   SharedPreferences sh=await SharedPreferences.getInstance();
                      //   sh.setString('did', user['id'].toString());
                      //   Navigator.push(context, MaterialPageRoute(builder: (context)=>UserViewSchedule(title: '',)));
                      //
                      // }, child: Text('View Schedule'))
                    ],
                  ),
                ),
              );
            },
          ),
        ));
  }
}
