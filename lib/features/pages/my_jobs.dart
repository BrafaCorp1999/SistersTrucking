import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:location/location.dart' as loc;
import 'package:permission_handler/permission_handler.dart';
import 'package:sisters_trucking/features/friends/jobs_model.dart';
import 'package:sisters_trucking/features/maps/maps_live_trucking2.dart';

class MyJobs extends StatefulWidget {

  final List<Jobs> myListJobs;
  
  final String user_id;
  MyJobs(
      {Key? key, required this.user_id, required this.myListJobs});

  @override
  State<MyJobs> createState() => _MyJobs();
}

class _MyJobs extends State<MyJobs> {
  final loc.Location location = loc.Location();

  List<Jobs> myListJobs = [];
  late String user_id;
  double currentLocationLat = 0;
  double currentLocationLon = 0;
  StreamSubscription<loc.LocationData>? locationSubscription;
  @override
  void initState() {
  super.initState();
  _requestPermission();
  myListJobs = widget.myListJobs;
  user_id = widget.user_id;
  _listenLocation();
}

@override
void dispose() {
  locationSubscription?.cancel();
  super.dispose();
}

void _listenLocation() {
  locationSubscription = location.onLocationChanged.listen((loc.LocationData currentLocation) {
    currentLocationLat = currentLocation.latitude!;
    currentLocationLon = currentLocation.longitude!;

    FirebaseFirestore.instance.collection('jobs')
      .where('user_uid', isEqualTo: user_id)
      .where('finished', isEqualTo: false)
      .get()
      .then((query) {
        for (var doc in query.docs) {
          doc.reference.update({
            'current_latitude': currentLocation.latitude,
            'current_longitude': currentLocation.longitude,
          });
        }
      });
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Tracking Jobs'),
      ),
      body: Column(
        children: [
     
          SizedBox(
            height: 15,
          ),
          Expanded(child: Builder(
            builder: (context) {
              if (myListJobs.length == 0) {
                return Center(child: Text("No tienes trabajos asignados", style: TextStyle(fontSize: 15,fontWeight: FontWeight.bold),));

              }
              return ListView.separated(
                itemCount: myListJobs.length,
                itemBuilder: (context, index) {
                  return 
                  ListTile(
  title: Text(
    myListJobs[index].date,
    style: TextStyle(fontWeight: FontWeight.bold),
  ),
  subtitle: Text(
    "De: ${myListJobs[index].begin} → A: ${myListJobs[index].end}",
    style: TextStyle(fontSize: 13),
  ),
  trailing: Container(
    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: myListJobs[index].finished ? Colors.green[100] : Colors.orange[100],
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      myListJobs[index].finished ? 'Terminado' : 'En Progreso',
      style: TextStyle(
        color: myListJobs[index].finished ? Colors.green[800] : Colors.orange[800],
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
    ),
  ),
  onTap: () {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => LiveTrackingMap2(
        jobId: myListJobs[index].jobId,
        lat1: myListJobs[index].latitude,
        lon1: myListJobs[index].longitude,
        lat2: myListJobs[index].latitude2,
        lon2: myListJobs[index].longitude2,
      ),
    ));
  },
);
                },
                separatorBuilder: (BuildContext context, int index) {
                  return Divider(
                    color: Colors.grey,
                    thickness: 2,
                  );
                },
              );
            },
          )),
        ],
      ),
    );
  }


  _requestPermission() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      print('done');
    } else if (status.isDenied) {
      _requestPermission();
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
    }
  }
}
