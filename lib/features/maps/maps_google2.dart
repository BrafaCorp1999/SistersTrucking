import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class MapGoogle2 extends StatefulWidget {
  final String id_email;
  final String name_user;
  final String uid;
  final double lat1;
  final double lon1;
  final double lat2;
  final double lon2;

  const MapGoogle2({
    Key? key,
    required this.id_email,
    required this.name_user,
    required this.uid,
    required this.lat1,
    required this.lon1,
    required this.lat2,
    required this.lon2,
  }) : super(key: key);

  @override
  State<MapGoogle2> createState() => _MapGoogle2State();
}

class _MapGoogle2State extends State<MapGoogle2> {
  GoogleMapController? _mapController;
  LatLng? _startMarker;
  LatLng? _endMarker;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startMarker = LatLng(widget.lat1, widget.lon1);
    _endMarker = LatLng(widget.lat2, widget.lon2);
    _setInitialMarkers();
    _drawRoute();
  }

  void _setInitialMarkers() {
    _markers.clear();
    _markers.add(Marker(
      markerId: MarkerId('start'),
      position: _startMarker!,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    ));
    _markers.add(Marker(
      markerId: MarkerId('end'),
      position: _endMarker!,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    ));
  }

  void _onMapTap(LatLng position) {
    setState(() {
      if (_startMarker == null || (_startMarker != null && _endMarker != null)) {
        _startMarker = position;
        _endMarker = null;
        _markers.clear();
        _markers.add(Marker(
          markerId: MarkerId('start'),
          position: _startMarker!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ));
        _polylines.clear();
      } else if (_endMarker == null) {
        _endMarker = position;
        _markers.add(Marker(
          markerId: MarkerId('end'),
          position: _endMarker!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ));
        _drawRoute();
      }
    });
  }

  Future<void> _drawRoute() async {
    if (_startMarker == null || _endMarker == null) return;

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/directions/json?origin=${_startMarker!.latitude},${_startMarker!.longitude}&destination=${_endMarker!.latitude},${_endMarker!.longitude}&key=AIzaSyDEGGdS4w1Hrl0eZgUhNd_ACTaanXOfPYE',
    );

    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (data['status'] == 'OK') {
      final points = _decodePolyline(data['routes'][0]['overview_polyline']['points']);

      setState(() {
        _polylines.clear();
        _polylines.add(Polyline(
          polylineId: PolylineId('route'),
          points: points,
          color: Colors.blue,
          width: 5,
        ));
      });
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> polyline = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      polyline.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return polyline;
  }

  Future<void> _saveChanges() async {
    if (_startMarker == null || _endMarker == null) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('jobs')
          .doc(widget.uid)
          .update({
        'latitude': _startMarker!.latitude,
        'longitude': _startMarker!.longitude,
        'latitude2': _endMarker!.latitude,
        'longitude2': _endMarker!.longitude,
        // Puedes actualizar begin/end si usas geocoding
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Ruta actualizada exitosamente."),
        backgroundColor: Colors.green,
      ));

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Error al guardar los cambios."),
        backgroundColor: Colors.red,
      ));
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Editar Ruta: ${widget.name_user}"),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _isLoading ? null : _saveChanges,
          )
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _startMarker ?? LatLng(0, 0),
          zoom: 14,
        ),
        onMapCreated: (controller) => _mapController = controller,
        onTap: _onMapTap,
        markers: _markers,
        polylines: _polylines,
      ),
    );
  }
}
