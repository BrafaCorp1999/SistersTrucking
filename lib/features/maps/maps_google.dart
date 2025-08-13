import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/core/widgets/round_button2.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/admin_dashboard.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/user_dashboard.dart';
import 'package:sisters_trucking/features/friends/presentation/screens/user_list.dart';
import 'package:uuid/uuid.dart';

class MapGoogle extends StatefulWidget {
  final String id_email;
  final String name_user;
  final String uid;

  const MapGoogle({
    super.key,
    required this.id_email,
    required this.name_user,
    required this.uid,
  });

  @override
  State<MapGoogle> createState() => _MapGoogleState();
}

class _MapGoogleState extends State<MapGoogle> {
  GoogleMapController? mapController;

  LatLng? _startPoint;
  LatLng? _endPoint;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  List<String> name_locations = [];
  List<String> locations = [];
  List<LatLng> ubication = [];

  final String _apiKey = "AIzaSyDEGGdS4w1Hrl0eZgUhNd_ACTaanXOfPYE"; // Reemplázala si no lo hiciste aún
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ADD JOB"),
        actions: [
          if (_startPoint != null && _endPoint != null)
            TextButton(
              child: Text("Add Job",style: TextStyle(color: Color.fromARGB(255, 224, 192, 9), fontSize: 16,),),
              onPressed: _showDialog
              
               ),
          
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: GooglePlaceAutoCompleteTextField(
              inputDecoration: InputDecoration(
                hintText: _startPoint == null ? "Buscar punto Inicio..." : "Buscar punto Final...",
              ),
              textEditingController: TextEditingController(),
              googleAPIKey: _apiKey,
              debounceTime: 800,
              isLatLngRequired: false,
              getPlaceDetailWithLatLng: (prediction) async {
                _handleSearch(prediction.description ?? "");
              },
              itemClick: (prediction) {
                _handleSearch(prediction.description ?? "");
              },
            ),
          ),
          Expanded(
            child: GoogleMap(
              initialCameraPosition:
                  CameraPosition(target: LatLng(34.05223, -118.24368), zoom: 14),
              markers: _markers,
              polylines: _polylines,
              onTap: _handleTap,
              onMapCreated: (controller) => mapController = controller,
            ),
          ),
        ],
      ),
    );
  }

  void _handleTap(LatLng position) {
    setState(() {
      if (_startPoint == null) {
        _startPoint = position;
        name_locations.add("Punto de inicio manual");
        ubication.add(position);
        _markers.add(_createMarker("start", position));
      } else if (_endPoint == null) {
        _endPoint = position;
        name_locations.add("Punto de fin manual");
        ubication.add(position);
        _markers.add(_createMarker("end", position));
        _drawRoute();
      }
    });
  }

  Marker _createMarker(String id, LatLng position) {
    return Marker(
      markerId: MarkerId(id),
      position: position,
      draggable: true,
      icon: BitmapDescriptor.defaultMarkerWithHue(
        id == "start" ? BitmapDescriptor.hueBlue : BitmapDescriptor.hueRed,
      ),
      onDragEnd: (newPos) {
        setState(() {
          if (id == "start") _startPoint = newPos;
          if (id == "end") _endPoint = newPos;
          _drawRoute();
        });
      },
    );
  }

  Future<void> _handleSearch(String placeName) async {
    List<Location> locations = await locationFromAddress(placeName);
    if (locations.isEmpty) return;

    LatLng position = LatLng(locations[0].latitude, locations[0].longitude);
    mapController?.animateCamera(CameraUpdate.newLatLng(position));

    setState(() {
      if (_startPoint == null) {
        _startPoint = position;
        name_locations.add(placeName);
        ubication.add(position);
        _markers.add(_createMarker("start", position));
      } else if (_endPoint == null) {
        _endPoint = position;
        name_locations.add(placeName);
        ubication.add(position);
        _markers.add(_createMarker("end", position));
        _drawRoute();
      }
    });
  }

  Future<void> _drawRoute() async {
    if (_startPoint == null || _endPoint == null) return;

    final url = Uri.parse(
      "https://maps.googleapis.com/maps/api/directions/json?origin=${_startPoint!.latitude},${_startPoint!.longitude}&destination=${_endPoint!.latitude},${_endPoint!.longitude}&key=$_apiKey",
    );

    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (data["status"] == "OK") {
      List<LatLng> points = _decodePolyline(data["routes"][0]["overview_polyline"]["points"]);
      setState(() {
        _polylines.clear();
        _polylines.add(Polyline(
          polylineId: PolylineId("route"),
          points: points,
          color: Colors.blue,
          width: 5,
        ));
      });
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

      polylineCoordinates.add(LatLng(lat / 1e5, lng / 1e5));
    }

    return polylineCoordinates;
  }

  void _showDialog(){
    showDialog( 
              context: context,
              builder: (BuildContext context){
                return AlertDialog(
                  title: Text("Confirm Job"),
                  content: setupAlertDialoadContainer2(),
                );
              });
              
  }

  void _confirmAndSaveJob(String date) async {
    if (_startPoint == null || _endPoint == null) return;

    final jobId = const Uuid().v4();

    await _firestore.collection("jobs").doc(jobId).set({
      "jobId": jobId,
      "email_user": widget.id_email,
      "name_user": widget.name_user,
      "uid": widget.uid,
      "begin": name_locations[0],
      "end": name_locations[1],
      "latitude": _startPoint!.latitude,
      "longitude": _startPoint!.longitude,
      "latitude2": _endPoint!.latitude,
      "longitude2": _endPoint!.longitude,
      "current_latitude": _startPoint!.latitude,
      "current_longitude": _startPoint!.longitude,
      "finished": false,
      "date": date,
      "timestamp": FieldValue.serverTimestamp(),
    });

    Fluttertoast.showToast(msg: "Trabajo/Ticket asignado correctamente");

    Navigator.of(context).push(MaterialPageRoute(builder: (context) => AdminDashboard()));
  }

  Widget setupAlertDialoadContainer2() {
    
    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE M/d/yy').format(now);
    final formattedTime = DateFormat('h:mm a').format(now);

    return Container(
      height: 600,
      width: 600,
      child: Column(children: [    
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Customer: LCS"),
          ],
        ),
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Use: Century Ticket"),
          ],
        ),
        SizedBox(height: 10),
        Text(
          "Price:",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
        SizedBox(height: 5),
        Text("\$" "180 por viaje"),
        SizedBox(height: 10),
        Text(
          "Date:",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        SizedBox(height: 5),
        Text(formattedDate),
        SizedBox(height: 10),
        Text(
          "Hour:",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        SizedBox(height: 5),
        Text(formattedTime),
        SizedBox(height: 10),
        Text(
          "Begin:",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        SizedBox(height: 5),
        Text(name_locations[0]),
        SizedBox(height: 10),
        Text(
          "End:",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        SizedBox(height: 5),
        Text(name_locations[1]),
        SizedBox(height: 5),
        RoundButton(
            onPressed: () {
              _confirmAndSaveJob(formattedDate);
            },
            label: "CONFIRM",
            CircularProgressIndicator: CircularProgressIndicator),
        SizedBox(height: 10),
        RoundButton2(
            onPressed: () {
              //eliminar los lists de ubicación y nombres
              name_locations = [];
              locations = [];
              Navigator.pop(context);
            },
            label: "CANCEL",
            CircularProgressIndicator: CircularProgressIndicator),
      ]),
    );
  }
}