import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../domain/places_failure.dart';
import '../../domain/usecases/search_places.dart';
import 'places_event.dart';
import 'places_state.dart';

class PlacesBloc extends Bloc<PlacesEvent, PlacesState> {
  PlacesBloc({required SearchPlaces searchPlaces})
    : _searchPlaces = searchPlaces,
      super(const PlacesInitial()) {
    on<PlacesQueryChanged>(_onQueryChanged);
    on<PlacesRegionSelected>(_onRegionSelected);
    on<PlacesRefreshed>((event, emit) => _loadPlaces(emit));
  }

  final SearchPlaces _searchPlaces;
  String _query = '';
  String _region = 'All';
  int _requestId = 0;

  Future<void> _onQueryChanged(
    PlacesQueryChanged event,
    Emitter<PlacesState> emit,
  ) async {
    _query = event.query.trim();
    await _loadPlaces(emit);
  }

  Future<void> _onRegionSelected(
    PlacesRegionSelected event,
    Emitter<PlacesState> emit,
  ) async {
    if (_region == event.region) return;
    _region = event.region;
    await _loadPlaces(emit);
  }

  Future<void> _loadPlaces(Emitter<PlacesState> emit) async {
    final requestId = ++_requestId;
    final query = _query;
    final region = _region;
    emit(PlacesLoading(query: query, region: region));

    try {
      final result = await _searchPlaces(query: query, region: region);
      if (isClosed || requestId != _requestId) return;
      if (result.places.isEmpty) {
        emit(PlacesEmpty(query: query, region: region));
      } else {
        emit(
          PlacesLoaded(
            places: result.places,
            query: query,
            region: region,
            usingSampleData: result.usingSampleData,
          ),
        );
      }
    } on PlacesFailure catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(
        PlacesError(
          message: error.message,
          debugDetails: error.debugDetails,
          query: query,
          region: region,
        ),
      );
    } on Object catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(
        PlacesError(
          message: 'Couldn’t load places. Check your connection and try again.',
          debugDetails: kDebugMode ? error.toString() : null,
          query: query,
          region: region,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
