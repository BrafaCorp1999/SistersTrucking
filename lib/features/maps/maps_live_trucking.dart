import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LiveTrackingMap extends StatefulWidget {
  final String id_email;
  final double lat1;
  final double lon1;
  final double lat2;
  final double lon2;

  LiveTrackingMap(
      {super.key,
      required this.id_email,
      required this.lat1,
      required this.lon1,
      required this.lat2,
      required this.lon2});

  @override
  _LiveTrackingMapState createState() => _LiveTrackingMapState();
}

class _LiveTrackingMapState extends State<LiveTrackingMap> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  Timer? _locationTimer;

  late String id_user;
  static double lati1 = 0;
  static double long1 = 0;
  static double lati2 = 0;
  static double long2 = 0;

  // Posiciones iniciales
  LatLng _startPosition = LatLng(37.7749, -122.4194); // San Francisco
  LatLng _endPosition = LatLng(34.0522, -118.2437); // Los Ángeles
  LatLng? _currentLocation; // Ubicación en tiempo real

  final String _apiKey = "AIzaSyDEGGdS4w1Hrl0eZgUhNd_ACTaanXOfPYE";

  @override
  void initState() {
    super.initState();

    id_user = widget.id_email;
    lati1 = widget.lat1;
    long1 = widget.lon1;
    lati2 = widget.lat2;
    long2 = widget.lon2;

    debugPrint("latitud1: " + lati1.toString());
    debugPrint("longitud1: " + long1.toString());
    debugPrint("latitud2: " + lati2.toString());
    debugPrint("longitud2: " + long2.toString());

    _startPosition = LatLng(lati1, long1);
    _endPosition = LatLng(lati2, long2);

    _determinePosition();
    _listenLocation();
    _setMarkers();
    _getRoute();

    // 🔹 Actualizar cada 5 segundos automáticamente
    _locationTimer = Timer.periodic(Duration(seconds: 5), (timer) {
      _listenLocation();
    });
  }

  // 🛑 Cancelar Timer al cerrar la pantalla
  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  // 🔹 Obtener ubicación del usuario (GPS)
  Future<void> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("Ubicación deshabilitada");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print("Permiso denegado");
        return;
      }
    }

    // Position position = await Geolocator.getCurrentPosition();
    // setState(() {
    //   _currentLocation = LatLng(position.latitude, position.longitude);
    //   _setMarkers(); // Agregar marker de ubicación actual
    // });
  }

  // 🔹 Actualizar la ubicación del usuario en tiempo real
  void _listenLocation() async {
    FirebaseFirestore.instance
        .collection('jobs')
        .doc(id_user)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        double lat = snapshot['current_latitude'];
        double lng = snapshot['current_longitude'];

        setState(() {
          _currentLocation = LatLng(lat, lng);
          _setMarkers();
        });
      }
    });
  }

  // 🔹 Crear Markers (Inicio, Destino y Ubicación Actual)
  void _setMarkers() {
    _markers.clear();

    // Marcador de inicio
    _markers.add(Marker(
      markerId: MarkerId("start"),
      position: _startPosition,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    ));

    // Marcador de destino
    _markers.add(Marker(
      markerId: MarkerId("end"),
      position: _endPosition,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
    ));

    // Marcador de ubicación actual
    if (_currentLocation != null) {
      _markers.add(Marker(
        markerId: MarkerId("current"),
        position: _currentLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ));
    }
  }

  // 🔹 Obtener la Ruta desde Google Directions API
  Future<void> _getRoute() async {
    final url = Uri.parse(
        "https://maps.googleapis.com/maps/api/directions/json?origin=${_startPosition.latitude},${_startPosition.longitude}&destination=${_endPosition.latitude},${_endPosition.longitude}&key=$_apiKey");

    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (data["status"] == "OK") {
      List<LatLng> routePoints = [];
      var steps = data["routes"][0]["overview_polyline"]["points"];
      routePoints = _decodePolyline(steps);

      setState(() {
        _polylines.add(Polyline(
          polylineId: PolylineId("route"),
          points: routePoints,
          color: Colors.blue,
          width: 5,
        ));

        debugPrint("route_markers_lat: " + routePoints[0].latitude.toString());
        debugPrint("route_markers_lon: " + routePoints[0].longitude.toString());
        debugPrint("route_markers_lat2: " + routePoints[1].latitude.toString());
        debugPrint(
            "route_markers_lon2 : " + routePoints[1].longitude.toString());
      });
    }
  }

  // 🔹 Decodificar la Polilínea de Google Directions API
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
    return Scaffold(
      appBar: AppBar(title: Text("GPS Live Tracking")),
      body: GoogleMap(
        initialCameraPosition:
            CameraPosition(target: _currentLocation!, zoom: 15),
        markers: _markers,
        polylines: _polylines,
        myLocationEnabled: true, // Habilitar ubicación en el mapa
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
      ),
    );
  }
}
