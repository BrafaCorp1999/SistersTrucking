import 'package:sisters_trucking/core/constants/firebase_field_names.dart';
import 'package:flutter/foundation.dart' show immutable;

@immutable
class SamplesModel {
  final String id;
  final String url;

  const SamplesModel({
    required this.id,
    required this.url,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      FirebaseFieldNames.id: id,
      FirebaseFieldNames.url: url,
    };
  }

  factory SamplesModel.fromMap(Map<String, dynamic> map) {
    return SamplesModel(
      id: map[FirebaseFieldNames.id] as String,
      url: map[FirebaseFieldNames.url] as String,
    );
  }
}
