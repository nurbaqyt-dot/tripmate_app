// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'packing_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PackingItem _$PackingItemFromJson(Map<String, dynamic> json) => _PackingItem(
  id: json['id'] as String,
  title: json['title'] as String,
  category: $enumDecode(_$PackingCategoryEnumMap, json['category']),
  isDone: json['isDone'] as bool,
  position: (json['position'] as num).toInt(),
);

Map<String, dynamic> _$PackingItemToJson(_PackingItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'category': _$PackingCategoryEnumMap[instance.category]!,
      'isDone': instance.isDone,
      'position': instance.position,
    };

const _$PackingCategoryEnumMap = {
  PackingCategory.clothing: 'clothing',
  PackingCategory.documents: 'documents',
  PackingCategory.electronics: 'electronics',
  PackingCategory.toiletries: 'toiletries',
  PackingCategory.other: 'other',
};
