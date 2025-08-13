import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String password;
  final String nombre;
  final String role;
  final String corp; 
  final int age;
  final String profilePictureUrl;
  final String entity_individual;
  final String business;
  final String tax;
  final String address;
  final String city_state_zip;
  final String nit_social;



  UserModel({
    required this.uid,
    required this.email,
    required this.password,
    required this.nombre,
    required this.address,
    required this.age,
    required this.profilePictureUrl,
    required this.entity_individual,
    required this.business,
    required this.role,
    required this.corp,
    required this.tax,
    required this.city_state_zip,
    required this.nit_social

  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return UserModel(
      uid: doc.id,
      email: data['correo'] ?? '',
      password: data['password'] ?? '',
      nombre: data['nombre'] ?? '',
      role: data['role'] ?? '',
      corp: data['corp'] ?? '',
      address: data['direccion_hogar'] ?? '',
      age: data['edad'] ?? 0,
      profilePictureUrl: data['url_foto_perfil'] ?? '',
      entity_individual: data['entity_individual'] ?? '',
      business: data['business'] ?? '',
      tax: data['tax'] ?? '',
      city_state_zip: data['city_state_zip'] ?? '',
      nit_social: data['nit_social'] ?? '',

    );
  }
}
