import 'package:cloud_firestore/cloud_firestore.dart';

class Jobs {
  final String jobId; // <- este será doc.id
  final String begin;
  final String end;
  final double current_latitude;
  final double current_longitude;
  final double latitude;
  final double longitude;
  final double latitude2;
  final double longitude2; 
  final bool finished; 
  final String date;
  final String email_user;
  final String name_user;

  Jobs({
    required this.jobId,
    required this.begin,
    required this.end,
    required this.current_latitude,
    required this.current_longitude,
    required this.latitude,
    required this.longitude,
    required this.latitude2,
    required this.longitude2, 
    required this.finished,
    required this.date,
    required this.email_user,
    required this.name_user,
  });

  factory Jobs.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Jobs(
      jobId: doc.id, // ✅ este es el único ID que necesitas
      begin: data['begin'] ?? '',
      end: data['end'] ?? '',
      current_latitude: data['current_latitude'] ?? 0,
      current_longitude: data['current_longitude'] ?? 0,
      latitude: (data['latitude'] ?? 0),
      longitude: (data['longitude'] ?? 0),
      latitude2: (data['latitude2'] ?? 0),
      longitude2: (data['longitude2'] ?? 0),
      finished: data['finished'] ?? false, 
      date: data['date'] ?? '',
      name_user: data['name_user'] ?? '',
      email_user: data['email_user'] ?? '',
    );
  }
}