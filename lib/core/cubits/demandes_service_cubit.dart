import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';

abstract class DemandesServiceState {
  const DemandesServiceState();
}

class DemandesServiceInitial extends DemandesServiceState {
  const DemandesServiceInitial();
}

class DemandesServiceLoading extends DemandesServiceState {
  const DemandesServiceLoading();
}

class DemandesServiceLoaded extends DemandesServiceState {
  final List<DemandeServiceModel> demandes;
  final bool isOffline;

  const DemandesServiceLoaded(this.demandes, {this.isOffline = false});
}

class DemandeCreatedSuccess extends DemandesServiceState {
  final DemandeServiceModel demande;
  const DemandeCreatedSuccess(this.demande);
}

class DemandesServiceError extends DemandesServiceState {
  final String message;
  const DemandesServiceError(this.message);
}

class DemandesServiceCubit extends Cubit<DemandesServiceState> {
  final DemandeServiceRepository _repository;

  DemandesServiceCubit({DemandeServiceRepository? repository})
    : _repository = repository ?? DemandeServiceRepository(),
      super(const DemandesServiceInitial());

  Future<void> loadDemandes(String userId) async {
    emit(const DemandesServiceLoading());
    try {
      final snapshot = await _repository.getDemandesForUser(userId);
      emit(
        DemandesServiceLoaded(snapshot.demandes, isOffline: snapshot.isOffline),
      );
    } catch (e) {
      emit(DemandesServiceError('Erreur chargement des demandes: $e'));
    }
  }

  Future<bool> sendDemande({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  }) async {
    emit(const DemandesServiceLoading());
    try {
      final demande = await _repository.createDemande(
        serviceId: serviceId,
        demandeurId: demandeurId,
        prestataireId: prestataireId,
        message: message,
        dateSouhaitee: dateSouhaitee,
      );
      emit(DemandeCreatedSuccess(demande));
      await loadDemandes(demandeurId);
      return true;
    } catch (e) {
      emit(DemandesServiceError('Erreur d\'envoi de la demande: $e'));
      return false;
    }
  }

  Future<void> updateStatut(
    String demandeId,
    String statut,
    String userId,
  ) async {
    try {
      await _repository.changeStatut(demandeId, statut);
      await loadDemandes(userId);
    } catch (e) {
      emit(DemandesServiceError('Erreur de mise à jour du statut: $e'));
    }
  }

  Future<void> confirmMission(String missionId, String userId) async {
    try {
      await _repository.confirmMission(missionId);
      await loadDemandes(userId);
    } catch (e) {
      emit(DemandesServiceError('Erreur de confirmation de mission: $e'));
    }
  }
}
