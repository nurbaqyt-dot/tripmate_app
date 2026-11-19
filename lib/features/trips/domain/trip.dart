import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:trip_utils/trip_utils.dart';

import 'packing_item.dart';
import '../../places/domain/place.dart';

part 'trip.g.dart';

/// Данные одной поездки и вычисления для карточек интерфейса.
@JsonSerializable(explicitToJson: true)
class Trip extends Equatable {
  const Trip({
    required this.id,
    required this.title,
    required this.country,
    required this.city,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.coverId,
    this.note,
    this.packingItems = const [],
    this.places = const [],
  });

  final String id;
  final String title;
  final String country;
  final String city;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String coverId;
  final String? note;
  final List<PackingItem> packingItems;
  final List<Place> places;

  @override
  List<Object?> get props => [
    id,
    title,
    country,
    city,
    startDate,
    endDate,
    budget,
    coverId,
    note,
    packingItems,
    places,
  ];

  factory Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);

  Map<String, dynamic> toJson() => _$TripToJson(this);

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

  double get packingProgress {
    if (packingItems.isEmpty) return 0;
    return packedCount / packingItems.length;
  }

  String get datesLabel => TripDateUtils.formatRange(startDate, endDate);

  String get monthLabel => TripDateUtils.formatMonthYear(startDate);

  String get durationLabel => TripDateUtils.formatNights(startDate, endDate);

  Trip copyWith({
    String? id,
    String? title,
    String? country,
    String? city,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? coverId,
    String? note,
    List<PackingItem>? packingItems,
    List<Place>? places,
    bool clearNote = false,
  }) {
    return Trip(
      id: id ?? this.id,
      title: title ?? this.title,
      country: country ?? this.country,
      city: city ?? this.city,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      coverId: coverId ?? this.coverId,
      note: clearNote ? null : note ?? this.note,
      packingItems: packingItems ?? this.packingItems,
      places: places ?? this.places,
    );
  }

  static DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
