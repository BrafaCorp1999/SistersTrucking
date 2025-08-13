import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/features/friends/jobs_model.dart';
import 'package:flutter/material.dart';
import 'package:sisters_trucking/features/maps/maps_live_trucking.dart';

class UserJobsManagementScreen extends StatefulWidget {
  @override
  _UserJobsManagementScreen createState() => _UserJobsManagementScreen();
}

class _UserJobsManagementScreen extends State<UserJobsManagementScreen> {

  List<Jobs> _filteredJobs= [];

  String user_id_argument = "";

  Future<List<Jobs>> fetchNannies() async {
    user_id_argument = ModalRoute.of(context)!.settings.arguments as String;

    debugPrint("user_id_argument: " + user_id_argument);

    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user_id_argument)
          .collection("jobs")
          .get();
      _filteredJobs=
          querySnapshot.docs.map((doc) => Jobs.fromFirestore(doc)).toList();
      debugPrint("jobs_count:" + _filteredJobs.length.toString());

      return _filteredJobs;
    } catch (e) {
      _filteredJobs= [];
      print('Error fetching nannies: $e');
    }
    return _filteredJobs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Lista de Asignaciones'),
          actions: <Widget>[
            IconButton(
              icon: Icon(Icons.add),
              onPressed: () {
      
              },
            ),
          ],
        ),
        body: FutureBuilder<List<Jobs>>(
            future: fetchNannies(),
            builder: (context, AsyncSnapshot<List<Jobs>> snapshot) {
              if (snapshot.hasData) {
                return Container(
                  child: Column(
                    children: [
                      SizedBox(height: 20),
                      Expanded(
                        child: ListView.separated(
                          separatorBuilder: (context, index) => SizedBox(
                            height: 15,
                          ),
                          itemCount: _filteredJobs.length,
                          itemBuilder: (context, index) {
                            final jobs = _filteredJobs[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundImage: NetworkImage(
                                    "https://firebasestorage.googleapis.com/v0/b/musikme-d7fd7.appspot.com/o/image%2Fpng-clipart-computer-icons-icon-design-job-employment-others-white-text.png?alt=media&token=0dc0c59b-b226-4800-b5be-b7e00f65cea5"), // Use the nanny's profile picture URL
                              ),
                              title: Text(jobs.date),
                              onTap: () {
                                showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Info de la Asignación'),
                                        content: setupAlertDialoadContainer2(
                                            jobs,
                                            _filteredJobs[index].latitude,
                                            _filteredJobs[index].longitude,
                                            _filteredJobs[index].latitude2,
                                            _filteredJobs[index].longitude2),
                                      );
                                    });
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return Center(
                  child: CircularProgressIndicator(),
                );
              }
            }));
  }

  Widget setupAlertDialoadContainer2(Jobs user, double latitude,
      double longitude, double latitude2, double longitude2) {
    return Container(
      height: 600,
      width: 600,
      child: Column(
        children: [
          SizedBox(
            height: 120,
            width: 120,
            child: CircleAvatar(
              radius: 10,
              child: Image.network(
                "https://firebasestorage.googleapis.com/v0/b/musikme-d7fd7.appspot.com/o/image%2Fpng-clipart-computer-icons-icon-design-job-employment-others-white-text.png?alt=media&token=0dc0c59b-b226-4800-b5be-b7e00f65cea5",
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Text("Fecha:"),
              SizedBox(width: 15),
              Text(user.date),
            ],
          ),
          SizedBox(height: 20),
          RoundButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (BuildContext context) =>
                    
                         LiveTrackingMap(
                          id_email: user_id_argument,
                          lat1: latitude,
                          lon1: longitude,
                          lat2: latitude2,
                          lon2: longitude2,
                        )
                        
                        ));
              },
              label: "VER RUTA",
              CircularProgressIndicator: CircularProgressIndicator)
        ],
      ),
    );
  }

}
