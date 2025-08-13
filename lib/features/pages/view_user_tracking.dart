import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:location/location.dart' as loc;
import 'package:permission_handler/permission_handler.dart';
import 'package:sisters_trucking/features/maps/maps_google2.dart';
import 'package:sisters_trucking/features/maps/maps_live_trucking2.dart'; // <- usamos esta

class ViewTracking extends StatefulWidget {
  const ViewTracking({Key? key}) : super(key: key);

  @override
  State<ViewTracking> createState() => _ViewTracking();
}

class _ViewTracking extends State<ViewTracking> {
  final loc.Location location = loc.Location();

  @override
  void initState() {
    super.initState();
    _requestPermission();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Live Location Tracking')),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('jobs')
            .where('finished', isEqualTo: false) // ✅ solo trabajos activos
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final jobs = snapshot.data!.docs;

          return ListView.separated(
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];

              return ListTile(
                title: Text(
                  job['name_user'],
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Begin: ${job['begin']}"),
                    Text("End: ${job['end']}"),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => MapGoogle2(
                            id_email: job['email_user'],
                            name_user: job['name_user'],
                            uid: job['uid'],
                            lat1: job['latitude'],
                            lon1: job['longitude'],
                            lat2: job['latitude2'],
                            lon2: job['longitude2'],
                          ),
                        ));
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.directions),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => LiveTrackingMap2(
                            jobId: job.id, // ✅ ID del documento, no email
                            lat1: job['latitude'],
                            lon1: job['longitude'],
                            lat2: job['latitude2'],
                            lon2: job['longitude2'],
                          ),
                        ));
                      },
                    ),
                  ],
                ),
              );
            },
            separatorBuilder: (_, __) => Divider(),
          );
        },
      ),
    );
  }

  Future<void> _requestPermission() async {
    final status = await Permission.location.request();
    if (!status.isGranted) {
      if (status.isPermanentlyDenied) openAppSettings();
      return _requestPermission();
    }
  }
}