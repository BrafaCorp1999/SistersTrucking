import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart' as loc;
import 'package:permission_handler/permission_handler.dart';

class MyMap extends StatefulWidget {
  final String user_id;

  final double lat1;
  final double lon1;
  final double lat2;
  final double lon2;
  final double currentLocationLat;
  final double currentLocationLon;

  MyMap(this.user_id, this.lat1, this.lon1, this.lat2, this.lon2,
      this.currentLocationLat, this.currentLocationLon);
  @override
  _MyMapState createState() => _MyMapState();
}

class _MyMapState extends State<MyMap> {
  final loc.Location location = loc.Location();
  late GoogleMapController _controller;
  bool _added = false;
  double latitude1 = 0;
  double longitude1 = 0;
  double latitude2 = 0;
  double longitude2 = 0;
  double currentLocationLat = 0;
  double currentLocationLon = 0;
  Set<Polyline> _polylines = {};
  late LatLng _startPoint;
  late LatLng _endPoint;
  late LatLng _myLocation;
  late String user_id;

  StreamSubscription<loc.LocationData>? _locationSubscription;

  @override
  void initState() {
    latitude1 = widget.lat1;
    longitude1 = widget.lon1;
    latitude2 = widget.lat2;
    longitude2 = widget.lon2;
    currentLocationLat = widget.currentLocationLat;
    currentLocationLon = widget.currentLocationLon;
    user_id = widget.user_id;
    _startPoint = LatLng(latitude1, longitude1);
    _endPoint = LatLng(latitude2, longitude2);
    _myLocation = LatLng(currentLocationLat, currentLocationLon);

    _polylines.add(
      Polyline(
        polylineId: PolylineId('Route'),
        color: Colors.blue,
        width: 5,
        points: [_startPoint, _endPoint],
      ),
    );

    //_getLocation();
    debugPrint("current_lat1: " + currentLocationLat.toString());
    debugPrint("current_lon1: " + currentLocationLon.toString());

    //_listenLocation();
    setState(() {});

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: FutureBuilder(
            future: _listenLocation(),
            builder: (context, snapshot) {
              return StreamBuilder(
                stream:
                    FirebaseFirestore.instance.collection('jobs').snapshots(),
                builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                  if (_added) {
                    mymap(snapshot);
                  }
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }
                  return GoogleMap(
                    mapType: MapType.normal,
                    markers: {
                      Marker(
                          position: LatLng(latitude1, longitude1),
                          markerId: MarkerId('Source'),
                          icon: BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueMagenta)),
                      Marker(
                          position: LatLng(latitude2, longitude2),
                          markerId: MarkerId('Destination'),
                          icon: BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueMagenta)),
                      Marker(
                          position: LatLng(currentLocationLat, currentLocationLon),
                          markerId: MarkerId('My Location'),
                          icon: BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueCyan)),
                    },
                    polylines: _polylines,
                    initialCameraPosition: CameraPosition(
                        target: LatLng(
                          snapshot.data!.docs.singleWhere((element) =>
                              element.id == widget.user_id)['latitude'],
                          snapshot.data!.docs.singleWhere((element) =>
                              element.id == widget.user_id)['longitude'],
                        ),
                        zoom: 15.47),
                    onMapCreated: (GoogleMapController controller) async {
                      setState(() {
                        _controller = controller;
                        _added = true;
                      });
                    },
                  );
                },
              );
            }));
  }

  Future<void> mymap(AsyncSnapshot<QuerySnapshot> snapshot) async {
    await _controller
        .animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
            target: LatLng(
              snapshot.data!.docs.singleWhere(
                  (element) => element.id == widget.user_id)['latitude'],
              snapshot.data!.docs.singleWhere(
                  (element) => element.id == widget.user_id)['longitude'],
            ),
            zoom: 17)));
  }

  _getLocation() async {
    try {
      final loc.LocationData _locationResult = await location.getLocation();
      await FirebaseFirestore.instance.collection('jobs').doc(user_id).set({
        'current_latitude': _locationResult.latitude,
        'current_longitude': _locationResult.longitude,
      }, SetOptions(merge: true));
    } catch (e) {
      print(e);
    }
  }

  Future<void> _listenLocation() async {
    _locationSubscription = location.onLocationChanged.handleError((onError) {
      print(onError);
      _locationSubscription?.cancel();
      setState(() {
        _locationSubscription = null;
      });
    }).listen((loc.LocationData currentlocation) async {
      currentLocationLat = currentlocation.latitude!;
      currentLocationLon = currentlocation.longitude!;
      await FirebaseFirestore.instance.collection('jobs').doc(user_id).set({
        'current_latitude': currentlocation.latitude,
        'current_longitude': currentlocation.longitude,
      }, SetOptions(merge: true));
    });
  }

  _stopListening() {
    _locationSubscription?.cancel();
    setState(() {
      _locationSubscription = null;
    });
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
