import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:quickalert/quickalert.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:sisters_trucking/core/constants/constants2.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/core/widgets/round_icon_button.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/login_screen.dart';
import 'package:sisters_trucking/features/friends/jobs_model.dart';
import 'package:sisters_trucking/features/friends/user_model.dart';
import 'package:sisters_trucking/features/pages/order_traking_page.dart';
import 'package:sisters_trucking/features/pages/view_user_tracking.dart';

class AdminDashboard extends StatefulWidget {
  static const routeName = '/admin-dashboard';

  @override
  _AdminDahsboard createState() => _AdminDahsboard();
}

class _AdminDahsboard extends State<AdminDashboard> {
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
  List<Jobs> _jobs = [];
  List<Jobs> finished = [];
  List<Jobs> ongoing = [];
  String route_map = "route-map";

  @override
  void initState() {
    super.initState();
    fetchUserName();
    fetchUserList();
    fetchJobs();
    //fetchHomeScreen();
  }

  void fetchHomeScreen() {
    setState(() {
      //ongoingJobs = 4; // Example ongoing jobs
      pendingCommissions = 200.0; // Example pending commissions
      //pendingATC = 3; // Example pending ATC
      pendingOffers = 5; // Example pending offers
      //nanniesWorking = 8; // Example nannies working
      //newUsersThisMonth = 10; // Example new users this month
    });
  }

  Future<List<Jobs>> fetchJobs() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance.collection('jobs').get();
      _filteredJobs =
          querySnapshot.docs.map((doc) => Jobs.fromFirestore(doc)).toList();
      debugPrint("jobs_count:" + _filteredJobs.length.toString());
      setState(() {});

      for (var job in _filteredJobs) {
        if (job.finished == true) {
          //categorizedNannies["Experta"]!.add(nanny);
          finished.add(job);
        } else {
          //categorizedNannies["Experta"]!.add(nanny);
          ongoing.add(job);
        }
      }
      debugPrint("jobs_count_2:" + ongoing.length.toString());

      return _filteredJobs;
    } catch (e) {
      _filteredUsers = [];
      print('Error fetching nannies: $e');
    }
    return _filteredJobs;
  }

  Future<List<UserModel>> fetchUserList() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance.collection('users').get();
      _filteredUsers =
          querySnapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
      debugPrint("users_count:" + _filteredUsers.length.toString());
      setState(() {});
      return _filteredUsers;
    } catch (e) {
      _filteredUsers = [];
      print('Error fetching nannies: $e');
    }
    return _filteredUsers;
  }

  void fetchUserName() {
    //final user = FirebaseAuth.instance.currentUser;

    // setState(() {
    //   userName = user!.displayName.toString(); // Replace with actual user name fetching logic
    // });
  }

  Widget infoCard(String title, String data, String route) {
    return Container(
      
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(4.0),
      ),
      child: ElevatedButton(
        
        onPressed: () {
          if (route == "ongoing-list") {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (context) => ViewTracking()));
            
          } else if (route != "") {
            Navigator.pushNamed(context, route);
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

  Widget setupAlertDialoadContainer2() {
    return Container(
      height: 600,
      width: 600,
      child: Column(
        children: [
          // SizedBox(
          //   height: 120,
          //   width: 120,
          //   child: CircleAvatar(
          //     radius: 10,
          //     child: Image.network(
          //       user.profilePictureUrl,
          //       fit: BoxFit.contain,
          //     ),
          //   ),
          // ),
          SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              separatorBuilder: (context, index) => SizedBox(
                height: 15,
              ),
              itemCount: _filteredJobs.length,
              itemBuilder: (context, index) {
                final job = _filteredJobs[index];
                return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(
                          "https://firebasestorage.googleapis.com/v0/b/musikme-d7fd7.appspot.com/o/image%2Fpng-clipart-computer-icons-icon-design-job-employment-others-white-text.png?alt=media&token=0dc0c59b-b226-4800-b5be-b7e00f65cea5"), // Use the nanny's profile picture URL
                    ),
                    title: Text(job.date),
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => OrderTrakingPage()));
                    });
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Text(""),
        title: Text('Bienvenido/a, Admin', style: TextStyle(fontSize: 24)),
        actions: [
          _buildLogoutWidget(),
        ],
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 20,
          ),
          Center(
            child: Column(
              children: [
                Text(
                  '\$${monthlyEarnings.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Ganancias de este mes',
                  style: TextStyle(fontSize: 20),
                ),
              ],
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2,
            childAspectRatio: 2,
            padding: const EdgeInsets.all(8.0),
            mainAxisSpacing: 8.0,
            crossAxisSpacing: 8.0,
            children: <Widget>[
              infoCard(
                  'Seguimiento', ongoing.length.toString(), "ongoing-list"),
              infoCard('Comisiones pendientes',
                  '\$${pendingCommissions.toStringAsFixed(2)}', ""),
              infoCard('Usuarios Registrados', _filteredUsers.length.toString(),
                  "user-list"),
              infoCard('Ofertas pendientes', pendingOffers.toString(), ""),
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
