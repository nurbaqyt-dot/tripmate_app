import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/packing_item.dart';
import '../../domain/trip.dart';

/// Firestore access for signed-in trip data and checklist subcollections.
class FirestoreTripsRemoteDataSource {
  FirestoreTripsRemoteDataSource({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  bool get hasSignedInUser => _auth.currentUser != null;

  CollectionReference<Map<String, dynamic>> _tripCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('trips');

  Future<List<Trip>> loadTrips() async {
    final uid = _requireUid();
    final snapshots = await _tripCollection(uid).orderBy('startDate').get();
    final trips = <Trip>[];
    for (final document in snapshots.docs) {
      final items = await document.reference
          .collection('packingItems')
          .orderBy('position')
          .get();
      trips.add(
        Trip.fromJson({
          ...document.data(),
          'id': document.id,
          'packingItems': items.docs
              .map((item) => {...item.data(), 'id': item.id})
              .toList(),
        }),
      );
    }
    return trips;
  }

  Future<void> saveTrip(Trip trip) async {
    final uid = _requireUid();
    final tripRef = _tripCollection(uid).doc(trip.id);
    final oldItems = await tripRef.collection('packingItems').get();
    final tripData = trip.toJson()..remove('packingItems');
    final writes = <void Function(WriteBatch)>[
      (batch) => batch.set(tripRef, tripData, SetOptions(merge: true)),
    ];
    for (final item in oldItems.docs) {
      writes.add((batch) => batch.delete(item.reference));
    }
    for (final item in trip.packingItems) {
      final itemReference = tripRef.collection('packingItems').doc(item.id);
      final itemData = item.toJson();
      writes.add((batch) => batch.set(itemReference, itemData));
    }
    await _commitInChunks(writes);
  }

  Future<void> deleteTrip(String tripId) async {
    final tripRef = _tripCollection(_requireUid()).doc(tripId);
    final items = await tripRef.collection('packingItems').get();
    final writes = <void Function(WriteBatch)>[];
    for (final item in items.docs) {
      writes.add((batch) => batch.delete(item.reference));
    }
    writes.add((batch) => batch.delete(tripRef));
    await _commitInChunks(writes);
  }

  Future<void> replaceTrips(List<Trip> trips) async {
    final collection = _tripCollection(_requireUid());
    final currentTrips = await collection.get();
    final writes = <void Function(WriteBatch)>[];
    for (final document in currentTrips.docs) {
      final items = await document.reference.collection('packingItems').get();
      for (final item in items.docs) {
        writes.add((batch) => batch.delete(item.reference));
      }
      writes.add((batch) => batch.delete(document.reference));
    }
    for (final trip in trips) {
      final reference = collection.doc(trip.id);
      final data = trip.toJson()..remove('packingItems');
      writes.add((batch) => batch.set(reference, data));
      for (final PackingItem item in trip.packingItems) {
        final itemReference = reference.collection('packingItems').doc(item.id);
        final itemData = item.toJson();
        writes.add((batch) => batch.set(itemReference, itemData));
      }
    }
    await _commitInChunks(writes);
  }

  Future<void> _commitInChunks(List<void Function(WriteBatch)> writes) async {
    for (var start = 0; start < writes.length; start += 450) {
      final batch = _firestore.batch();
      final end = (start + 450).clamp(0, writes.length).toInt();
      for (final addWrite in writes.sublist(start, end)) {
        addWrite(batch);
      }
      await batch.commit();
    }
  }

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null)
      throw StateError('A Firebase account is required for cloud trips.');
    return uid;
  }
}
