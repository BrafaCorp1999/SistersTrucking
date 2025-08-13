import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:sisters_trucking/features/auth/presentation/screens/user_dashboard.dart';
import 'package:uuid/uuid.dart';
import 'package:workmanager/workmanager.dart';

class LiveTrackingMap2 extends StatefulWidget {
  final String jobId;
  final double lat1;
  final double lon1;
  final double lat2;
  final double lon2;

  const LiveTrackingMap2({
    super.key,
    required this.jobId,
    required this.lat1,
    required this.lon1,
    required this.lat2,
    required this.lon2,
  });

  @override
  _LiveTrackingMapState2 createState() => _LiveTrackingMapState2();
}

class _LiveTrackingMapState2 extends State<LiveTrackingMap2> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  StreamSubscription<Position>? positionStream;

  late LatLng _startPosition;
  late LatLng _endPosition;
  LatLng? _currentLocation;
  late String idJob;

  final String _apiKey = "AIzaSyDEGGdS4w1Hrl0eZgUhNd_ACTaanXOfPYE";
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
     idJob =widget.jobId;
    _startPosition = LatLng(widget.lat1, widget.lon1);
    _endPosition = LatLng(widget.lat2, widget.lon2);

    _getRoute();
    _listenToLocationStream();

      // Solo iniciar si no está registrado aún
    Workmanager().registerPeriodicTask(
    "job_tracking_${widget.jobId}", // ID único por usuario
    "locationBackgroundTask",
    frequency: Duration(minutes: 15),
    initialDelay: Duration(seconds: 10),
    inputData: {
      'userId': widget.jobId, // o widget.uid si prefieres
    },
    constraints: Constraints(
      networkType: NetworkType.connected,
    ),
  );

  }

  @override
  void dispose() {
    positionStream?.cancel();
    super.dispose();
  }

  void _listenToLocationStream() {
    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _updateFirestore(position);
        _setMarkers();
        _moveCamera();
      });
    });
  }

  void _updateFirestore(Position position) {
    FirebaseFirestore.instance.collection('jobs').doc(widget.jobId).update({
      'current_latitude': position.latitude,
      'current_longitude': position.longitude,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  void _setMarkers() {
    _markers.clear();

    _markers.add(Marker(
      markerId: const MarkerId("start"),
      position: _startPosition,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    ));

    _markers.add(Marker(
      markerId: const MarkerId("end"),
      position: _endPosition,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    ));

    if (_currentLocation != null) {
      _markers.add(Marker(
        markerId: const MarkerId("current"),
        position: _currentLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ));
    }
  }

  void _moveCamera() {
    if (_mapController != null && _currentLocation != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLng(_currentLocation!),
      );
    }
  }

  Future<void> _getRoute() async {
    final url = Uri.parse(
      "https://maps.googleapis.com/maps/api/directions/json?"
      "origin=${_startPosition.latitude},${_startPosition.longitude}"
      "&destination=${_endPosition.latitude},${_endPosition.longitude}"
      "&key=$_apiKey",
    );

    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (data["status"] == "OK") {
      final points = data["routes"][0]["overview_polyline"]["points"];
      final routePoints = _decodePolyline(points);

      setState(() {
        _polylines.add(Polyline(
          polylineId: const PolylineId("route"),
          points: routePoints,
          color: Colors.blue,
          width: 5,
        ));
      });
    } else {
      debugPrint("Error getting route: ${data["status"]}");
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> polylineCoordinates = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int shift = 0, result = 0;
      int byte;
      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1F) << shift;
        shift += 5;
      } while (byte >= 0x20);
      int deltaLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += deltaLat;

      shift = 0;
      result = 0;
      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1F) << shift;
        shift += 5;
      } while (byte >= 0x20);
      int deltaLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += deltaLng;

      polylineCoordinates.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return polylineCoordinates;
  }

  @override
  Widget build(BuildContext context) {
    if (_currentLocation == null) {
      return Scaffold(
        appBar: AppBar(title: Text("Tracking Job")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Tracking Job"),
      actions: [
         
            TextButton(
              child: Text("Finish Job",style: TextStyle(color: Color.fromARGB(255, 224, 192, 9), fontSize: 16,),),
              onPressed: _finishJob
              
               ),
          
        ],),
      
      body: GoogleMap(
        initialCameraPosition:
            CameraPosition(target: _currentLocation!, zoom: 15),
        markers: _markers,
        polylines: _polylines,
        myLocationEnabled: true,
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
      ),
    );
  }

  
  _finishJob() async{

    await _firestore.collection("jobs").doc(idJob).update({

      "finished": true,
      
    });

    Fluttertoast.showToast(msg: "Finalizaste tu trabajo asignado");

    Navigator.of(context).push(MaterialPageRoute(builder: (context) => UserDashboard()));
}
}