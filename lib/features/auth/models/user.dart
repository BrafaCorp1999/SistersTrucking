import 'package:sisters_trucking/core/constants/firebase_field_names.dart';
import 'package:flutter/foundation.dart' show immutable;

@immutable
class UserModel {
  final String fullName;
  //final String birthDay;
  //final String gender;
  final String email;
  final String password;
  final String profilePicUrl;
  final String uid;
  final String nickName;
  final List<String> friends;
  final List<String> sentRequests;
  final List<String> receivedRequests;

  const UserModel({
    required this.fullName,
    // required this.birthDay,
//required this.gender,
    required this.email,
    required this.password,
    required this.profilePicUrl,
    required this.uid,
    required this.nickName,
    required this.friends,
    required this.sentRequests,
    required this.receivedRequests,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      FirebaseFieldNames.fullName: fullName,
      //  FirebaseFieldNames.birthDay: birthDay,
      //   FirebaseFieldNames.gender: gender,
      FirebaseFieldNames.email: email,
      FirebaseFieldNames.password: password,
      FirebaseFieldNames.profilePicUrl: profilePicUrl,
      FirebaseFieldNames.uid: uid,
      FirebaseFieldNames.nickName: nickName,
      FirebaseFieldNames.friends: friends,
      FirebaseFieldNames.sentRequests: sentRequests,
      FirebaseFieldNames.receivedRequests: receivedRequests,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      fullName: map[FirebaseFieldNames.fullName] as String,
//birthDay:
//map[FirebaseFieldNames.birthDay] as String,
      //gender: map[FirebaseFieldNames.gender] as String,
      email: map[FirebaseFieldNames.email] as String,
      password: map[FirebaseFieldNames.password] as String,
      profilePicUrl: map[FirebaseFieldNames.profilePicUrl] as String,
      uid: map[FirebaseFieldNames.uid] as String,
      nickName: map[FirebaseFieldNames.nickName] as String,
      friends: List<String>.from((map[FirebaseFieldNames.friends] ?? [])),
      sentRequests:
          List<String>.from((map[FirebaseFieldNames.sentRequests] ?? [])),
      receivedRequests:
          List<String>.from((map[FirebaseFieldNames.receivedRequests] ?? [])),
    );
  }
}
