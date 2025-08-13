import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart' as loc;
import 'package:permission_handler/permission_handler.dart';
import 'package:sisters_trucking/core/constants/constants.dart';
import 'package:sisters_trucking/core/constants/constants2.dart';

class OrderTrakingPage extends StatefulWidget {
  const OrderTrakingPage({Key? key}) : super(key: key);

  @override
  State<OrderTrakingPage> createState() => OrderTrackingPageState();
}

class OrderTrackingPageState extends State<OrderTrakingPage> {
  final Completer<GoogleMapController> _controller = Completer();
  String google_api_key = "AIzaSyDEGGdS4w1Hrl0eZgUhNd_ACTaanXOfPYE";
  static const LatLng sourceLocation = LatLng(37.33500926, -122.03272188);
  static const LatLng destination = LatLng(37.33429383, -122.06600055);
  List<LatLng> polylineCoordinates = [];
  //LocationData? currentLocation;

  BitmapDescriptor sourceIcon = BitmapDescriptor.defaultMarker;
  BitmapDescriptor destinationIcon = BitmapDescriptor.defaultMarker;
  BitmapDescriptor currentLocationIcon = BitmapDescriptor.defaultMarker;

  final loc.Location location = loc.Location();
  
  StreamSubscription<loc.LocationData>? _locationSubscription;

  // Future<void> getCurrentLocation() async {

  //   Location location = Location();

  //   location.getLocation().then((location) {
  //     currentLocation = location;
  //   });

  //   GoogleMapController googleMapController = await _controller.future;

  //   location.onLocationChanged.listen((newLoc) {
  //     currentLocation = newLoc;

  //     googleMapController.animateCamera(CameraUpdate.newCameraPosition(
  //         CameraPosition(
  //             zoom: 13.5,
  //             target: LatLng(newLoc.latitude!, newLoc.longitude!))));

  //     setState(() {});
  //   });
  // }

  void getPolyPoint() async {
    PolylinePoints polylinePoints = PolylinePoints();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
        googleApiKey: google_api_key,
        request: PolylineRequest(
            origin:
                PointLatLng(sourceLocation.latitude, sourceLocation.longitude),
            destination:
                PointLatLng(destination.latitude, destination.longitude),
            mode: TravelMode.driving));

    if (result.points.isNotEmpty) {
      result.points.forEach((PointLatLng point) =>
          polylineCoordinates.add(LatLng(point.latitude, point.longitude)));

      setState(() {});
    }
  }

  void setCustmMarkerIcon() {
    BitmapDescriptor.asset(ImageConfiguration.empty, "assests/current.png").then((icon) {
      sourceIcon = icon;
    });
    BitmapDescriptor.asset(ImageConfiguration.empty, "assests/meta.png").then((icon) {
      destinationIcon = icon;
    });
      BitmapDescriptor.asset(ImageConfiguration.empty, "assests/current.png").then((icon) {
      currentLocationIcon = icon;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    _requestPermission();

    //getCurrentLocation();
    //setCustmMarkerIcon();
    getPolyPoint();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build

    return Scaffold(
        appBar: AppBar(
          title: const Text(
            "Live Trucking",
            style: TextStyle(color: Colors.black, fontSize: 16),
          ),
        ),
        body: 
       
            GoogleMap(
                initialCameraPosition: CameraPosition(
                    target: LatLng(sourceLocation.latitude,
                        sourceLocation.longitude),
                    zoom: 13.5),
                polylines: {

                  Polyline(
                      polylineId: PolylineId("route"),
                      points: polylineCoordinates,
                      color: primaryColor,
                      width: 4),

                },
                markers: {
                  // Marker(
                  //     markerId: MarkerId("currentLocation"),
                  //     icon: currentLocationIcon,
                  //     position: LatLng(currentLocation!.latitude!,
                  //         currentLocation!.longitude!)),
                  Marker(
                      markerId: MarkerId("source"), position: sourceLocation),
                  Marker(
                      markerId: MarkerId("destination"), position: destination),
                },
                onMapCreated: (mapController) {
                  _controller.complete(mapController);
                },
              ));
  }

    _getLocation() async {
    try {
      final loc.LocationData _locationResult = await location.getLocation();
      await FirebaseFirestore.instance.collection('location').doc('user1').set({
        'latitude': _locationResult.latitude,
        'longitude': _locationResult.longitude,
        'name': 'john'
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
      await FirebaseFirestore.instance.collection('location').doc('user1').set({
        'latitude': currentlocation.latitude,
        'longitude': currentlocation.longitude,
        'name': 'john'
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
