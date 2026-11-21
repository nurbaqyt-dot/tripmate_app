import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:trip_utils/trip_utils.dart';

import '../../places/domain/place.dart';
import 'packing_item.dart';

part 'trip.freezed.dart';
part 'trip.g.dart';

/// Данные одной поездки и вычисления для карточек интерфейса.
@freezed
abstract class Trip with _$Trip {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory Trip({
    required String id,
    required String title,
    required String country,
    required String city,
    required DateTime startDate,
    required DateTime endDate,
    required double budget,
    required String coverId,
    String? note,
    @Default(<PackingItem>[]) List<PackingItem> packingItems,
    @JsonKey(fromJson: _placesFromJson, toJson: _placesToJson)
    @Default(<Place>[])
    List<Place> places,
  }) = _Trip;

  const Trip._();

  factory Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);

  int get daysCount => TripDateUtils.daysBetween(startDate, endDate);

  bool get isUpcoming {
    final today = _dateOnly(DateTime.now());
    return !_dateOnly(startDate).isBefore(today);
  }

  int get daysLeft {
    final days = _dateOnly(startDate)
        .difference(_dateOnly(DateTime.now()))
        .inDays;
    return days > 0 ? days : 0;
  }

  double get progress {
    final duration = daysCount;
    if (duration <= 0) return 1;

    final today = _dateOnly(DateTime.now());
    final firstDay = _dateOnly(startDate);
    final lastDay = _dateOnly(endDate);
    if (today.isBefore(firstDay)) return 0;
    if (!today.isBefore(lastDay)) return 1;

    return today.difference(firstDay).inDays / duration;
  }

  int get packedCount => packingItems.where((item) => item.isDone).length;

  double get packingProgress =>
      packingItems.isEmpty ? 0 : packedCount / packingItems.length;

  String get datesLabel => TripDateUtils.formatRange(startDate, endDate);

  String get monthLabel => TripDateUtils.formatMonthYear(startDate);

  String get durationLabel => TripDateUtils.formatNights(startDate, endDate);

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}

List<Place> _placesFromJson(Object? value) {
  if (value is! List) return const [];
  return value
      .whereType<Map<String, dynamic>>()
      .map(Place.fromJson)
      .toList(growable: false);
}

List<Map<String, dynamic>> _placesToJson(List<Place> places) =>
    places.map((place) => place.toJson()).toList(growable: false);
