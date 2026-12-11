import 'dart:async';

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
  Timer? _offlineRetryTimer;
  String? _currentUserId;
  bool _loading = false;

  DemandesServiceCubit({DemandeServiceRepository? repository})
    : _repository = repository ?? DemandeServiceRepository(),
      super(const DemandesServiceInitial());

  Future<void> loadDemandes(String userId, {bool silent = false}) async {
    if (isClosed) return;
    if (_currentUserId != userId) {
      _offlineRetryTimer?.cancel();
      _offlineRetryTimer = null;
      _currentUserId = userId;
    }
    if (_loading) return;
    _loading = true;
    if (!silent) emit(const DemandesServiceLoading());
    try {
      final snapshot = await _repository.getDemandesForUser(userId);
      if (isClosed || _currentUserId != userId) return;
      emit(
        DemandesServiceLoaded(snapshot.demandes, isOffline: snapshot.isOffline),
      );
      if (snapshot.isOffline) {
        _startOfflineRetry(userId);
      } else {
        _offlineRetryTimer?.cancel();
        _offlineRetryTimer = null;
      }
    } catch (e) {
      if (!isClosed && _currentUserId == userId) {
        emit(DemandesServiceError('Erreur chargement des demandes: $e'));
      }
    } finally {
      _loading = false;
      final currentUserId = _currentUserId;
      if (!isClosed && currentUserId != null && currentUserId != userId) {
        unawaited(loadDemandes(currentUserId, silent: true));
      }
    }
  }

  void _startOfflineRetry(String userId) {
    if (_offlineRetryTimer != null) return;
    _offlineRetryTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (isClosed || _currentUserId != userId) {
        _offlineRetryTimer?.cancel();
        _offlineRetryTimer = null;
        return;
      }
      unawaited(loadDemandes(userId, silent: true));
    });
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
      await _repository.changeStatut(demandeId, statut, userId);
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

  @override
  Future<void> close() async {
    _offlineRetryTimer?.cancel();
    await super.close();
  }
}
