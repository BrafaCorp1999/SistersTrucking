import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:quickalert/quickalert.dart';
import 'package:sisters_trucking/features/friends/user_model.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/core/widgets/round_icon_button.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/login_screen.dart';
import 'package:sisters_trucking/features/auth/repository/auth.dart';
import 'package:sisters_trucking/features/friends/jobs_model.dart';
import 'package:sisters_trucking/features/pages/my_jobs.dart';

class UserDashboard extends StatefulWidget {
  static const routeName = '/user-dashboard';

  @override
  _UserDashboard createState() => _UserDashboard();
}

class _UserDashboard extends State<UserDashboard> {
  String userName = "User"; // Placeholder for user name
  int ongoingJobs = 0;
  double pendingCommissions = 0.0;
  double monthlyEarnings = 0.0; // Initialize the monthlyEarnings variable
  int pendingATC = 0;
  int pendingOffers = 0;
  int nanniesWorking = 0;
  int newUsersThisMonth = 0;
  List<UserModel> _filteredUsers = [];
  List<Jobs> _filteredJobs = [];
  List<Jobs> _myJobs = [];
  List<Jobs> _otherJobs = [];
  List<Jobs> _myOngoingJobs = [];
  List<Jobs> _myFinishedJobs = [];

  String name = "";
  String email = "";
  final _auth = FirebaseAuth.instance;
  @override
  void initState() {
    super.initState();

    fetchJobs();
    //fetchJobs();

    fetchHomeScreen();
  }

  void fetchHomeScreen() {
    setState(() {
      ongoingJobs = 4; // Example ongoing jobs
      pendingCommissions = 200.0; // Example pending commissions
      pendingATC = 3; // Example pending ATC
      pendingOffers = 5; // Example pending offers
      nanniesWorking = 8; // Example nannies working
      newUsersThisMonth = 10; // Example new users this month
    });
  }
  // Future<List<Jobs>> fetchJobs() async {
  //   try {
  //     QuerySnapshot querySnapshot =
  //         await FirebaseFirestore.instance.collection('jobs').get();
  //     _filteredJobs =
  //         querySnapshot.docs.map((doc) => Jobs.fromFirestore(doc)).toList();
  //     debugPrint("jobs_count:" + _filteredJobs.length.toString());
  //     setState(() {});

  //     //debugPrint("jobs_count_2:" + ongoing.length.toString());

  //     return _filteredJobs;
  //   } catch (e) {
  //     _filteredUsers = [];
  //     print('Error fetching nannies: $e');
  //   }
  //   return _filteredJobs;
  // }

  Future<List<Jobs>> fetchJobs() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance.collection('jobs').get();
      _filteredJobs =
          querySnapshot.docs.map((doc) => Jobs.fromFirestore(doc)).toList();
      debugPrint("jobs_count:" + _filteredJobs.length.toString());
      

      for (var job in _filteredJobs) {
        if (job.finished == false) {
          _myJobs.add(job);
        } else {
          _otherJobs.add(job);
        }
      }
      debugPrint("my_jobs: " + _myJobs.length.toString());

      setState(() {});

      return _filteredJobs;
    } catch (e) {
      _filteredJobs = [];
      print('Error fetching nannies: $e');
    }
    return _filteredJobs;
  }

  Widget infoCard(String title, String data, String route, String id_user) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(4.0),
      ),
      child: ElevatedButton(
        onPressed: () {
           if (route == "/my_ongoing_list") {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (context) => MyJobs(myListJobs: _myJobs, user_id: _auth.currentUser!.email!,)));
            
          }else
          if (route != "") {
            Navigator.pushNamed(context, route, arguments: email);
          } else {
            QuickAlert.show(
                context: context,
                type: QuickAlertType.info,
                title: "Interfaz no Disponible",
                text:
                    "Esta interfaz o función aún no está disponible o está en desarrollo.");
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(2.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                title,
                style:
                    TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                data,
                style: TextStyle(fontSize: 15, color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Text(""),
        title: Text('Hola bienvenido/a ', style: TextStyle(fontSize: 24)),
        actions: [
          _buildLogoutWidget(),
        ],
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row(children: [
          //   Padding(
          //     padding: const EdgeInsets.all(16.0),
          //     child: Text(
          //         name == "" ? 'Bienvenido/a, ' : 'Hola, bienvenid@ ' + name,
          //         style: TextStyle(fontSize: 20)),
          //   )
          // ]),
          SizedBox(
            height: 20,
          ),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '\$${monthlyEarnings.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 30,
          ),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2,
            childAspectRatio: 2,
            padding: const EdgeInsets.all(8.0),
            mainAxisSpacing: 8.0,
            crossAxisSpacing: 8.0,

            children: <Widget>[
              //infoCard('Trabajos en curso', ongoingJobs.toString(), "", email),
              
              infoCard('Mis Asignaciones', _myJobs.length.toString(),
                  "/my_ongoing_list", email),
              infoCard('Comisiones ',
                  '\$${pendingCommissions.toStringAsFixed(2)}', "", email),
               infoCard('Mis trabajos terminados ',
                  _myFinishedJobs.length.toString(), "", email),
            ],

          ),
        ],
      ),
    );
  }

Widget _buildLogoutWidget() => InkWell(
        onTap: () {
          //Navigator.of(context).pushNamed(ChatsScreen.routeName);

          signOut();

          Navigator.pushReplacementNamed(context, 'login_screen');

        },
        child: const RoundIconButton(
          icon: FontAwesomeIcons.doorClosed,
        ),
      );

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      print("User signed out successfully");
    } catch (e) {
      print("Error signing out: $e");
    }
  }
}
