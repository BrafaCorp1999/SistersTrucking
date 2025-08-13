import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:sisters_trucking/core/screens/error_screen.dart';
import 'package:sisters_trucking/core/screens/loader.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/create_account_screee.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/create_account_screen2.dart';
import 'package:sisters_trucking/features/friends/user_model.dart';
//import '/screens/useradmin/nannies/create_account.dart';
import 'package:flutter/material.dart';
import 'package:sisters_trucking/features/maps/maps_google.dart';
import 'package:sisters_trucking/features/maps/maps_marker.dart';
import 'package:sisters_trucking/features/maps/maps_nominatim.dart';
//import 'manage_nannies_acc.dart';

class UserAccountsManagementScreen extends StatefulWidget {
  @override
  _UserAccountsManagementScreenState createState() =>
      _UserAccountsManagementScreenState();
}

class _UserAccountsManagementScreenState
    extends State<UserAccountsManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<UserModel> _nannies = [];
  List<UserModel> _filteredNannies = [];

  Future<List<UserModel>> fetchNannies() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance.collection('users').get();
      _filteredNannies =
          querySnapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
      debugPrint("users_count:" + _filteredNannies.length.toString());

      return _filteredNannies;
    } catch (e) {
      _filteredNannies = [];
      print('Error fetching nannies: $e');
    }
    return _filteredNannies;
  }

  void _filterNannies(String query) {
    List<UserModel> filteredNannies;
    if (query.isEmpty) {
      filteredNannies = _nannies;
    } else {
      filteredNannies = _nannies.where((nanny) {
        return nanny.nombre.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }

    setState(() {
      _filteredNannies = filteredNannies;
    });

    debugPrint("filter_count:" + filteredNannies.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Lista de Usuarios'),
          actions: <Widget>[
            IconButton(
              icon: Icon(Icons.add),
              onPressed: () {
                showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Tipo de Registro'),
                                        content:
                                            setupAlertDialoadContainer3()
                                      );
                                    });
              },
            ),
          ],
        ),
        body: FutureBuilder<List<UserModel>>(
            future: fetchNannies(),
            builder: (context, AsyncSnapshot<List<UserModel>> snapshot) {
              if (snapshot.hasData) {
                return Container(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: 'Buscar usuario',
                            suffixIcon: Icon(Icons.search),
                          ),
                          onChanged: (value) {
                            _filterNannies(value);
                          },
                        ),
                      ),
                      SizedBox(height: 20),
                      Expanded(
                        child: ListView.separated(
                          separatorBuilder: (context, index) => SizedBox(
                            height: 15,
                          ),
                          itemCount: _filteredNannies.length,
                          itemBuilder: (context, index) {
                            final user = _filteredNannies[index];
                            return ListTile(
  leading: CircleAvatar(
                                backgroundImage: NetworkImage(user
                                    .profilePictureUrl), // Use the nanny's profile picture URL
                              ),
  title: Text(user.nombre),
  
  trailing: Container(
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: user.role == 'driver' ? Colors.blue[100] : Colors.green[100],
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      user.role == 'driver' ? 'Driver' : 'Corp',
      style: TextStyle(
        color: user.role == 'driver' ? Colors.blue : Colors.green,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
  onTap: () {
                                showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Datos del Usuario'),
                                        content:
                                            setupAlertDialoadContainer2(user),
                                      );
                                    });
                              },
);
                          },
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return Center(
                  child: CircularProgressIndicator(),
                );
              }
            }));
  }

  Widget setupAlertDialoadContainer2(UserModel user) {
    return Container(
      height: 600,
      width: 600,
      child: Column(
        children: [
          SizedBox(
            height: 120,
            width: 120,
            child: CircleAvatar(
              radius: 10,
              child: Image.network(
                user.profilePictureUrl,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Text("Name:",style: TextStyle(fontSize: 12)),
              SizedBox(width: 8),
              Text(user.nombre, style: TextStyle(fontSize: 12)),
            ],
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Text("Email:",style: TextStyle(fontSize: 12)),
              SizedBox(width: 8),
              Text(user.email,style: TextStyle(fontSize: 12),),
            ],
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Text("Passowrd:", style: TextStyle(fontSize: 12)),
              SizedBox(width: 8),
              Text(user.password, style: TextStyle(fontSize: 12)),
            ],
          ),
          SizedBox(height: 20),
          user.role == "driver"
          ?
          Column(children: [
            
            Row(
            children: [
              Text("Company:",style: TextStyle(fontSize: 12)),
              SizedBox(width: 8),
              Text(user.corp,style: TextStyle(fontSize: 12)),
            ],
          ),
          SizedBox(height: 20),
          ],)
          
          : 
          SizedBox(height: 0,),
          
          Row(
            children: [
              Text("Finished Works:",style: TextStyle(fontSize: 12)),
              SizedBox(width: 8),
              Text("1",style: TextStyle(fontSize: 10)),
            ],
          ),
          SizedBox(height: 20),
          RoundButton(
              onPressed: () {
                
                Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context) => MapGoogle(id_email:user.email, name_user:user.nombre, uid: user.uid)));

              },
              label: "Add Job",
              CircularProgressIndicator: CircularProgressIndicator)
        ],
      ),
    );
  }

   Widget setupAlertDialoadContainer3() {
    return Container(
      height: 350,
      width: 600,
      child: Column(
        children: [
          SizedBox(height: 25),
          RoundButton(
              onPressed: () {

                  Navigator.of(context).pushNamed(
                        CreateAccountScreen2.routeName,
                      );
              },
              label: "Driver",
              CircularProgressIndicator: CircularProgressIndicator),
        
          SizedBox(height: 25),
          
          RoundButton(
              onPressed: () {

               Navigator.of(context).pushNamed(
                        CreateAccountScreen.routeName,
                      );

              },
              label: "Entity/Individual Form-W9",
              CircularProgressIndicator: CircularProgressIndicator)
        ],
      ),
    );
  }

  Widget setupAlertDialoadContainer(AsyncValue<Iterable<UserModel>> samplesList) {
    return Container(
      height: 400,
      width: 400,
      child: samplesList.when(
        data: (requests) {
          debugPrint("number_of_samples: " + requests.length.toString());
          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final sample = requests.elementAt(index);

              // return GestureDetector(
              //   onTap: () {
              //     QuickAlert.show(
              //         context: context,
              //         type: QuickAlertType.info,
              //         title: "Reaccionaste a esta publicación",
              //         text:
              //             "Elegiste un sample para reaccionar a la publicación de este usuario. La reacción lo podrá ver la persona al presionar el mismo botón de Musik-Me sobre su publicación",
              //         barrierDismissible: false);
              //   },
              //   child: SamplesTile2(
              //     sample: sample,
              //   ),
              // );
            },
          );
        },
        error: (error, stackTrace) {
          return SliverToBoxAdapter(
            child: ErrorScreen(error: error.toString()),
          );
        },
        loading: () {
          return const SliverToBoxAdapter(
            child: Loader(),
          );
        },
      ),
    );
  }
}
