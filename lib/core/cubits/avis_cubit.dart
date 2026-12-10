import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';

abstract class AvisState {
  const AvisState();
}

class AvisInitial extends AvisState {
  const AvisInitial();
}

class AvisLoading extends AvisState {
  const AvisLoading();
}

class AvisLoaded extends AvisState {
  final List<AvisPgModel> avisList;
  const AvisLoaded(this.avisList);
}

class AvisPublishedSuccess extends AvisState {
  final AvisPgModel avis;
  const AvisPublishedSuccess(this.avis);
}

class AvisError extends AvisState {
  final String message;
  const AvisError(this.message);
}

class AvisCubit extends Cubit<AvisState> {
  final AvisRepository _repository;

  AvisCubit({AvisRepository? repository})
      : _repository = repository ?? AvisRepository(),
        super(const AvisInitial());

  Future<void> loadAvis(String prestataireId) async {
    emit(const AvisLoading());
    try {
      final list = await _repository.getAvis(prestataireId);
      emit(AvisLoaded(list));
    } catch (e) {
      emit(AvisError('Erreur chargement des avis: $e'));
    }
  }

  Future<bool> postAvis({
    required String missionId,
    required String demandeurId,
    required String prestataireId,
    required int note,
    required String commentaire,
  }) async {
    emit(const AvisLoading());
    try {
      final avis = await _repository.postAvis(
        missionId: missionId,
        demandeurId: demandeurId,
        prestataireId: prestataireId,
        note: note,
        commentaire: commentaire,
      );
      emit(AvisPublishedSuccess(avis));
      await loadAvis(prestataireId);
      return true;
    } catch (e) {
      emit(AvisError('Erreur publication avis: $e'));
      return false;
    }
  }
}
