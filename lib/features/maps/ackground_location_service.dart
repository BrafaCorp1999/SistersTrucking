import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:workmanager/workmanager.dart';

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final userId = inputData?['userId'];
    if (userId == null) return Future.value(false);

    final position = await Geolocator.getCurrentPosition();
    await FirebaseFirestore.instance
        .collection('jobs')
        .where('uid', isEqualTo: userId)
        .where('finished', isEqualTo: false)
        .get()
        .then((query) {
      for (var doc in query.docs) {
        doc.reference.update({
          'current_latitude': position.latitude,
          'current_longitude': position.longitude,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
    });

    return Future.value(true);
  });
}