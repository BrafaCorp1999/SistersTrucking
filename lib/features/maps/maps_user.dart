import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:open_route_service/open_route_service.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/admin_dashboard.dart';
import 'package:sisters_trucking/screen/registration_screen.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';

class MapScreen2 extends StatefulWidget {
  final String id_email;
  final double lat1;
  final double lon1;
  final double lat2;
  final double lon2;

  MapScreen2(
      {super.key,
      required this.id_email,
      required this.lat1,
      required this.lon1,
      required this.lat2,
      required this.lon2});

  @override
  State<MapScreen2> createState() => _MapScreen2State();
}

class _MapScreen2State extends State<MapScreen2> {
  bool isLoading = false;
  late String id_user;
  static double lati1 = 0;
  static double long1 = 0;
  static double lati2 = 0;
  static double long2 = 0;
  List<LatLng> points = [];

  @override
  void initState() {
    id_user = widget.id_email;
    lati1 = widget.lat1;
    long1 = widget.lon1;
    lati2 = widget.lat2;
    long2 = widget.lon2;

    debugPrint("latitud1: " + lati1.toString());
    debugPrint("longitud1: " + long1.toString());
    debugPrint("latitud2: " + lati2.toString());
    debugPrint("longitud2: " + long2.toString());

    LatLng route1 = LatLng(lati1, long1);
    LatLng route2 = LatLng(lati2, long2);

    getCoordinates(route1, route2);

    super.initState();
  }

  final defaultPoint = LatLng(-8.923303951223144, 13.182696707942991);

  List listOfPoints = [];

  List<Marker> markers = [];
  final _firestore = FirebaseFirestore.instance;

  Future<void> getCoordinates(LatLng lat1, LatLng lat2) async {
    setState(() {
      isLoading = true;
    });

    final OpenRouteService client = OpenRouteService(
      apiKey: '5b3ce3597851110001cf6248f06fdf2dd0954e088c591cb00febd12d',
    );

    final List<ORSCoordinate> routeCoordinates =
        await client.directionsRouteCoordsGet(
      startCoordinate:
          ORSCoordinate(latitude: lat1.latitude, longitude: lat1.longitude),
      endCoordinate:
          ORSCoordinate(latitude: lat2.latitude, longitude: lat2.longitude),
    );

    final List<LatLng> routePoints = routeCoordinates
        .map((coordinate) => LatLng(coordinate.latitude, coordinate.longitude))
        .toList();

    setState(() {
      points = routePoints;
      isLoading = false;
    });
  }

  final MapController mapController = MapController();

