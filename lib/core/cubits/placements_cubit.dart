import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/database/dbhelper.dart';

abstract class PlacementsState {
  const PlacementsState();
}

class PlacementsInitial extends PlacementsState {
  const PlacementsInitial();
}

class PlacementsLoading extends PlacementsState {
  const PlacementsLoading();
}

class PlacementsLoaded extends PlacementsState {
  final List<Map<String, dynamic>> placements;
  const PlacementsLoaded(this.placements);
}

class PlacementsError extends PlacementsState {
  final String message;
  const PlacementsError(this.message);
}

class PlacementsCubit extends Cubit<PlacementsState> {
  final _db = DbHelper.external;

  PlacementsCubit() : super(const PlacementsInitial());

  Future<void> loadPlacements({String? emplacement}) async {
    emit(const PlacementsLoading());
    try {
      final list = await _db.fetchPlacementsPublicitaires(
        emplacement: emplacement,
      );
      emit(PlacementsLoaded(list));
    } catch (e) {
      emit(PlacementsError('Erreur chargement publicités: $e'));
    }
  }
}
