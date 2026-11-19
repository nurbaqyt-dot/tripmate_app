// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Trip _$TripFromJson(Map<String, dynamic> json) => Trip(
  id: json['id'] as String,
  title: json['title'] as String,
  country: json['country'] as String,
  city: json['city'] as String,
  startDate: DateTime.parse(json['startDate'] as String),
  endDate: DateTime.parse(json['endDate'] as String),
  budget: (json['budget'] as num).toDouble(),
  coverId: json['coverId'] as String,
  note: json['note'] as String?,
  packingItems:
      (json['packingItems'] as List<dynamic>?)
          ?.map((e) => PackingItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  places:
      (json['places'] as List<dynamic>?)
          ?.map((e) => Place.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$TripToJson(Trip instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'country': instance.country,
  'city': instance.city,
  'startDate': instance.startDate.toIso8601String(),
  'endDate': instance.endDate.toIso8601String(),
  'budget': instance.budget,
  'coverId': instance.coverId,
  'note': instance.note,
  'packingItems': instance.packingItems.map((e) => e.toJson()).toList(),
  'places': instance.places.map((e) => e.toJson()).toList(),
};