  void _handleTap(LatLng latLng) {
    setState(() {
      if (markers.length < 2) {
        markers.add(
          Marker(
            point: latLng,
            width: 80,
            height: 80,
            child: Draggable(
              feedback: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.location_on),
                color: Colors.black,
                iconSize: 45,
              ),
              onDragEnd: (details) {
                setState(() {
                  print(
                      "Latitude: ${latLng.latitude}, Longitude: ${latLng.longitude}");
                }
                );
              },
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.location_on),
                color: Colors.black,
                iconSize: 45,
              ),
            ),
          ),
        );
      }

      if (markers.length == 1) {
        double zoomLevel = 16.5;
        mapController.move(latLng, zoomLevel);
      }

      if (markers.length == 2) {
        // Adicionar um pequeno atraso antes de exibir o efeito de processo
        Future.delayed(const Duration(milliseconds: 500), () {
          setState(() {
            isLoading = true;
          });
        });

        getCoordinates(markers[0].point, markers[1].point);

        // Calcular a extensão (bounding box) que envolve os dois pontos marcados
        LatLngBounds bounds = LatLngBounds.fromPoints(
            markers.map((marker) => marker.point).toList());
        // Fazer um zoom out para que a extensão se ajuste à tela

        //mapController.move(7);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              minZoom: 16,
              onTap: (tapPosition, latLng) => _handleTap(latLng),
            ),
            children: [
              CurrentLocationLayer(
                alignPositionOnUpdate: AlignOnUpdate.once,
                alignDirectionOnUpdate: AlignOnUpdate.never,
                style: LocationMarkerStyle(
                  marker: const DefaultLocationMarker(
                    child: Icon(
                      Icons.navigation,
                      color: Colors.white,
                    ),
                  ),
                  markerSize: const Size(40, 40),
                  markerDirection: MarkerDirection.heading,
                ),
              ),
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'dev.fleaflet.flutter_map.example',
              ),
              MarkerLayer(
                markers: markers,
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: points,
                    color: Colors.black,
                    strokeWidth: 5,
                  ),
                ],
              ),
            ],
          ),
          Visibility(
            visible: isLoading,
            child: Container(
              color: Colors.black.withOpacity(0.5),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 20.0,
            left: MediaQuery.of(context).size.width / 2 - 110,
            child: Align(
              child: TextButton(
                onPressed: () {
                  if (markers.isEmpty) {
                    // Se os marcadores estiverem vazios
                    print('Marcar pontos no mapa');
                  } else {
                    setState(() {
                      markers = [];
                      points = [];
                    });
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(5),
                  width: 200,
                  height: 50,
                  // decoration: BoxDecoration(
                  //     color: Colors.transparent,
                  //     borderRadius: BorderRadius.circular(10)),
                  // child: Center(
                  //   child: Text(
                  //     markers.isEmpty
                  //         ? "Para trazar una ruta coloca 2 marcadores"
                  //         : "Limpiar ruta",
                  //     style: const TextStyle(color: Colors.white, fontSize: 15),
                  //   ),
                  // ),
                ),
              ),
            ),
          ),
          markers.length == 2
              ? Align(
                  alignment: Alignment.bottomCenter,
                  // child: Container(
                  //   width: 150,
                  //   child: FloatingActionButton(
                  //     backgroundColor: Colors.black,
                  //     onPressed: () {
                  //       updateJob(
                  //           markers[0].point.latitude,
                  //           markers[0].point.longitude,
                  //           markers[1].point.latitude,
                  //           markers[0].point.longitude);
                  //     },
                  //     child: const Text(
                  //       "Agregar Ruta",
                  //       style: TextStyle(color: Colors.white, fontSize: 14),
                  //     ),
                  //   ),
                  // ),
                )
              : Text("")
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const SizedBox(height: 10),
          FloatingActionButton(
            backgroundColor: Colors.black,
            onPressed: () {
              mapController.move(
                  mapController.camera.center, mapController.camera.zoom + 1);
            },
            child: const Icon(
              Icons.add,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            backgroundColor: Colors.black,
            onPressed: () {
              mapController.move(
                  mapController.camera.center, mapController.camera.zoom - 1);
            },
            child: const Icon(
              Icons.remove,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> updateJob(double latitude, double longitude, double latitude2,
      double longitude2) async {
    List<LatLng> list_polyline = [
      LatLng(latitude, longitude),
      LatLng(latitude2, longitude2)
    ];
    
   
    debugPrint("id_email: " + id_user);

    await _firestore
        .collection('users')
        .doc(id_user)
        .collection("jobs")
        .doc("job1")
        .set({
      'latitude': latitude,
      'longitude': longitude,
      'latitude2': latitude2,
      'longitude2': longitude2,
      'fecha': "16/12/2024",
      'finsished': false,
      //'list_markers': list_polyline,
    });

    QuickAlert.show(
        context: context,
        confirmBtnText: "OK",
        onConfirmBtnTap: () {
          Navigator.pop(context);
          Navigator.of(context).push(MaterialPageRoute(
              builder: (BuildContext context) => AdminDashboard()));
        },
        type: QuickAlertType.success,
        title: "Ruta Agregada",
        text:
            'La ruta que marcaste se asigno correctamente al usuario seleccionado. El usuario podrá ver la ruta en tiempo real y cuando ingrese en su sección "Mis Rutas"',
        barrierDismissible: false);
  }
}
