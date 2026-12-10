import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';

abstract class LocationState {
  const LocationState();
}

class LocationInitial extends LocationState {
  const LocationInitial();
}

class LocationLoading extends LocationState {
  const LocationLoading();
}

class LocationLoaded extends LocationState {
  final List<WilayaModel> wilayas;
  final List<CommuneModel> communes;
  final int? selectedWilayaId;

  const LocationLoaded({
    required this.wilayas,
    this.communes = const [],
    this.selectedWilayaId,
  });

  LocationLoaded copyWith({
    List<WilayaModel>? wilayas,
    List<CommuneModel>? communes,
    int? selectedWilayaId,
  }) {
    return LocationLoaded(
      wilayas: wilayas ?? this.wilayas,
      communes: communes ?? this.communes,
      selectedWilayaId: selectedWilayaId ?? this.selectedWilayaId,
    );
  }
}

class LocationError extends LocationState {
  final String message;
  const LocationError(this.message);
}

class LocationCubit extends Cubit<LocationState> {
  final LocationRepository _repository;

  LocationCubit({LocationRepository? repository})
      : _repository = repository ?? LocationRepository(),
        super(const LocationInitial());

  Future<void> loadWilayas() async {
    emit(const LocationLoading());
    try {
      final wilayas = await _repository.getWilayas();
      emit(LocationLoaded(wilayas: wilayas));
    } catch (e) {
      emit(LocationError('Erreur chargement wilayas: $e'));
    }
  }

  Future<void> selectWilaya(int wilayaId) async {
    final currentState = state;
    if (currentState is LocationLoaded) {
      try {
        final communes = await _repository.getCommunes(wilayaId);
        emit(currentState.copyWith(
          selectedWilayaId: wilayaId,
          communes: communes,
        ));
      } catch (e) {
        emit(LocationError('Erreur chargement communes: $e'));
      }
    }
  }
}
