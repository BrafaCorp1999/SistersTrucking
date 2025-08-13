import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class MapsNominatim extends StatefulWidget {

  final String id_email;
  final String name_user;
  final String uid;

  MapsNominatim({super.key, required this.id_email, required this.name_user, required this.uid});

  @override
  _MapNominatimState createState() => _MapNominatimState();
}

  

class _MapNominatimState extends State<MapsNominatim> {

  late LatLng myPoint;
  bool isLoading = false;
  late String uid;
  late String id_user;
  late String name_user;
  late String id_email;


  @override
  void initState() {
    //myPoint = defaultPoint;

    id_user = widget.id_email;
    id_email = widget.id_email;
    name_user = widget.name_user;
    uid = widget.uid;

    //fetchJobs();
    super.initState();
  }

  LatLng? _searchedLocation;
  final TextEditingController _searchController = TextEditingController();

  Future<void> _searchLocation() async {
    final query = _searchController.text;
    if (query.isEmpty) return;

    final url = Uri.parse("https://nominatim.openstreetmap.org/search?format=json&q=$query");
    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (data.isNotEmpty) {
      setState(() {
        _searchedLocation = LatLng(
          double.parse(data[0]['lat']),
          double.parse(data[0]['lon']),
        );

      debugPrint("current_latitude: "+(double.parse(data[0]['lat'])).toString());
      debugPrint("current_longitude: "+(double.parse(data[0]['lon'])).toString());

      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Search Location")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: "Search Location",
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: _searchLocation,
                ),
              ),
            ),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(37.7749, -122.4194),
                initialZoom: 10.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                  //subdomains: ['a', 'b', 'c'],
                ),
                if (_searchedLocation != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _searchedLocation!,
                        child:  Icon(Icons.location_on, color: Colors.red, size: 40),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}