import 'package:freezed_annotation/freezed_annotation.dart';

part 'packing_item.freezed.dart';
part 'packing_item.g.dart';

enum PackingCategory { clothing, documents, electronics, toiletries, other }

/// Пункт списка вещей для одной поездки.
@freezed
abstract class PackingItem with _$PackingItem {
  // ignore: invalid_annotation_target
  @JsonSerializable()
  const factory PackingItem({
    required String id,
    required String title,
    required PackingCategory category,
    required bool isDone,
    required int position,
  }) = _PackingItem;

  factory PackingItem.fromJson(Map<String, dynamic> json) =>
      _$PackingItemFromJson(json);
}
