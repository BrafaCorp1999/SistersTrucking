import 'dart:async';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:open_route_service/open_route_service.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/admin_dashboard.dart';
import 'package:sisters_trucking/features/friends/jobs_model.dart';
import 'package:sisters_trucking/screen/registration_screen.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
//import 'package:user_location/user_location.dart';

class MapScreen extends StatefulWidget {
  final String id_email;
  final String name_user;
  final String uid;

  MapScreen({super.key, required this.id_email, required this.name_user, required this.uid});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late LatLng myPoint;
  bool isLoading = false;
  late String uid;
  late String id_user;
  late String name_user;
  late String id_email;

  @override
  void initState() {
    myPoint = defaultPoint;

    id_user = widget.id_email;
    id_email = widget.id_email;
    name_user = widget.name_user;
    uid = widget.uid;

    fetchJobs();
    super.initState();
  }

  final defaultPoint = LatLng(-8.923303951223144, 13.182696707942991);

  List listOfPoints = [];
  List<LatLng> points = [];
  List<Marker> markers = [];
  final _firestore = FirebaseFirestore.instance;
  List<Jobs> _filteredJobs = [];
  List<Jobs> _jobs = [];
  List<Jobs> finished = [];
  List<Jobs> ongoing = [];
  final StreamController<LatLng> markerlocationStream = StreamController();
  //late UserLocationOptions userLocationOptions;

  Future<List<Jobs>> fetchJobs() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance.collection('jobs').get();
      _filteredJobs =
          querySnapshot.docs.map((doc) => Jobs.fromFirestore(doc)).toList();
      debugPrint("jobs_count:" + _filteredJobs.length.toString());
      setState(() {});

      for (var job in _filteredJobs) {
        if (job.finished == true) {
          //categorizedNannies["Experta"]!.add(nanny);
          finished.add(job);
        } else {
          //categorizedNannies["Experta"]!.add(nanny);
          ongoing.add(job);
        }
      }
      debugPrint("jobs_count_2:" + ongoing.length.toString());

      return _filteredJobs;
    } catch (e) {
      _filteredJobs = [];
      print('Error fetching nannies: $e');
    }
    return _filteredJobs;
  }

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
                });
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
                  decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10)),
                  child: Center(
                    child: Text(
                      markers.isEmpty
                          ? "Para trazar una ruta coloca 2 marcadores"
                          : "Limpiar ruta",
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ),
                ),
              ),
            ),
          ),
          markers.length == 2
              ? Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 150,
                    child: FloatingActionButton(
                      backgroundColor: Colors.black,
                      onPressed: () {
                        updateJob(
                            markers[0].point.latitude,
                            markers[0].point.longitude,
                            markers[1].point.latitude,
                            markers[1].point.longitude);
                      },
                      child: const Text(
                        "Agregar Ruta",
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ),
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
    DateTime now = DateTime.now();
    String year = now.year.toString();
    String month = now.month.toString();
    String day = now.day.toString();

    String date = day+"/"+month+"/"+year;
    print("Current date: $year-$month-$day");

    List<LatLng> list_polyline = [
      LatLng(latitude, longitude),
      LatLng(latitude2, longitude2)
    ];
    int count_jobs;

    if (_filteredJobs.length == 0) {
      count_jobs = 1;
    } else {
      count_jobs = _filteredJobs.length + 1;
    }

    debugPrint("count_jobs_2: " + count_jobs.toString());

    await _firestore.collection("jobs").doc(id_email).set({
      'latitude': latitude,
      'longitude': longitude,
      'latitude2': latitude2,
      'longitude2': longitude2,
      'date': date,
      'finsished': false,
      'email_user': id_user,
      'name_user': name_user,
      'uid': uid,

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
