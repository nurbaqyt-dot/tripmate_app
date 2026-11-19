import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'packing_item.g.dart';

enum PackingCategory { clothing, documents, electronics, toiletries, other }

/// Пункт списка вещей для одной поездки.
@JsonSerializable()
class PackingItem extends Equatable {
  const PackingItem({
    required this.id,
    required this.title,
    required this.category,
    required this.isDone,
    required this.position,
  });

  final String id;
  final String title;
  final PackingCategory category;
  final bool isDone;
  final int position;

  @override
  List<Object?> get props => [id, title, category, isDone, position];

  factory PackingItem.fromJson(Map<String, dynamic> json) =>
      _$PackingItemFromJson(json);

  Map<String, dynamic> toJson() => _$PackingItemToJson(this);

  PackingItem copyWith({
    String? id,
    String? title,
    PackingCategory? category,
    bool? isDone,
    int? position,
  }) {
    return PackingItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
      position: position ?? this.position,
    );
  }
}
