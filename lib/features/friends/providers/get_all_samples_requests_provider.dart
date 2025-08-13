import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sisters_trucking/core/constants/firebaes_collection_names.dart';
import 'package:sisters_trucking/core/constants/firebase_field_names.dart';
import 'package:sisters_trucking/features/auth/models/user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sisters_trucking/features/friends/providers/SamplesModel.dart';

final getAllSamplesProvider =
    StreamProvider.autoDispose<Iterable<SamplesModel>>((ref) {
  final controller = StreamController<Iterable<SamplesModel>>();

  final sub = FirebaseFirestore.instance
      .collection(FirebaseCollectionNames.samples)
      .snapshots()
      .listen((snapshot) {
    final posts = snapshot.docs.map(
      (postData) => SamplesModel.fromMap(
        postData.data(),
      ),
    );
    controller.sink.add(posts);
  });

  ref.onDispose(() {
    sub.cancel();
    controller.close();
  });

  return controller.stream;
});
